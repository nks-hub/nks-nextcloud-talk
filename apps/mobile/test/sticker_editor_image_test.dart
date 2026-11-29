import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_editor_effect.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_editor_image.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_editor_mask.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_editor_subject.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'each finish changes the exported artwork while retaining its silhouette',
    () async {
      const side = 24;
      final rgba = Uint8List(side * side * 4);
      for (var y = 4; y < 20; y++) {
        for (var x = 4; x < 20; x++) {
          rgba.setRange((y * side + x) * 4, (y * side + x) * 4 + 4, [
            60 + x * 5,
            78 + y * 4,
            123,
            255,
          ]);
        }
      }
      final mask = StickerMask(side, side, rgba, selectAll: true);
      final finishes = <String>{};
      for (final effect in StickerEffect.values) {
        final layer = await StickerLayer.fromMask(mask, effect: effect);
        addTearDown(layer.image.dispose);
        final png = await exportSticker(
          layer,
          outline: effect == StickerEffect.outline,
          caption: '',
          direction: ui.TextDirection.ltr,
        );
        finishes.add(base64Encode(png));
        final art = await StickerSource.decode(png, isSticker: true);
        addTearDown(art.image.dispose);
        expect(art.mask.pixels[3], 0);
        expect(art.mask.pixels[(256 * 512 + 256) * 4 + 3], 255);
      }
      expect(finishes, hasLength(StickerEffect.values.length));
    },
  );

  test(
    'an uncertain automatic selection keeps the manual editor available',
    () {
      const side = 32;
      final rgba = Uint8List(side * side * 4);
      for (var i = 0; i < side * side; i++) {
        rgba.setRange(i * 4, i * 4 + 4, [120, 80, 60, 255]);
      }
      final mask = StickerMask(side, side, rgba, selectAll: false);
      expect(simpleStickerSubject(mask), isNull);
      for (var x = 0; x < side; x++) {
        rgba[x * 4] = x.isEven ? 0 : 255;
      }
      expect(simpleStickerSubject(mask), isNull);
      expect(mask.coverage.every((a) => a == 0), isTrue);
    },
  );

  test(
    'box follows a two-color subject and leaves adjacent objects and transparent holes out',
    () {
      const w = 110, h = 74;
      final pixels = Uint8List(w * h * 4);
      final expected = <int>{};
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final p = y * w + x;
          final body =
              (x - 42) * (x - 42) / 576 + (y - 38) * (y - 38) / 400 < 1;
          final neighbor = (x - 77) * (x - 77) + (y - 44) * (y - 44) < 100;
          final hole = (x - 44) * (x - 44) + (y - 31) * (y - 31) < 20;
          final colored = body || neighbor;
          pixels[p * 4] = colored ? (y < 35 ? 223 : 160) : 34;
          pixels[p * 4 + 1] = colored ? 91 : 60;
          pixels[p * 4 + 2] = colored ? 22 : 82;
          pixels[p * 4 + 3] = hole ? 0 : 255;
          if (body && !hole) expected.add(p);
        }
      }
      final mask = StickerMask(w, h, pixels, selectAll: false)
        ..selectBox(69, 62, 15, 14);
      final selected = {
        for (var i = 0; i < w * h; i++)
          if (mask.coverage[i] > 0) i,
      };
      expect(
        selected.intersection(expected).length /
            selected.union(expected).length,
        greaterThan(.95),
      );
      expect(mask.coverage[31 * w + 44], 0);
      expect(mask.coverage[44 * w + 76], 0);
      expect(mask.coverage[15 * w + 16], 0);
    },
  );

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
