import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nextcloudtalk/data/account_repository.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_library.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_library_sync.dart';
import 'package:nextcloudtalk/features/owntalk_extensions/owntalk_extensions_service.dart';
import 'package:nextcloudtalk/network/nextcloud_api.dart';
import 'package:talk_protocol/talk_protocol.dart';

import 'clipboard_image_test_support.dart' show tinyPng;
import 'owntalk_extensions_test_support.dart';
import 'sticker_animation_test.dart' show animation;
import 'test_support.dart';

Future<({StickerLibrary store, StickerLibrarySync sync})> openStickerTestDevice(
  http.Client client,
  String serverUrl,
  AccountId localAccount,
  String login,
  String password, {
  Directory? directory,
}) async {
  final database = openTestDatabase();
  final accounts = AccountRepository(database);
  final vault = MemoryCredentialVault();
  await accounts.upsertAccount(
    accountId: localAccount.value,
    serverUrl: serverUrl,
    loginName: login,
    serverProductName: 'Nextcloud',
    createdAt: DateTime.utc(2026),
  );
  vault.values[localAccount.value] = password;
  final api = HttpNextcloudApi(client: client);
  final root =
      directory ??
      await Directory.systemTemp.createTemp('owntalk-sticker-sync-');
  final store = StickerLibrary(directory: root);
  final sync = StickerLibrarySync(
    store,
    OwnTalkExtensionsService(accounts: accounts, credentials: vault, api: api),
  );
  addTearDown(() async {
    sync.dispose();
    store.dispose();
    await api.close();
    await database.close();
    if (directory == null) await root.delete(recursive: true);
  });
  return (store: store, sync: sync);
}

class _CollectionServer {
  final items = <String, Map<String, Uint8List>>{};
  final operations = <(String, String)>{};
  bool losePutReply = false;
  bool corrupt = false;
  String? removeBeforeDownload;
  final started = Completer<void>();
  Completer<void>? release;

  Future<http.Response> handle(http.Request request) async {
    final auth = request.headers['Authorization']!;
    final login = utf8.decode(base64Decode(auth.substring(6))).split(':').first;
    if (request.url.path.endsWith('/cloud/capabilities')) {
      final envelope = capabilitiesJson()['ocs']! as Map<String, Object?>;
      final data = envelope['data']! as Map<String, Object?>;
      final caps = data['capabilities']! as Map<String, Object?>;
      if (login != 'local-only') {
        caps['owntalk_extensions'] = ownTalkCapabilityJson(
          features: [stickerLibraryFeature],
        );
      }
      return ocsResponse(200, data);
    }
    expect(login, isNot('local-only'));
    final files = items.putIfAbsent(login, () => {});
    final id = request.url.pathSegments.last;
    if (id == 'stickers') {
      return ocsResponse(200, {
        'items': [
          for (final item in files.entries)
            {'id': item.key, 'size': item.value.length},
        ],
      });
    }
    switch (request.method) {
      case 'PUT':
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        final png = base64Decode(body['png'] as String);
        if (operations.add((login, body['operationId'] as String))) {
          files[id] = png;
        }
        if (losePutReply) throw http.ClientException('Response lost');
        return ocsResponse(200, {
          'id': id,
          'size': png.length,
          'saved': files.containsKey(id),
        });
      case 'DELETE':
        if (operations.add((
          login,
          request.url.queryParameters['operationId']!,
        ))) {
          files.remove(id);
        }
        return ocsResponse(200, {'saved': files.containsKey(id)});
      case 'GET':
        if (id == removeBeforeDownload) files.remove(id);
        if (!files.containsKey(id)) return ocsResponse(404, {});
        final png = Uint8List.fromList(files[id]!);
        if (corrupt) png[0] = 0;
        if (release case final hold?) {
          started.complete();
          await hold.future;
        }
        return ocsResponse(200, {
          'id': id,
          'size': png.length,
          'png': base64Encode(png),
        });
      default:
        throw StateError('Unexpected request');
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final phone = AccountId.parse('phone');
  final desktop = AccountId.parse('desktop');
  const url = 'https://example.invalid/cloud';
  late _CollectionServer server;
  setUp(() => server = _CollectionServer());

  test(
    'syncs the original animation across clients and isolates other accounts',
    () async {
      final a = await openStickerTestDevice(
        MockClient(server.handle),
        url,
        phone,
        'owner',
        'a',
      );
      final b = await openStickerTestDevice(
        MockClient(server.handle),
        url,
        desktop,
        'owner',
        'a',
      );
      final other = await openStickerTestDevice(
        MockClient(server.handle),
        url,
        desktop,
        'peer',
        'b',
      );
      final source = await a.store.save(phone, animation);
      await a.sync.refresh(phone);
      await b.sync.refresh(desktop);
      expect(
        await (await b.store.list(desktop)).single.readBytes(),
        orderedEquals(animation),
      );
      await other.sync.refresh(desktop);
      expect(await other.store.list(desktop), isEmpty);
      await b.store.remove(desktop, source.id);
      await b.sync.refresh(desktop);
      await a.sync.refresh(phone);
      expect(await a.store.list(phone), isEmpty);
    },
  );

  test(
    'lost upload acknowledgement survives restart and preserves a later remote deletion',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'owntalk-sticker-restart-',
      );
      addTearDown(() => root.delete(recursive: true));
      final a = await openStickerTestDevice(
        MockClient(server.handle),
        url,
        phone,
        'owner',
        'a',
        directory: root,
      );
      final b = await openStickerTestDevice(
        MockClient(server.handle),
        url,
        desktop,
        'owner',
        'a',
      );
      server.losePutReply = true;
      final original = await a.store.save(phone, animation);
      await a.sync.refresh(phone);
      expect(a.sync.failed(phone), isTrue);
      await b.sync.refresh(desktop);
      await b.store.remove(desktop, original.id);
      await b.sync.refresh(desktop);
      server.losePutReply = false;
      final reopened = await openStickerTestDevice(
        MockClient(server.handle),
        url,
        phone,
        'owner',
        'a',
        directory: root,
      );
      await reopened.sync.refresh(phone);
      expect(reopened.sync.failed(phone), isFalse);
      expect(await reopened.store.list(phone), isEmpty);
      expect(server.items['owner'], isEmpty);
      expect(server.operations, hasLength(2));
    },
  );

