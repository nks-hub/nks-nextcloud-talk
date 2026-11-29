import 'dart:typed_data';

/// Flutter encodes each composed frame. APNG reuses its compressed IDAT data.
final class StickerAnimationEncoder {
  StickerAnimationEncoder(this.count, this.loops);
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
