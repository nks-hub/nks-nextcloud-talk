import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_editor_mask.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_subject_estimate.dart';

void main() {
  const w = 100, h = 70;
  StickerMask photo({bool pair = false, bool empty = false}) {
    final pixels = Uint8List(w * h * 4);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final foreground =
            !empty &&
            y >= 20 &&
            y <= 49 &&
            (x >= 15 && x <= 39 || pair && x >= 60 && x <= 84);
        final colour = foreground
            ? (x.isEven ? [60, 165, 52] : [90, 185, 87])
            : ((x ~/ 8 + y ~/ 10).isEven ? [140, 117, 145] : [175, 158, 164]);
        pixels.setAll((y * w + x) * 4, [...colour, 255]);
      }
    }
    return StickerMask(w, h, pixels, selectAll: false);
  }

  test('isolates an off-centre object against a patterned backdrop', () {
    final out = estimateStickerSubject(photo())!;
    expect(out[32 * w + 25], 255);
    expect(out[2 * w + 5], 0);
    final area = out.where((p) => p >= 128).length;
    expect(area, inInclusiveRange(700, 800));
  });
  test('requires a tap for two equal subjects and follows the chosen one', () {
    final mask = photo(pair: true);
    expect(estimateStickerSubject(mask), isNull);
    final out = estimateStickerSubject(mask, x: 72, y: 32)!;
    expect(out[32 * w + 70], 255);
    expect(out[32 * w + 25], 0);
    expect(estimateStickerSubject(photo(empty: true)), isNull);
  });

  test('keeps both colours of a tilted object and preserves source holes', () {
    const width = 300, height = 188;
    final pixels = Uint8List(width * height * 4);
    final truth = Uint8List(width * height);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final p = y * width + x;
        final dx = x - 133, dy = y - 98 + .27 * dx;
        final object = dx * dx / (92 * 92) + dy * dy / (24 * 24) < 1;
        final hole = (dx - 18) * (dx - 18) + dy * dy < 40;
        final shade = (x ~/ 7 + y ~/ 5).isEven ? 8 : -8;
        final (r, g, b) = object
            ? (x < 123 ? (177, 67, 51) : (192, 166, 84))
            : (106 + y ~/ 8, 137 + x ~/ 10, 155 + y ~/ 12);
        pixels.setAll(p * 4, [r + shade, g + shade, b + shade, hole ? 0 : 255]);
        if (object && !hole) truth[p] = 1;
      }
    }
    final input = StickerMask(width, height, pixels, selectAll: false);
    final result = estimateStickerSubject(input, x: 104, y: 105)!;
    var overlap = 0, union = 0;
    for (var i = 0; i < truth.length; i++) {
      if (truth[i] != 0 || result[i] >= 128) union++;
      if (truth[i] != 0 && result[i] >= 128) overlap++;
      if (pixels[i * 4 + 3] == 0) expect(result[i], 0);
    }
    expect(overlap / union, greaterThan(.90));
    expect(input.coverage.every((a) => a == 0), isTrue);
    expect(estimateStickerSubject(input, x: 151, y: 93), isNull);
  });
}
