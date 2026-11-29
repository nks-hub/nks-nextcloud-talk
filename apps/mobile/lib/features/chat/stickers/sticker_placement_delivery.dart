import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talk_protocol/talk_protocol.dart';

import '../../../app_providers.dart';
import '../../../data/app_database.dart';
import '../../owntalk_extensions/owntalk_extensions_service.dart';
import '../attachment_service.dart';
import 'sticker_placement.dart';
import 'sticker_surface.dart' show stickerPlacementsProvider;

final Provider<StickerPlacementDelivery> stickerPlacementDeliveryProvider =
    Provider<StickerPlacementDelivery>((ref) {
      final delivery = StickerPlacementDelivery(
        ref.watch(appDatabaseProvider),
        put: (account, room, message, target, position) async {
          await ref
              .read(ownTalkExtensionsServiceProvider)
              .featureRequest(
                accountId: account,
                feature: stickerPlacementFeature,
                path: ['room', room, 'sticker', '$message'],
                method: 'PUT',
                values: {'targetId': target, ...position.toJson()},
              );
        },
        delivered: (account, room) => ref.invalidate(
          stickerPlacementsProvider((accountId: account, roomToken: room)),
        ),
      );
      ref.onDispose(delivery.dispose);
      return delivery;
    });

typedef StickerPlacementWriter =
    Future<void> Function(
      String account,
      String room,
      int message,
      int target,
      StickerPosition position,
    );

/// Only the placement is retried. Its image is admitted once by AttachmentService.
final class StickerPlacementDelivery {
  StickerPlacementDelivery(
    this._db, {
    required this.put,
    this.delivered,
    this.retryDelay = const Duration(seconds: 30),
  });

  final AppDatabase _db;
  final StickerPlacementWriter put;
  final void Function(String account, String room)? delivered;
  final Duration retryDelay;
  Future<void>? _schema;
  final _running = <String, Future<void>>{};
  final _again = <String>{};
  final _timers = <String, Timer>{};
  final _jobChanges = <String, StreamSubscription<List<QueryRow>>>{};
  final _notBefore = <String, DateTime>{};
  final _generation = <String, int>{};
  final _removing = <String, Future<void>>{};
  bool _closed = false;

  Future<void> _ensureSchema() => _schema ??= _db
      .transaction(() async {
        await _db.customStatement('''
      CREATE TABLE IF NOT EXISTS pending_sticker_placements (
        account_id TEXT NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
        source_handle TEXT NOT NULL, room_token TEXT NOT NULL, target_id INTEGER NOT NULL,
        geometry TEXT NOT NULL, created_at INTEGER NOT NULL, message_id INTEGER,
        PRIMARY KEY (account_id, source_handle)
      )
    ''');
        // Record the authoritative ID in the same transaction as the confirmation.
        // Released attachment jobs can be pruned before this process next starts.
        await _db.customStatement(r'''
      CREATE TRIGGER IF NOT EXISTS capture_sticker_confirmation
      AFTER UPDATE OF phase, message_ids_json ON attachment_jobs
      WHEN NEW.phase = 'completed'
      BEGIN
        UPDATE pending_sticker_placements
        SET message_id = CASE WHEN json_array_length(NEW.message_ids_json) = 1
          THEN json_extract(NEW.message_ids_json, '$[0]') END
        WHERE account_id = NEW.account_id AND source_handle = NEW.source_handle
          AND room_token = NEW.room_token AND target_id = NEW.reply_to;
      END
    ''');
      })
      .onError((Object error, StackTrace stack) {
        _schema = null;
        Error.throwWithStackTrace(error, stack);
      });

  /// Write before queue admission so a process exit cannot separate an admitted
  /// attachment from the position chosen for it.
  Future<DurableAttachmentSession> enqueue(
    AttachmentService attachments,
    AttachmentEnqueueRequest request,
    StickerPosition position,
  ) async {
    final account = request.accountId.value;
    final target = request.metadata.replyTo;
    if (target == null || target < 1) {
      throw ArgumentError('A sticker needs a target message');
    }
    final generation = _generation[account];
    await _ensureSchema();
    if (!_current(account, generation)) throw StateError('Account removed');
    final handle = request.source.handle.value;
    await _db.customStatement(
      '''
      INSERT INTO pending_sticker_placements
        (account_id, source_handle, room_token, target_id, geometry, created_at)
      VALUES (?, ?, ?, ?, ?, ?)
    ''',
      [
        account,
        handle,
        request.roomToken.value,
        target,
        jsonEncode(position.toJson()),
        DateTime.now().millisecondsSinceEpoch,
      ],
    );
    late final DurableAttachmentSession session;
    try {
      if (!_current(account, generation)) throw StateError('Account removed');
      session = await attachments.enqueue(request);
    } catch (_) {
      await _forget(account, handle);
      rethrow;
    }
    if (_current(account, generation)) unawaited(resume(account));
    return session;
  }

  bool _current(String account, int? generation) =>
      !_closed &&
      !_removing.containsKey(account) &&
      _generation[account] == generation;

  Future<void> _forget(String account, String handle) => _db.customStatement(
    'DELETE FROM pending_sticker_placements WHERE account_id = ? AND source_handle = ?',
    [account, handle],
  );

