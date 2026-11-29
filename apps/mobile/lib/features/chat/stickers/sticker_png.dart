import 'dart:typed_data';

enum StickerFinish { none, shiny, puffy }

/// Reads animation controls before passing the original bytes to an image codec.
final class StickerPng {
  const StickerPng(this.frames, this.poster);
  final int frames;
  final Uint8List? poster;

  // A private ancillary PNG chunk after IHDR preserves the finish in stock
  // Talk attachments, including APNG. Other PNG viewers ignore it.
  static const _finishChunk = 0x6f74536b; // otSk
  static const _checksums = [0, 0xa6e93259, 0x3fe063e3];

  static StickerFinish finishOf(Uint8List png) {
    if (png.length < 58) return StickerFinish.none;
    final data = ByteData.sublistView(png);
    final index = png[41];
    if (data.getUint32(33) == 1 &&
        data.getUint32(37) == _finishChunk &&
        index > 0 &&
        index < _checksums.length &&
        data.getUint32(42) == _checksums[index]) {
      return StickerFinish.values[index];
    }
    return StickerFinish.none;
  }

  static Uint8List withFinish(Uint8List png, StickerFinish finish) {
    final previous = finishOf(png);
    if (previous == finish) return png;
    inspect(png);
    final after = previous == StickerFinish.none ? 33 : 46;
    final extra = finish == StickerFinish.none ? 0 : 13;
    final result = Uint8List(png.length - after + 33 + extra);
    if (result.length > 2 * 1024 * 1024) {
      throw const FormatException('Sticker too large');
    }
    result.setRange(0, 33, png);
    if (extra != 0) {
      ByteData.sublistView(result)
        ..setUint32(33, 1)
        ..setUint32(37, _finishChunk)
        ..setUint8(41, finish.index)
        ..setUint32(42, _checksums[finish.index]);
    }
    result.setRange(33 + extra, result.length, png, after);
    return result;
  }

  static StickerPng inspect(Uint8List bytes, {bool extractPoster = false}) {
    const ihdr = 0x49484452,
        actl = 0x6163544c,
        fctl = 0x6663544c,
        fdat = 0x66644154,
        idat = 0x49444154,
        iend = 0x49454e44;
    final data = ByteData.sublistView(bytes);
    if (bytes.length < 45 ||
        bytes.length > 2 * 1024 * 1024 ||
        data.getUint32(0) != 0x89504e47 ||
        data.getUint32(4) != 0x0d0a1a0a ||
        data.getUint32(8) != 13 ||
        data.getUint32(12) != ihdr) {
      throw const FormatException('Invalid sticker PNG');
    }
    final width = data.getUint32(16), height = data.getUint32(20);
    if (width < 1 || width > 1024 || height < 1 || height > 1024) {
      throw const FormatException('Invalid sticker dimensions');
    }
    var frames = 0, controls = 0, nextSequence = 0;
    var hasImage = false;
    final poster = extractPoster
        ? (BytesBuilder(copy: false)..add(Uint8List.sublistView(bytes, 0, 8)))
        : null;
    for (var offset = 8; offset <= bytes.length - 12;) {
      final length = data.getUint32(offset);
      final type = data.getUint32(offset + 4);
      final end = offset + 12 + length;
      if (end > bytes.length) throw const FormatException('Truncated sticker');
      final start = offset + 8;
      if (type == actl) {
        if (length != 8 || frames != 0 || hasImage) {
          throw const FormatException('Invalid animation header');
        }
        frames = data.getUint32(start);
        if (frames < 1 || frames > 32 || width > 512 || height > 512) {
          throw const FormatException('Sticker animation exceeds the limit');
        }
      } else if (type == fctl || type == fdat) {
        if (frames == 0 ||
            length < 4 ||
            data.getUint32(start) != nextSequence++) {
          throw const FormatException('Invalid animation sequence');
        }
        if (type == fctl) {
          if (length != 26 || ++controls > frames) {
            throw const FormatException('Invalid animation frame');
          }
          final w = data.getUint32(start + 4), h = data.getUint32(start + 8);
          if (w == 0 ||
              h == 0 ||
              w + data.getUint32(start + 12) > width ||
              h + data.getUint32(start + 16) > height ||
              data.getUint8(start + 24) > 2 ||
              data.getUint8(start + 25) > 1) {
            throw const FormatException('Invalid frame bounds');
          }
        } else if (controls == 0 || !hasImage) {
          throw const FormatException('Missing animation frame');
        }
      } else {
        if (type == idat) hasImage = true;
        poster?.add(Uint8List.sublistView(bytes, offset, end));
        if (type == iend) {
          if (length != 0 ||
              end != bytes.length ||
              !hasImage ||
              controls != frames) {
            throw const FormatException('Incomplete sticker');
          }
          return StickerPng(
            frames == 0 ? 1 : frames,
            frames > 1 ? poster?.takeBytes() : null,
          );
        }
      }
      offset = end;
    }
    throw const FormatException('Missing PNG end');
  }
}
