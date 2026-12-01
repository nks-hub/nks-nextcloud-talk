import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'sticker_animation_encoder.dart';
import 'sticker_library.dart';
import 'sticker_png.dart';

const stickerInputByteLimit = 24 * 1024 * 1024;

/// The library and stock Talk clients share PNG as their portable format.
Future<Uint8List> importSticker(Uint8List bytes) async {
  if (bytes.length < 12 || bytes.length > stickerInputByteLimit) {
    throw const FormatException('Invalid sticker file size');
  }
  final data = ByteData.sublistView(bytes);
  final png =
      data.getUint32(0) == 0x89504e47 && data.getUint32(4) == 0x0d0a1a0a;
  final gif =
      data.getUint32(0) == 0x47494638 &&
      (data.getUint16(4) == 0x3761 || data.getUint16(4) == 0x3961);
  final webp =
      data.getUint32(0) == 0x52494646 && data.getUint32(8) == 0x57454250;
  if (!png && !gif && !webp) {
    throw const FormatException('Unknown sticker format');
  }
  int? expectedFrames;
  if (png) {
    try {
      StickerPng.inspect(bytes);
      return bytes;
    } on FormatException {
      // Some decoders expose only the first frame of an APNG.
      for (var offset = 8; offset + 12 <= bytes.length;) {
        final type = data.getUint32(offset + 4);
        if (type == 0x6163544c) {
          if (data.getUint32(offset) != 8 || offset + 20 > bytes.length) {
            throw const FormatException('Invalid animation control');
          }
          expectedFrames = data.getUint32(offset + 8);
          if (expectedFrames < 1 || expectedFrames > _inputFrameLimit) {
            throw const FormatException('Unsupported frame count');
          }
          break;
        }
        if (type == 0x49444154) break;
        offset += 12 + data.getUint32(offset);
      }
    }
  }
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  try {
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    try {
      if (descriptor.width * descriptor.height > 24 * 1024 * 1024) {
        throw const FormatException('Sticker dimensions too large');
      }
      for (final edge in [512, 256, 128]) {
        final scale = math.min(
          1.0,
          edge / math.max(descriptor.width, descriptor.height),
        );
        final codec = await descriptor.instantiateCodec(
          targetWidth: math.max(1, (descriptor.width * scale).round()),
          targetHeight: math.max(1, (descriptor.height * scale).round()),
        );
        try {
          if (expectedFrames != null && codec.frameCount != expectedFrames) {
            throw const FormatException('Cannot preserve animation');
          }
          final result = await _encode(codec);
          if (result != null) {
            return png
                ? StickerPng.withFinish(result, StickerPng.finishOf(bytes))
                : result;
          }
        } finally {
          codec.dispose();
        }
      }
    } finally {
      descriptor.dispose();
    }
  } finally {
    buffer.dispose();
  }
  throw const FormatException('Sticker exceeds library size');
}

const _inputFrameLimit = 512;

Future<Uint8List?> _encode(ui.Codec codec) async {
  final count = codec.frameCount;
  if (count < 1 || count > _inputFrameLimit) {
    throw const FormatException('Unsupported frame count');
  }
  // A sticker holds 32 frames. A longer animation keeps every step-th one,
  // shown for as long as the frames it stands for.
  final step = (count / 32).ceil();
  final animation = StickerAnimationEncoder(
    (count / step).ceil(),
    codec.repetitionCount + 1,
  );
  Uint8List? kept;
  var shown = Duration.zero;
  for (var i = 0; i < count; i++) {
    final frame = await codec.getNextFrame();
    try {
      if (i % step != 0) {
        shown += frame.duration;
        continue;
      }
      if (kept != null) animation.add(kept, shown);
      shown = frame.duration;
      final recorder = ui.PictureRecorder();
      ui.Canvas(recorder).drawImage(frame.image, ui.Offset.zero, ui.Paint());
      final picture = recorder.endRecording();
      try {
        final rendered = await picture.toImage(
          frame.image.width,
          frame.image.height,
        );
        try {
          final data = await rendered.toByteData(
            format: ui.ImageByteFormat.png,
          );
          if (data == null) throw const FormatException('Unreadable sticker');
          final png = Uint8List.sublistView(data);
          if (count == 1) {
            return png.length <= StickerLibrary.maxItemBytes ? png : null;
          }
          kept = png;
        } finally {
          rendered.dispose();
        }
      } finally {
        picture.dispose();
      }
    } finally {
      frame.image.dispose();
    }
    if (animation.size + kept.length + 12 >
        StickerLibrary.maxItemBytes) {
      return null;
    }
  }
  animation.add(kept!, shown);
  return animation.finish();
}
