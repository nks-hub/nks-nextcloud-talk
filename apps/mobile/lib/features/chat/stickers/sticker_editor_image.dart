import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/foundation.dart' show compute;

import 'sticker_editor_effect.dart';
import 'sticker_editor_mask.dart';

const stickerEdge = 512;

final class StickerSource {
  const StickerSource(this.image, this.mask);
  final ui.Image image;
  final StickerMask mask;

  static Future<StickerSource> decode(
    Uint8List bytes, {
    required bool isSticker,
  }) async {
    if (bytes.isEmpty || bytes.length > 24 * 1024 * 1024) {
      throw const FormatException('Image size outside editor limits');
    }
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    ui.ImageDescriptor? descriptor;
    ui.Codec? codec;
    ui.Image? image;
    try {
      descriptor = await ui.ImageDescriptor.encoded(buffer);
      final w = descriptor.width, h = descriptor.height;
      final jpeg =
          bytes.length >= 3 &&
          bytes[0] == 255 &&
          bytes[1] == 216 &&
          bytes[2] == 255;
      // JPEG decoders can subsample in the codec; other formats may allocate
      // a full-size frame before the engine returns the scaled image.
      final pixelLimit = (jpeg ? 64 : 24) * 1000 * 1000;
      if (w < 1 || h < 1 || w > 20000 || h > 20000 || w * h > pixelLimit) {
        throw const FormatException('Image dimensions outside editor limits');
      }
      // Flutter's encoded descriptor and frame both apply EXIF orientation.
      final scale = math.min(1.0, stickerEdge / math.max(w, h));
      codec = await descriptor.instantiateCodec(
        targetWidth: math.max(1, (w * scale).round()),
        targetHeight: math.max(1, (h * scale).round()),
      );
      image = (await codec.getNextFrame()).image;
      final data = await image.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      );
      if (data == null) throw const FormatException('Image pixels unavailable');
      final source = StickerSource(
        image,
        StickerMask(
          image.width,
          image.height,
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          selectAll: isSticker,
        ),
      );
      image = null;
      return source;
    } finally {
      image?.dispose();
      codec?.dispose();
      descriptor?.dispose();
      buffer.dispose();
    }
  }
}

final class StickerLayer {
  const StickerLayer(this.image, this.bounds);
  final ui.Image image;
  final Rect bounds;

  static Future<StickerLayer> fromMask(
    StickerMask mask, {
    StickerEffect effect = StickerEffect.original,
  }) async {
    final rgba = switch (effect) {
      StickerEffect.original ||
      StickerEffect.outline => stickerEffectPixels(mask, effect),
      _ => await compute(_effectBytes, (mask, effect)),
    };
    var left = mask.width, top = mask.height, right = -1, bottom = -1;
    for (var i = 0; i < mask.coverage.length; i++) {
      final offset = i * 4;
      final a = rgba[offset + 3];
      if (a == 0) continue;
      final x = i % mask.width, y = i ~/ mask.width;
      left = math.min(left, x);
      right = math.max(right, x);
      top = math.min(top, y);
      bottom = math.max(bottom, y);
    }
    final buffer = await ui.ImmutableBuffer.fromUint8List(rgba);
    final descriptor = ui.ImageDescriptor.raw(
      buffer,
      width: mask.width,
      height: mask.height,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    ui.Codec? codec;
    try {
      codec = await descriptor.instantiateCodec();
      final image = (await codec.getNextFrame()).image;
      final bounds = right < left
          ? Rect.zero
          : Rect.fromLTRB(
              left.toDouble(),
              top.toDouble(),
              right + 1.0,
              bottom + 1.0,
            );
      return StickerLayer(image, bounds);
    } finally {
      codec?.dispose();
      descriptor.dispose();
      buffer.dispose();
    }
  }
}

Uint8List _effectBytes((StickerMask, StickerEffect) job) =>
    stickerEffectPixels(job.$1, job.$2);

void paintStickerLayer(
  Canvas canvas,
  StickerLayer layer,
  Rect from,
  Rect to,
  double outline,
) {
  final paint = Paint()..filterQuality = FilterQuality.medium;
  if (outline > 0) {
    paint.colorFilter = const ColorFilter.mode(
      Color(0xffffffff),
      BlendMode.srcIn,
    );
    for (var i = 0; i < 20; i++) {
      final angle = 2 * math.pi * i / 20;
      canvas.drawImageRect(
        layer.image,
        from,
        to.shift(Offset(math.cos(angle), math.sin(angle)) * outline),
        paint,
      );
    }
    paint.colorFilter = null;
  }
  canvas.drawImageRect(layer.image, from, to, paint);
}

TextPainter _caption(
  String text,
  double size,
  TextDirection direction,
  Paint foreground,
) {
  return TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontSize: size,
        height: 1.2,
        fontWeight: FontWeight.w700,
        foreground: foreground,
      ),
    ),
    textAlign: TextAlign.center,
    textDirection: direction,
    maxLines: 3,
  )..layout(maxWidth: stickerEdge - 32);
}

