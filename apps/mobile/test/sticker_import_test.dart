import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_import.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_png.dart';

import 'sticker_animation_test.dart' show animation;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'preserves an original animated sticker and finish byte for byte',
    () async {
      final original = StickerPng.withFinish(animation, StickerFinish.shiny);
      expect(await importSticker(original), same(original));
    },
  );
  test('imports GIF timing, transparency, loops and distinct frames', () async {
    final input = base64Decode(
      'R0lGODlhBAAEAIEAAAAAAP9kMgAAAAAAACH/C05FVFNDQVBFMi4wAwECAAAh+QQBCAAAACwAAAAABAAEAAAICwABCBQYYKDBgQEBACH5BAEQAAAALAEAAgABAAEAgQAAAP9kMlD/HgAAAAgEAAUEBAA7',
    );
    final result = await importSticker(input);
    expect(StickerPng.inspect(result).frames, 2);
    final codec = await ui.instantiateImageCodec(result);
    final original = await ui.instantiateImageCodec(input);
    try {
      expect(codec.repetitionCount, original.repetitionCount);
      for (final duration in [80, 160]) {
        final frame = await codec.getNextFrame();
        final source = await original.getNextFrame();
        try {
          expect(frame.duration.inMilliseconds, duration);
          final rgba = (await frame.image.toByteData())!;
          expect(rgba.getUint8(3), 0);
          expect(
            Uint8List.sublistView(rgba),
            orderedEquals(
              Uint8List.sublistView((await source.image.toByteData())!),
            ),
          );
        } finally {
          frame.image.dispose();
          source.image.dispose();
        }
      }
    } finally {
      codec.dispose();
      original.dispose();
    }
  });
  test('imports transparent WebP and rejects other files', () async {
    final input = base64Decode(
      'UklGRiAAAABXRUJQVlA4TBQAAAAvA8AAEA8wZPM/MvMf8BiBiP6HAA==',
    );
    final result = await importSticker(input);
    expect(StickerPng.inspect(result).frames, 1);
    final codec = await ui.instantiateImageCodec(result);
    try {
      final frame = await codec.getNextFrame();
      try {
        final rgba = (await frame.image.toByteData())!;
        expect(rgba.getUint8(3), 0);
        expect(rgba.getUint8(4 * 5 + 3), 255);
      } finally {
        frame.image.dispose();
      }
    } finally {
      codec.dispose();
    }
    await expectLater(importSticker(Uint8List(512)), throwsFormatException);
  });
}