  test(
    'invalid downloads and account removal during transfer never install partial files',
    () async {
      final a = await openStickerTestDevice(
        MockClient(server.handle),
        url,
        phone,
        'owner',
        'a',
      );
      final b = await openStickerTestDevice(
        MockClient(server.handle),
        url,
        desktop,
        'owner',
        'a',
      );
      await a.store.save(phone, animation);
      await a.sync.refresh(phone);
      server.corrupt = true;
      await b.sync.refresh(desktop);
      expect(b.sync.failed(desktop), isTrue);
      expect(await b.store.list(desktop), isEmpty);
      server.corrupt = false;
      server.release = Completer<void>();
      final downloading = b.sync.refresh(desktop);
      await server.started.future;
      await b.store.delete(desktop);
      server.release!.complete();
      await downloading;
      expect(await b.store.list(desktop), isEmpty);
    },
  );

  test(
    'a 404 between the manifest and file read does not block newer items',
    () async {
      final first = sha256.convert(tinyPng).toString(),
          second = sha256.convert(animation).toString();
      server.items['owner'] = {first: tinyPng, second: animation};
      server.removeBeforeDownload = first;
      final device = await openStickerTestDevice(
        MockClient(server.handle),
        url,
        phone,
        'owner',
        'a',
      );
      await device.sync.refresh(phone);
      expect(device.sync.failed(phone), isFalse);
      expect((await device.store.list(phone)).single.id, second);
    },
  );

  test(
    'opening a room after an offline restart resumes a saved edit without opening the picker',
    () async {
      final root = await Directory.systemTemp.createTemp(
        'owntalk-sticker-offline-',
      );
      addTearDown(() => root.delete(recursive: true));
      final offline = StickerLibrary(directory: root);
      await offline.syncSnapshot(phone, 0);
      final item = await offline.save(phone, animation);
      offline.dispose();
      final reopened = await openStickerTestDevice(
        MockClient(server.handle),
        url,
        phone,
        'owner',
        'a',
        directory: root,
      );
      final container = ProviderContainer(
        overrides: [
          stickerLibrarySyncProvider.overrideWithValue(reopened.sync),
        ],
      );
      addTearDown(container.dispose);
      final scope = container.listen(
        stickerAccountSyncProvider(phone),
        (_, _) {},
      );
      await scope.read();
      expect(server.items['owner']?.keys, contains(item.id));
    },
  );

