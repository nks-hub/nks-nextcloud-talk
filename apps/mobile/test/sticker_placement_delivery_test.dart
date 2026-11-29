import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/data/account_repository.dart';
import 'package:nextcloudtalk/data/app_database.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_placement_delivery.dart';
import 'package:nextcloudtalk/features/owntalk_extensions/owntalk_extensions_service.dart';
import 'package:talk_protocol/talk_protocol.dart';

void main() {
  late Directory root;
  late AppDatabase db;
  late StickerPlacementDelivery delivery;
  const owner = 'account-one', other = 'account-two';

  AppDatabase open() => AppDatabase.forTesting(
    NativeDatabase(File('${root.path}/stickers.sqlite')),
  );

  setUp(() async {
    root = await Directory.systemTemp.createTemp('owntalk-placement-');
    db = open();
    for (final id in [owner, other]) {
      await AccountRepository(db).upsertAccount(
        accountId: id,
        loginName: id,
        serverUrl: 'https://cloud.example.invalid',
        serverProductName: 'Nextcloud',
        createdAt: DateTime.utc(2026),
      );
      await db
          .into(db.attachmentRuntimeAccounts)
          .insert(
            AttachmentRuntimeAccountsCompanion.insert(
              accountId: id,
              serverUrl: 'https://cloud.example.invalid',
              lane: AttachmentAccountLane.ready.name,
              credentialGeneration: 1,
              capabilityGeneration: 1,
              updatedAtMillis: 1,
            ),
          );
    }
  });
  tearDown(() async {
    delivery.dispose();
    await db.close();
    await root.delete(recursive: true);
  });

  // This is the intent left after the confirmed attachment job was pruned.
  Future<void> seed(String account, {int? message}) async {
    await delivery.resume(account);
    await db.customStatement(
      '''
      INSERT INTO pending_sticker_placements
        (account_id, source_handle, room_token, target_id, geometry, created_at, message_id)
      VALUES (?, ?, 'room1234', 42, '{"x":0.25,"y":0.75,"scale":0.3,"rotation":30}', ?, ?)
    ''',
      [
        account,
        'local-sticker',
        DateTime.now().millisecondsSinceEpoch,
        message,
      ],
    );
  }

  test(
    'after a failed PUT and database reopen, only confirmed placement is replayed',
    () async {
      var attempts = 0;
      delivery = StickerPlacementDelivery(
        db,
        put: (_, _, _, _, _) async {
          attempts++;
          throw const OwnTalkExtensionsException(
            OwnTalkExtensionsError.network,
          );
        },
      );
      await seed(owner, message: 888);
      await seed(other);
      await delivery.resume(owner);
      await delivery.resume(other);
      expect(attempts, 1);
      delivery.dispose();
      await db.close();
      db = open();
      final calls = <Map<String, Object?>>[];
      final refreshed = <String>[];
      delivery = StickerPlacementDelivery(
        db,
        put: (account, room, message, target, pos) async {
          calls.add({
            'account': account,
            'room': room,
            'message': message,
            'target': target,
            ...pos.toJson(),
          });
        },
        delivered: (a, r) => refreshed.add('$a/$r'),
      );
      await Future.wait([
        delivery.resume(owner),
        delivery.resume(owner),
        delivery.resume(other),
      ]);
      await delivery.resume(owner);
      expect(calls, [
        {
          'account': owner,
          'room': 'room1234',
          'message': 888,
          'target': 42,
          'x': .25,
          'y': .75,
          'scale': .3,
          'rotation': 30,
        },
      ]);
      expect(refreshed, ['$owner/room1234']);
      expect(await db.select(db.attachmentJobs).get(), isEmpty);
    },
  );

  test(
    'a temporary outage retries and a forbidden or deleted placement is discarded',
    () async {
      final success = Completer<void>();
      var attempts = 0;
      int? status;
      delivery = StickerPlacementDelivery(
        db,
        retryDelay: const Duration(milliseconds: 20),
        put: (_, _, _, _, _) async {
          attempts++;
          if (status != null) {
            throw OwnTalkExtensionsException(
              OwnTalkExtensionsError.invalidResponse,
              statusCode: status,
            );
          }
          if (attempts == 1) {
            throw const OwnTalkExtensionsException(
              OwnTalkExtensionsError.network,
            );
          }
        },
        delivered: (_, _) => success.complete(),
      );
      await seed(owner, message: 93);
      await delivery.resume(owner);
      await success.future.timeout(const Duration(seconds: 5));
      for (final code in [403, 404]) {
        status = code;
        await seed(owner, message: 94);
        await delivery.resume(owner);
        await delivery.resume(owner);
      }
      expect(attempts, 4);
    },
  );

  test(
    'purging one account cancels its retries while another account can deliver',
    () async {
      final attempted = <String>[];
      delivery = StickerPlacementDelivery(
        db,
        put: (account, _, _, _, _) async {
          attempted.add(account);
          if (account == owner) {
            throw const OwnTalkExtensionsException(
              OwnTalkExtensionsError.network,
            );
          }
        },
      );
      await seed(owner, message: 25);
      await seed(other, message: 26);
      await delivery.resume(owner);
      await delivery.delete(AccountId.parse(owner));
      await delivery.resume(owner);
      await delivery.resume(other);
      expect(attempted, [owner, other]);
      expect(
        await db.customSelect('SELECT 1 FROM pending_sticker_placements').get(),
        isEmpty,
      );
    },
  );
}
