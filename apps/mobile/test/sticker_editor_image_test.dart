import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_editor_image.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_editor_mask.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'touch follows the connected subject across its inner color boundary',
    () {
      const w = 23, h = 15;
      final pixels = Uint8List(w * h * 4);
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final i = y * w + x;
          pixels[i * 4 + 3] = 255;
          if (x >= 4 && x <= 12 && y >= 3 && y <= 11) {
            pixels[i * 4] = x < 9 ? 240 : 190;
            pixels[i * 4 + 1] = 63;
          }
        }
      }
      pixels[(7 * w + 17) * 4] = 240;
      pixels[(7 * w + 17) * 4 + 1] = 63;
      final mask = StickerMask(w, h, pixels, selectAll: false)..selectAt(6, 7);
      expect(mask.coverage[7 * w + 11], 255);
      expect(mask.coverage[7 * w + 17], 0);
      expect(mask.coverage[0], 0);
      final before = Uint8List.fromList(mask.coverage);
      mask.stroke(7, 7, 7, 9, 1.5, false);
      expect(mask.coverage[8 * w + 7], 0);
      mask.stroke(7, 7, 17, 7, 1.5, true);
      for (var x = 7; x <= 17; x++) {
        expect(mask.coverage[7 * w + x], 255);
      }
      expect(before[7 * w + 17], 0);
    },
  );

  test(
    'export preserves source transparency, creates an outline and renders the new caption',
    () async {
      const w = 20, h = 18;
      final pixels = Uint8List(w * h * 4);
      for (var y = 4; y < 14; y++) {
        for (var x = 5; x < 15; x++) {
          final i = (y * w + x) * 4;
          pixels[i] = 255;
          pixels[i + 3] = x == 5 ? 100 : 255;
        }
      }
      final mask = StickerMask(w, h, pixels, selectAll: true);
      final layer = await StickerLayer.fromMask(mask);
      addTearDown(layer.image.dispose);
      final original = await exportSticker(
        layer,
        outline: false,
        caption: '',
        direction: ui.TextDirection.ltr,
        preserveCanvas: true,
      );
      final originalArt = await StickerSource.decode(original, isSticker: true);
      addTearDown(originalArt.image.dispose);
      expect(originalArt.mask.width, w);
      expect(originalArt.mask.height, h);
      expect(originalArt.mask.pixels[(7 * w + 5) * 4 + 3], 100);
      expect(originalArt.mask.pixels[3], 0);
      final outlined = await exportSticker(
        layer,
        outline: true,
        caption: 'Ahoj!',
        direction: ui.TextDirection.ltr,
      );
      final result = await StickerSource.decode(outlined, isSticker: true);
      addTearDown(result.image.dispose);
      expect(result.mask.width, stickerEdge);
      expect(result.mask.pixels[3], 0);
      var whiteAroundArt = 0, captionPixels = 0;
      for (var y = 0; y < stickerEdge; y++) {
        for (var x = 0; x < stickerEdge; x++) {
          final i = (y * stickerEdge + x) * 4;
          final p = result.mask.pixels;
          if (y < 400 && p[i + 1] > 220 && p[i + 2] > 220 && p[i + 3] > 170) {
            whiteAroundArt++;
          }
          if (y > 462 && p[i + 3] > 100) captionPixels++;
        }
      }
      expect(whiteAroundArt, greaterThan(100));
      expect(captionPixels, greaterThan(100));
      expect(mask.pixels[(7 * w + 5) * 4 + 3], 100);
    },
  );

  test(
    'JPEG orientation six turns a wide red-left frame into a red-top portrait',
    () async {
      // A 16 x 8 synthetic red/blue JPEG, EXIF orientation 6 (clockwise).
      const jpeg =
          '/9j/4AAQSkZJRgABAQAAAQABAAD/4QAiRXhpZgAATU0AKgAAAAgAAQESAAMAAAABAAYAAAAAAAD/2wBDAAIBAQEBAQIBAQECAgICAgQDAgICAgUEBAMEBgUGBgYFBgYGBwkIBgcJBwYGCAsICQoKCgoKBggLDAsKDAkKCgr/2wBDAQICAgICAgUDAwUKBwYHCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgoKCgr/wAARCAAIABADAREAAhEBAxEB/8QAFAABAAAAAAAAAAAAAAAAAAAACP/EABQQAQAAAAAAAAAAAAAAAAAAAAD/xAAWAQEBAQAAAAAAAAAAAAAAAAAKCAn/xAAUEQEAAAAAAAAAAAAAAAAAAAAA/9oADAMBAAIRAxEAPwAXpTb+CGVQNe//2Q==';
      final s = await StickerSource.decode(
        base64Decode(jpeg),
        isSticker: false,
      );
      addTearDown(s.image.dispose);
      expect((s.mask.width, s.mask.height), (8, 16));
      expect(s.mask.pixels[(2 * 8 + 4) * 4], greaterThan(200));
      expect(s.mask.pixels[(14 * 8 + 4) * 4 + 2], greaterThan(200));
    },
  );

  test(
    'large bitmap is decoded to a bounded working size; invalid input fails',
    () async {
      final recorder = ui.PictureRecorder();
      ui.Canvas(
        recorder,
      ).drawColor(const ui.Color(0xff137444), ui.BlendMode.src);
      final picture = recorder.endRecording();
      final image = await picture.toImage(2000, 1000);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      picture.dispose();
      final s = await StickerSource.decode(
        data!.buffer.asUint8List(),
        isSticker: true,
      );
      addTearDown(s.image.dispose);
      expect((s.mask.width, s.mask.height), (512, 256));
      await expectLater(
        StickerSource.decode(Uint8List(0), isSticker: false),
        throwsFormatException,
      );
      await expectLater(
        StickerSource.decode(Uint8List.fromList([1, 2, 3]), isSticker: false),
        throwsA(anything),
      );
    },
  );
}