  test(
    'a failed local publish cannot delete a sticker saved by another device',
    () async {
      final root = await Directory.systemTemp.createTemp('owntalk-publish-');
      addTearDown(() => root.delete(recursive: true));
      final device = await openStickerTestDevice(
        MockClient(server.handle),
        url,
        phone,
        'owner',
        'a',
        directory: root,
      );
      await device.sync.refresh(phone);
      final id = sha256.convert(animation).toString();
      server.items['owner'] = {id: animation};
      final index = await root
          .list(recursive: true)
          .where((f) => f.path.endsWith('collection.json'))
          .first;
      final obstacle = Directory('${index.parent.path}/$id.png');
      await obstacle.create();
      await expectLater(
        device.store.save(phone, animation),
        throwsA(isA<FileSystemException>()),
      );
      await obstacle.delete();
      await device.sync.refresh(phone);
      expect((await device.store.list(phone)).single.id, id);
      expect(server.items['owner']!.keys, [id]);
      expect(server.operations, isEmpty);
    },
  );

  test(
    'a failed Windows delete preserves the local file and server copy',
    () async {
      final device = await openStickerTestDevice(
        MockClient(server.handle),
        url,
        phone,
        'owner',
        'a',
      );
      final item = await device.store.save(phone, animation);
      await device.sync.refresh(phone);
      final locked = await item.file.open();
      try {
        await expectLater(
          device.store.remove(phone, item.id),
          throwsA(isA<FileSystemException>()),
        );
      } finally {
        await locked.close();
      }
      await device.sync.refresh(phone);
      expect((await device.store.list(phone)).single.id, item.id);
      expect(server.items['owner']!.keys, [item.id]);
      expect(server.operations, hasLength(1));
    },
    skip: !Platform.isWindows,
  );

  test('a failed remote publish stays a download after restart', () async {
    final root = await Directory.systemTemp.createTemp('owntalk-receive-');
    addTearDown(() => root.delete(recursive: true));
    final device = await openStickerTestDevice(
      MockClient(server.handle),
      url,
      phone,
      'owner',
      'a',
      directory: root,
    );
    await device.sync.refresh(phone);
    final index = await root
        .list(recursive: true)
        .where((f) => f.path.endsWith('collection.json'))
        .first;
    final id = sha256.convert(animation).toString(),
        file = File('${index.parent.path}/$id.png');
    server.items['owner'] = {id: animation};
    final obstacle = Directory(file.path);
    await obstacle.create();
    await device.sync.refresh(phone);
    expect(device.sync.failed(phone), isTrue);
    expect((await device.store.syncSnapshot(phone, 0))!.synced, contains(id));
    await obstacle.delete();
    // Simulate the boundary just after publishing the downloaded PNG.
    await file.writeAsBytes(animation);
    server.items['owner']!.clear();
    final reopened = await openStickerTestDevice(
      MockClient(server.handle),
      url,
      phone,
      'owner',
      'a',
      directory: root,
    );
    await reopened.sync.refresh(phone);
    expect(await reopened.store.list(phone), isEmpty);
    expect(server.items['owner'], isEmpty);
    expect(server.operations, isEmpty);
  });

  test(
    'interrupted local deletion is recovered as deletion, never as a new upload',
    () async {
      final root = await Directory.systemTemp.createTemp('owntalk-remove-');
      addTearDown(() => root.delete(recursive: true));
      final device = await openStickerTestDevice(
        MockClient(server.handle),
        url,
        phone,
        'owner',
        'a',
        directory: root,
      );
      final item = await device.store.save(phone, animation);
      await device.sync.refresh(phone);
      final index = File('${item.file.parent.path}/collection.json');
      final data =
          jsonDecode(await index.readAsString()) as Map<String, dynamic>;
      data['changed'] = {
        item.id: {
          'id': '00000000-0000-4000-8000-000000000001',
          'present': false,
        },
      };
      // The intent reached storage and the process stopped before file deletion.
      await index.writeAsString(jsonEncode(data));
      final reopened = await openStickerTestDevice(
        MockClient(server.handle),
        url,
        phone,
        'owner',
        'a',
        directory: root,
      );
      await reopened.sync.refresh(phone);
      expect(await reopened.store.list(phone), isEmpty);
      expect(server.items['owner'], isEmpty);
    },
  );
  test('keeps a local collection on a server without the plugin', () async {
    final a = await openStickerTestDevice(
      MockClient(server.handle),
      url,
      phone,
      'local-only',
      'a',
    );
    await a.store.save(phone, animation);
    await a.sync.refresh(phone);
    expect(a.sync.failed(phone), isFalse);
    expect(server.items, isEmpty);
    expect(
      await (await a.store.list(phone)).single.readBytes(),
      orderedEquals(animation),
    );
  });
}