void paintStickerComposition(
  Canvas canvas,
  StickerLayer layer, {
  required bool outline,
  required String caption,
  required TextDirection direction,
  bool preserveCanvas = false,
}) {
  final label = caption.trim();
  if (preserveCanvas && label.isEmpty && !outline) {
    final from = Rect.fromLTWH(
      0,
      0,
      layer.image.width.toDouble(),
      layer.image.height.toDouble(),
    );
    const area = Rect.fromLTWH(0, 0, 512, 512);
    final to = Alignment.center.inscribe(
      applyBoxFit(BoxFit.contain, from.size, area.size).destination,
      area,
    );
    paintStickerLayer(canvas, layer, from, to, 0);
    return;
  }
  var size = 44.0;
  final white = Paint()..color = const Color(0xffffffff);
  TextPainter? fill, border;
  try {
    if (label.isNotEmpty) {
      fill = _caption(label, size, direction, white);
      while (fill!.didExceedMaxLines && size > 12) {
        fill.dispose();
        size -= 2;
        fill = _caption(label, size, direction, white);
      }
      border = _caption(
        label,
        size,
        direction,
        Paint()
          ..color = const Color(0xff202024)
          ..style = PaintingStyle.stroke
          ..strokeWidth = size * .12
          ..strokeJoin = StrokeJoin.round,
      );
    }
    final available = Rect.fromLTRB(
      12,
      12,
      stickerEdge - 12,
      stickerEdge - 12 - (fill == null ? 0 : fill.height + 10),
    );
    final source = layer.bounds;
    final dimensions = applyBoxFit(
      BoxFit.contain,
      source.size,
      available.size,
    ).destination;
    final to = Alignment.center.inscribe(dimensions, available);
    paintStickerLayer(canvas, layer, source, to, outline ? 5 : 0);
    if (fill != null && border != null) {
      final origin = Offset(
        (stickerEdge - fill.width) / 2,
        available.bottom + 10,
      );
      border.paint(canvas, origin);
      fill.paint(canvas, origin);
    }
  } finally {
    fill?.dispose();
    border?.dispose();
  }
}

Future<Uint8List> exportSticker(
  StickerLayer layer, {
  required bool outline,
  required String caption,
  required TextDirection direction,
  bool preserveCanvas = false,
  int outputEdge = stickerEdge,
}) async {
  if (layer.bounds.isEmpty) throw const FormatException('Nothing selected');
  Future<Uint8List> encode(ui.Image image) async {
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    if (bytes == null) throw const FormatException('PNG encoding failed');
    return bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);
  }

  if (preserveCanvas && caption.trim().isEmpty && !outline) {
    return encode(layer.image);
  }
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(outputEdge / stickerEdge);
  paintStickerComposition(
    canvas,
    layer,
    outline: outline,
    caption: caption,
    direction: direction,
    preserveCanvas: preserveCanvas,
  );
  final picture = recorder.endRecording();
  ui.Image? image;
  try {
    image = await picture.toImage(outputEdge, outputEdge);
    return await encode(image);
  } finally {
    image?.dispose();
    picture.dispose();
  }
}
