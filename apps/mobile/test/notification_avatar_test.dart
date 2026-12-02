import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:nextcloudtalk/data/conversation_avatar_repository.dart';
import 'package:nextcloudtalk/features/push/notification_avatar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('normalizes SVG and raster portraits for native notifications', () async {
    final svg = ConversationAvatarImage(
      contentType: 'image/svg+xml',
      body: Uint8List.fromList(
        utf8.encode(
          '<svg xmlns="http://www.w3.org/2000/svg" width="1000" height="1000">'
          '<rect width="1000" height="1000" fill="#cf2817"/></svg>',
        ),
      ),
    );
    final png = (await notificationAvatarPng(svg))!;
    final raster = ConversationAvatarImage(contentType: 'image/png', body: png);
    final codec = await ui.instantiateImageCodec(
      (await notificationAvatarPng(raster))!,
    );
    addTearDown(codec.dispose);
    final frame = await codec.getNextFrame();
    addTearDown(frame.image.dispose);
    expect([frame.image.width, frame.image.height], [96, 96]);
    final pixels = (await frame.image.toByteData())!;
    expect(pixels.getUint32(4 * (48 * 96 + 48)), 0xcf2817ff);
  });

  test(
    'the native Android cache isolates accounts and removes obsolete portraits',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'notification-portraits-test',
      );
      final original = PathProviderPlatform.instance;
      PathProviderPlatform.instance = _TemporaryDirectory(directory);
      addTearDown(() async {
        PathProviderPlatform.instance = original;
        await directory.delete(recursive: true);
      });
      final photo = Uint8List.fromList([1, 2]);
      for (final id in ['a', 'b']) {
        expect(
          await writeAndroidNotificationAvatars(
            id,
            {'room': 'Peer'},
            {'room': photo},
          ),
          1,
        );
      }
      Future<int> files() =>
          directory.list(recursive: true).where((e) => e is File).length;
      expect(await files(), 2);
      await writeAndroidNotificationAvatars('a', {}, {}, keepRooms: []);
      expect(await files(), 1);
      await pruneAndroidNotificationAccounts(['a']);
      expect(await files(), 0);
    },
  );

  test('invalid portraits do not prevent notification delivery', () async {
    final image = ConversationAvatarImage(
      contentType: 'image/png',
      body: Uint8List.fromList([0xff, 0x00]),
    );
    expect(await notificationAvatarPng(image), isNull);
  });
}

class _TemporaryDirectory extends PathProviderPlatform {
  _TemporaryDirectory(this.directory);
  final Directory directory;

  @override
  Future<String?> getTemporaryPath() async => directory.path;
}
