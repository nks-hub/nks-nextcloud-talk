import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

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
      final png = _AnimatedPng(count, math.max(0, codec.repetitionCount + 1));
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

/// Flutter encodes each composed frame. APNG reuses its compressed IDAT data.
class _AnimatedPng {
  _AnimatedPng(this.count, this.loops);
  final int count, loops;
  final _bytes = BytesBuilder(copy: false);
  int _sequence = 0;
  int get size => _bytes.length;

  void add(Uint8List png, Duration duration) {
    final data = ByteData.sublistView(png);
    final first = _sequence == 0;
    if (first) {
      _bytes.add(Uint8List.sublistView(png, 0, 33));
      final control = ByteData(8)
        ..setUint32(0, count)
        ..setUint32(4, loops);
      _chunk('acTL', Uint8List.sublistView(control));
    }
    // All frames are RGBA, full-canvas, and replace their predecessor.
    if (data.getUint8(24) != 8 || data.getUint8(25) != 6) {
      throw const FormatException('Unsupported rendered PNG');
    }
    final frame = ByteData(26)
      ..setUint32(0, _sequence++)
      ..setUint32(4, data.getUint32(16))
      ..setUint32(8, data.getUint32(20))
      ..setUint16(20, duration.inMilliseconds.clamp(1, 65535))
      ..setUint16(22, 1000);
    _chunk('fcTL', Uint8List.sublistView(frame));
    for (var offset = 33; offset < png.length;) {
      final length = data.getUint32(offset);
      if (data.getUint32(offset + 4) == 0x49444154) {
        if (first) {
          _bytes.add(Uint8List.sublistView(png, offset, offset + 12 + length));
        } else {
          final pixels = Uint8List(length + 4);
          ByteData.sublistView(pixels).setUint32(0, _sequence++);
          pixels.setRange(4, length + 4, png, offset + 8);
          _chunk('fdAT', pixels);
        }
      }
      offset += length + 12;
    }
  }

  Uint8List finish() {
    _chunk('IEND', Uint8List(0));
    return _bytes.takeBytes();
  }

  static final _crc = List<int>.generate(256, (n) {
    var c = n;
    for (var i = 0; i < 8; i++) {
      c = c.isOdd ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
    }
    return c;
  });

  void _chunk(String type, Uint8List payload) {
    final chunk = Uint8List(12 + payload.length);
    final bytes = ByteData.sublistView(chunk)..setUint32(0, payload.length);
    chunk.setRange(4, 8, type.codeUnits);
    chunk.setRange(8, 8 + payload.length, payload);
    var crc = 0xffffffff;
    for (var i = 4; i < chunk.length - 4; i++) {
      crc = _crc[(crc ^ chunk[i]) & 255] ^ (crc >>> 8);
    }
    bytes.setUint32(chunk.length - 4, crc ^ 0xffffffff);
    _bytes.add(chunk);
  }
}
