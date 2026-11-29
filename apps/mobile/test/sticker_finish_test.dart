import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_image.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_png.dart';

import 'sticker_animation_test.dart' show animation;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'the finish survives transfer without changing animation frames',
    () async {
      final shiny = StickerPng.withFinish(animation, StickerFinish.shiny);
      final puffy = StickerPng.withFinish(shiny, StickerFinish.puffy);
      expect(StickerPng.finishOf(puffy), StickerFinish.puffy);
      expect(
        StickerPng.withFinish(puffy, StickerFinish.none),
        orderedEquals(animation),
      );
      final codec = await ui.instantiateImageCodec(puffy);
      try {
        expect(codec.frameCount, 2);
        for (var i = 0; i < 2; i++) {
          final frame = await codec.getNextFrame();
          try {
            expect((await frame.image.toByteData())!.getUint8(i), 255);
          } finally {
            frame.image.dispose();
          }
        }
      } finally {
        codec.dispose();
      }
    },
  );

  testWidgets(
    'tilt moves the highlight and reduced motion stops the sensor',
    (tester) async {
      const channel = EventChannel('com.nkshub.nextcloudtalk/sticker_tilt');
      final messenger = tester.binding.defaultBinaryMessenger;
      late MockStreamHandlerEventSink sensor;
      var listens = 0, cancels = 0;
      messenger.setMockStreamHandler(
        channel,
        MockStreamHandler.inline(
          onListen: (_, sink) {
            listens++;
            sensor = sink;
          },
          onCancel: (_) {
            cancels++;
          },
        ),
      );
      addTearDown(() => messenger.setMockStreamHandler(channel, null));
      final boundary = GlobalKey();
      Widget surface(bool still) => MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: Center(
          child: RepaintBoundary(
            key: boundary,
            child: const StickerFinishView(
              finish: StickerFinish.shiny,
              child: SizedBox(
                width: 80,
                height: 40,
                child: ColoredBox(color: Color(0xff363636)),
              ),
            ),
          ),
        ),
      );
      Future<Uint8List> pixels(double x) async {
        sensor.success([x, .1]);
        await tester.pump();
        await tester.pump();
        return (await tester.runAsync(() async {
          final paint =
              boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await paint.toImage();
          try {
            return Uint8List.sublistView((await image.toByteData())!);
          } finally {
            image.dispose();
          }
        }))!;
      }

      await tester.pumpWidget(surface(false));
      await tester.pump();
      expect(listens, 1);
      final left = await pixels(-.8);
      final right = await pixels(.8);
      expect(right, isNot(orderedEquals(left)));
      await tester.pumpWidget(surface(true));
      await tester.pump();
      expect(cancels, 1);
      expect(find.byType(ShaderMask), findsNothing);
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );
}
