import 'dart:math' as math;
import 'dart:typed_data';

import 'sticker_editor_mask.dart';

enum StickerEffect { original, outline, comic, puffy, shiny }

Uint8List stickerEffectPixels(StickerMask mask, StickerEffect effect) {
  final w = mask.width, h = mask.height, source = mask.pixels;
  final art = Uint8List(source.length);
  final bevel = math.max(1, (math.min(w, h) * .025).round());
  int opacity(int x, int y) {
    if (x < 0 || x >= w || y < 0 || y >= h) return 0;
    final i = y * w + x;
    return (source[i * 4 + 3] * mask.coverage[i] + 127) ~/ 255;
  }

  int luma(int p) =>
      (source[p] * 77 + source[p + 1] * 150 + source[p + 2] * 29) >> 8;

  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final a = opacity(x, y);
      if (a == 0) continue;
      final p = (y * w + x) * 4;
      var r = source[p], g = source[p + 1], b = source[p + 2];
      switch (effect) {
        case StickerEffect.comic:
          final shade = luma(p);
          final edge = math.max(
            x > 0 ? (shade - luma(p - 4)).abs() : 0,
            y > 0 ? (shade - luma(p - w * 4)).abs() : 0,
          );
          final ink = edge > 30 || (shade < 96 && x % 5 == 0 && y % 5 == 0);
          int poster(int c) =>
              ink ? (c * .22).round() : ((c * 5 / 255).round() * 51);
          r = poster(r);
          g = poster(g);
          b = poster(b);
        case StickerEffect.puffy:
          final highlight =
              (a - opacity(x - bevel, y - bevel)).clamp(0, 255) / 255;
          final shadow =
              (a - opacity(x + bevel, y + bevel)).clamp(0, 255) / 255;
          int emboss(int c) =>
              (c * (1 - .36 * shadow) + (255 - c) * (.07 + .58 * highlight))
                  .round();
          r = emboss(r);
          g = emboss(g);
          b = emboss(b);
        case StickerEffect.shiny:
          final position = x / w + y / h * .55;
          final glint = math.pow(
            (1 - (position - .76).abs() * 4.8).clamp(0, 1),
            2,
          );
          int foil(int c, double phase) {
            final hue = .5 + .5 * math.cos(position * 8 + phase);
            return (c * .72 + 255 * hue * .28 + (255 - c) * glint * .67)
                .round();
          }
          r = foil(r, 0);
          g = foil(g, 2.1);
          b = foil(b, 4.2);
        case StickerEffect.original:
        case StickerEffect.outline:
          break;
      }
      art[p] = (r.clamp(0, 255) * a + 127) ~/ 255;
      art[p + 1] = (g.clamp(0, 255) * a + 127) ~/ 255;
      art[p + 2] = (b.clamp(0, 255) * a + 127) ~/ 255;
      art[p + 3] = a;
    }
  }
  return art;
}