  Future<void> resume(String account) {
    if (_closed || _removing.containsKey(account)) return Future.value();
    final pending = _running[account];
    if (pending != null) {
      _again.add(account);
      return pending;
    }
    final gate = _notBefore[account];
    if (gate != null && gate.isAfter(DateTime.now())) {
      _schedule(account, gate.difference(DateTime.now()));
      return Future.value();
    }
    _timers.remove(account)?.cancel();
    final generation = _generation[account];
    final work = _drain(account, generation).whenComplete(() {
      _running.remove(account);
      if (_again.remove(account) && _current(account, generation)) {
        unawaited(resume(account));
      }
    });
    _running[account] = work;
    return work;
  }

  Future<void> _drain(String account, int? generation) async {
    try {
      await _ensureSchema();
      final rows = await _db
          .customSelect(
            '''
        SELECT p.*, j.phase, a.lane FROM pending_sticker_placements p
        LEFT JOIN attachment_jobs j ON j.account_id = p.account_id AND j.source_handle = p.source_handle
        LEFT JOIN attachment_runtime_accounts a ON a.account_id = p.account_id
        WHERE p.account_id = ?
      ''',
            variables: [Variable.withString(account)],
          )
          .get();
      var waiting = false;
      for (final row in rows) {
        if (!_current(account, generation)) return;
        final handle = row.read<String>('source_handle');
        final phase = row.readNullable<String>('phase');
        final message = row.readNullable<int>('message_id');
        if (message == null || message <= 0) {
          if (phase == 'failed' ||
              phase == 'cancelled' ||
              phase == 'completed') {
            await _forget(account, handle);
          } else if (phase == null) {
            // A process may have exited between saving the intent and admitting its image.
            final created = DateTime.fromMillisecondsSinceEpoch(
              row.read<int>('created_at'),
            );
            if (DateTime.now().difference(created) > const Duration(days: 1)) {
              await _forget(account, handle);
            }
          } else {
            waiting = true;
          }
          continue;
        }
        if (row.readNullable<String>('lane') !=
            AttachmentAccountLane.ready.name) {
          waiting = true;
          continue;
        }
        final room = row.read<String>('room_token');
        final position = StickerPosition.fromMap(
          jsonDecode(row.read<String>('geometry')) as Map<String, dynamic>,
        );
        if (position == null) {
          await _forget(account, handle);
          continue;
        }
        try {
          await put(
            account,
            room,
            message,
            row.read<int>('target_id'),
            position,
          );
        } on OwnTalkExtensionsException catch (error) {
          if (error.code == OwnTalkExtensionsError.accountMissing ||
              error.code == OwnTalkExtensionsError.unavailable ||
              const {400, 403, 404, 410, 422}.contains(error.statusCode)) {
            await _forget(account, handle);
            continue;
          }
          rethrow;
        }
        if (!_current(account, generation)) return;
        await _forget(account, handle);
        if (_current(account, generation)) delivered?.call(account, room);
      }
      if (!_current(account, generation)) return;
      if (waiting) {
        // Watch only this account's pending jobs and its suspension state.
        // The query also wakes a placement restored before the upload completes.
        _jobChanges.putIfAbsent(
          account,
          () => _db
              .customSelect(
                '''
          SELECT j.job_id, j.phase, j.message_ids_json, a.lane
          FROM pending_sticker_placements p
          LEFT JOIN attachment_jobs j ON j.account_id = p.account_id AND j.source_handle = p.source_handle
          LEFT JOIN attachment_runtime_accounts a ON a.account_id = p.account_id
          WHERE p.account_id = ?
        ''',
                variables: [Variable.withString(account)],
                readsFrom: {_db.attachmentJobs, _db.attachmentRuntimeAccounts},
              )
              .watch()
              .listen(
                (_) => unawaited(resume(account)),
                onError: (Object _) {
                  if (_current(account, generation)) {
                    _schedule(account, retryDelay);
                  }
                },
              ),
        );
      } else {
        await _jobChanges.remove(account)?.cancel();
      }
    } catch (error) {
      if (!_current(account, generation)) return;
      final delay = error is OwnTalkExtensionsException
          ? error.retryAfter
          : null;
      final retry = delay != null && delay > retryDelay ? delay : retryDelay;
      _notBefore[account] = DateTime.now().add(retry);
      _schedule(account, retry);
    }
  }

  void _schedule(String account, Duration delay) {
    _timers.remove(account)?.cancel();
    _timers[account] = Timer(delay, () => unawaited(resume(account)));
  }

  Future<void> delete(AccountId account) => _removing.putIfAbsent(
    account.value,
    () => _delete(account.value).whenComplete(() {
      _removing.remove(account.value);
    }),
  );

  Future<void> _delete(String id) async {
    _generation[id] = (_generation[id] ?? 0) + 1;
    _timers.remove(id)?.cancel();
    _notBefore.remove(id);
    _again.remove(id);
    await _jobChanges.remove(id)?.cancel();
    await _running[id];
    await _ensureSchema();
    await _db.customStatement(
      'DELETE FROM pending_sticker_placements WHERE account_id = ?',
      [id],
    );
  }

  void dispose() {
    _closed = true;
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    for (final subscription in _jobChanges.values) {
      unawaited(subscription.cancel());
    }
    _jobChanges.clear();
  }
}
