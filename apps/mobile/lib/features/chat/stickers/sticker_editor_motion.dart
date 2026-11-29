import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'sticker_animation_encoder.dart';
import 'sticker_editor_effect.dart';
import 'sticker_editor_image.dart';
import 'sticker_editor_mask.dart';
import 'sticker_png.dart';

Future<Uint8List?> styleStickerMotion(
  Uint8List source, {
  required StickerEffect effect,
  required String caption,
  required ui.TextDirection direction,
  required bool Function() cancelled,
  StickerFinish finish = StickerFinish.none,
}) async {
  if (effect == StickerEffect.original && caption.trim().isEmpty) return source;
  final count = StickerPng.inspect(source).frames;
  if (count < 2) throw const FormatException('No moving frames');
  final header = ByteData.sublistView(source);
  final edge = math
      .max(header.getUint32(16), header.getUint32(20))
      .clamp(96, 240);
  for (final size in {edge, 96}) {
    final codec = await ui.instantiateImageCodec(source);
    try {
      if (codec.frameCount != count) {
        throw const FormatException('Incomplete animation');
      }
      final png = StickerAnimationEncoder(
        count,
        math.max(0, codec.repetitionCount + 1),
      );
      for (var i = 0; i < count; i++) {
        if (cancelled()) return null;
        final frame = await codec.getNextFrame();
        try {
          final pixels = await frame.image.toByteData(
            format: ui.ImageByteFormat.rawStraightRgba,
          );
          if (pixels == null) {
            throw const FormatException('Missing frame pixels');
          }
          final mask = StickerMask(
            frame.image.width,
            frame.image.height,
            Uint8List.sublistView(pixels),
            selectAll: true,
          );
          final cutout = await StickerLayer.fromMask(mask, effect: effect);
          try {
            // Keep a common image origin so the animation retains its movement.
            final full = ui.Rect.fromLTWH(
              0,
              0,
              mask.width.toDouble(),
              mask.height.toDouble(),
            );
            final rendered = await exportSticker(
              StickerLayer(cutout.image, full),
              outline: effect == StickerEffect.outline,
              caption: caption,
              direction: direction,
              outputEdge: size,
            );
            png.add(rendered, frame.duration);
          } finally {
            cutout.image.dispose();
          }
        } finally {
          frame.image.dispose();
        }
        if (png.size + (finish == StickerFinish.none ? 0 : 13) >
            2 * 1024 * 1024 - 12) {
          break;
        }
        if (i == count - 1) return StickerPng.withFinish(png.finish(), finish);
      }
    } finally {
      codec.dispose();
    }
  }
  throw const FormatException('Styled animation exceeds sticker size');
}
