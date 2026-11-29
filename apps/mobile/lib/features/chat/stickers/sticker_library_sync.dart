import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talk_protocol/talk_protocol.dart';

import '../../../app_providers.dart';
import '../../owntalk_extensions/owntalk_extensions_service.dart';
import 'sticker_library.dart';

const stickerLibraryFeature = 'user.stickerLibrary';
const _path = ['personal', 'stickers'];
final _hash = RegExp(r'^[0-9a-f]{64}$');

final stickerLibrarySyncProvider = Provider<StickerLibrarySync>((ref) {
  final sync = StickerLibrarySync(
    ref.watch(stickerLibraryProvider),
    ref.watch(ownTalkExtensionsServiceProvider),
  );
  final wake = ref
      .watch(connectivityWakeEventsProvider)
      .listen((_) => sync.wake(), onError: (Object _) {});
  ref.listen(windowActiveProvider, (before, active) {
    if (before == false && active) sync.wake();
  });
  ref.onDispose(() {
    sync.dispose();
    unawaited(wake.cancel());
  });
  return sync;
});

final stickerAccountSyncProvider = Provider.autoDispose
    .family<Future<void>, AccountId>(
      (ref, account) => ref.watch(stickerLibrarySyncProvider).refresh(account),
    );

class StickerLibrarySync extends ChangeNotifier {
  StickerLibrarySync(this.library, this.extensions) {
    _changes = library.localChanges.listen(
      (account) => unawaited(refresh(account)),
    );
  }
  final StickerLibrary library;
  final OwnTalkExtensionsService extensions;
  late final StreamSubscription<AccountId> _changes;
  final _active = <AccountId, Future<void>>{};
  final _again = <AccountId>{};
  final _accounts = <AccountId, int>{};
  final _errors = <AccountId>{};
  bool _closed = false;

  bool failed(AccountId account) => _errors.contains(account);

  void wake() {
    for (final entry in _accounts.entries.toList()) {
      if (library.generation(entry.key) == entry.value) {
        unawaited(refresh(entry.key));
      } else {
        _accounts.remove(entry.key);
        _errors.remove(entry.key);
      }
    }
  }

  Future<void> refresh(AccountId account) {
    if (_closed) return Future.value();
    _accounts[account] = library.generation(account);
    final existing = _active[account];
    if (existing != null) {
      _again.add(account);
      return existing;
    }
    return _active[account] = _refresh(account).whenComplete(() {
      _active.remove(account);
      if (!_closed && _again.remove(account)) return refresh(account);
    });
  }

  Future<void> _refresh(AccountId account) async {
    final epoch = library.generation(account);
    bool current() => !_closed && library.generation(account) == epoch;
    do {
      _again.remove(account);
      bool error = false;
      try {
        if (await extensions.supports(account.value, stickerLibraryFeature) &&
            current()) {
          await _syncOnce(account, epoch, current);
        }
      } on OwnTalkExtensionsException catch (e) {
        error =
            e.code != OwnTalkExtensionsError.unavailable &&
            e.code != OwnTalkExtensionsError.accountMissing;
      } on Exception {
        // Files, the credential vault and platform plugins can all fail while offline.
        error = true;
      }
      if (!current()) return;
      final changed = error ? _errors.add(account) : _errors.remove(account);
      if (changed) notifyListeners();
    } while (_again.contains(account));
  }

  Future<void> _syncOnce(
    AccountId account,
    int epoch,
    bool Function() current,
  ) async {
    Future<Map<String, dynamic>> api(
      List<String> path, {
      String method = 'GET',
      Map<String, Object?>? values,
      Map<String, String>? query,
    }) => extensions.featureRequest(
      accountId: account.value,
      feature: stickerLibraryFeature,
      path: path,
      method: method,
      values: values,
      query: query,
    );
    final pending = await library.syncSnapshot(account, epoch);
    if (pending == null) return;
    final edits = pending.changed.entries;
    var full = false;
    for (final entry in [
      ...edits.where((e) => !e.value.present),
      ...edits.where((e) => e.value.present),
    ]) {
      if (!current()) return;
      final id = entry.key;
      final operationId = entry.value.operationId;
      final Map<String, dynamic> result;
      if (!entry.value.present) {
        result = await api(
          [..._path, id],
          method: 'DELETE',
          query: {'operationId': operationId},
        );
      } else {
        final item = pending.local[id];
        if (item == null) continue;
        final bytes = await item.readBytes();
        if (!current()) return;
        try {
          result = await api(
            [..._path, id],
            method: 'PUT',
            values: {'png': base64Encode(bytes), 'operationId': operationId},
          );
        } on OwnTalkExtensionsException catch (e) {
          if (e.statusCode != 413) rethrow;
          full = true;
          continue;
        }
        if (result['id'] != id || result['size'] != bytes.length) {
          throw const FormatException('Invalid sticker write response');
        }
      }
      final saved = result['saved'];
      if (saved is! bool) {
        throw const FormatException('Invalid sticker acknowledgement');
      }
      if (!current()) return;
      await library.acknowledgeSticker(account, epoch, id, operationId, saved);
    }
    if (!current()) return;
    final remote = _manifest(await api(_path));
    final state = await library.syncSnapshot(account, epoch);
    if (state == null || !current()) return;
    for (final id
        in state.synced
            .difference(remote.keys.toSet())
            .difference(state.changed.keys.toSet())) {
      if (!current()) return;
      await library.acceptRemoteSticker(account, epoch, id, null);
    }
    for (final entry in remote.entries) {
      if (!current()) return;
      if (state.local.containsKey(entry.key) ||
          state.changed.containsKey(entry.key)) {
        continue;
      }
      final Map<String, dynamic> result;
      try {
        result = await api([..._path, entry.key]);
      } on OwnTalkExtensionsException catch (error) {
        if (error.statusCode == 404) continue;
        rethrow;
      }
      final encoded = result['png'];
      if (encoded is! String ||
          result['size'] != entry.value ||
          result['id'] != entry.key ||
          encoded.length != ((entry.value + 2) ~/ 3) * 4) {
        throw const FormatException('Invalid sticker download');
      }
      final bytes = base64Decode(encoded);
      if (bytes.length != entry.value) {
        throw const FormatException('Invalid sticker size');
      }
      if (current()) {
        await library.acceptRemoteSticker(account, epoch, entry.key, bytes);
      }
    }
    if (full) throw const StickerLibraryFull();
  }

  static Map<String, int> _manifest(Map<String, dynamic> response) {
    final items = response['items'];
    if (items is! List || items.length > StickerLibrary.maxItems) {
      throw const FormatException('Invalid sticker collection');
    }
    final result = <String, int>{};
    var total = 0;
    for (final item in items) {
      if (item case {'id': final String id, 'size': final int size}
          when _hash.hasMatch(id) &&
              !result.containsKey(id) &&
              size > 0 &&
              size <= StickerLibrary.maxItemBytes) {
        total += size;
        result[id] = size;
      } else {
        throw const FormatException('Invalid sticker entry');
      }
    }
    if (total > StickerLibrary.maxTotalBytes) {
      throw const FormatException('Oversized sticker collection');
    }
    return result;
  }

  @override
  void dispose() {
    _closed = true;
    unawaited(_changes.cancel());
    super.dispose();
  }
}
