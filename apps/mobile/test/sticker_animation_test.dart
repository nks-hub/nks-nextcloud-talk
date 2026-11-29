import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_image.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_png.dart';

final animation = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAQAAAAECAYAAACp8Z5+AAAACGFjVEwAAAACAAAAAPONk3AAAAAaZmNUTAAAAAAAAAAEAAAABAAAAAAAAAAAAAMAFAAAOwre+wAAABVJREFUeJxj/M/A8J8BCTAhc4gTAACD0QIGBLwkRwAAABpmY1RMAAAAAQAAAAQAAAAEAAAAAAAAAAAAAQAFAADHXa4IAAAAGWZkQVQAAAACeJxjZPjP8J8BCTAhc4gTAACC0gIGSlxWuQAAAABJRU5ErkJggg==',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('rejects excessive animation frames before decoding', () {
    final bytes = Uint8List.fromList(animation);
    ByteData.sublistView(bytes).setUint32(41, 33);
    expect(() => StickerPng.inspect(bytes), throwsFormatException);
  });
  testWidgets(
    'reduced motion shows only the first frame and keeps the original',
    (tester) async {
      Future<Uint8List> show(bool still) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: still),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: StickerImage.memory(animation, excludeFromSemantics: true),
            ),
          ),
        );
        return (tester.widget<Image>(find.byType(Image)).image as MemoryImage)
            .bytes;
      }

      final poster = await show(true);
      expect(StickerPng.inspect(poster).frames, 1);
      final codec = (await tester.runAsync(
        () => ui.instantiateImageCodec(poster),
      ))!;
      try {
        final frame = (await tester.runAsync(codec.getNextFrame))!;
        try {
          final pixels = await tester.runAsync(() => frame.image.toByteData());
          expect(pixels!.getUint8(0), 255);
          expect(pixels.getUint8(1), 0);
        } finally {
          frame.image.dispose();
        }
      } finally {
        codec.dispose();
      }
      expect(await show(false), same(animation));
      await tester.pumpWidget(const SizedBox());
    },
  );
  test('sticker animation decodes both original frames', () async {
    final codec = await ui.instantiateImageCodec(animation);
    try {
      expect(codec.frameCount, 2);
      final first = (await codec.getNextFrame()).image;
      final second = (await codec.getNextFrame()).image;
      try {
        final a = await first.toByteData();
        final b = await second.toByteData();
        expect(a!.getUint8(0), 255);
        expect(b!.getUint8(1), 255);
      } finally {
        first.dispose();
        second.dispose();
      }
    } finally {
      codec.dispose();
    }
  });
}
