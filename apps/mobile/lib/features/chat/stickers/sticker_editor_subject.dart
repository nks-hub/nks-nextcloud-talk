import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'sticker_editor_mask.dart';

const _channel = MethodChannel('com.nkshub.nextcloudtalk/sticker_subject');

Future<Uint8List?> liftStickerSubject(
  StickerMask mask, {
  int? x,
  int? y,
}) async {
  if (kIsWeb ||
      (defaultTargetPlatform != TargetPlatform.iOS &&
          defaultTargetPlatform != TargetPlatform.macOS)) {
    return null;
  }
  try {
    final coverage = await _channel.invokeMethod<Uint8List>('lift', {
      'width': mask.width,
      'height': mask.height,
      'rgba': mask.pixels,
      if (x != null && y != null)
        'point': [(x + .5) / mask.width, (y + .5) / mask.height],
    });
    if (coverage?.length == mask.width * mask.height &&
        coverage!.any((a) => a > 0)) {
      return coverage;
    }
  } on MissingPluginException {
    return null;
  } on PlatformException {
    return null;
  }
  return null;
}

/// On platforms without subject recognition, suggest a cutout only when the
/// file already has transparency or there is a consistent backdrop.
Uint8List? simpleStickerSubject(StickerMask mask) {
  final w = mask.width, h = mask.height;
  final count = w * h;
  final pixels = mask.pixels;
  if (w < 3 || h < 3) return null;
  var clear = 0, opaque = 0;
  for (var i = 3; i < pixels.length; i += 4) {
    if (pixels[i] < 16) clear++;
    if (pixels[i] >= 128) opaque++;
  }
  if (opaque == 0) return null;
  if (clear > count * .08) {
    return Uint8List(count)..fillRange(0, count, 255);
  }
  final border = [
    for (var x = 0; x < w; x++) ...[x, (h - 1) * w + x],
    for (var y = 1; y < h - 1; y++) ...[y * w, (y + 1) * w - 1],
  ];
  final color = [
    for (var c = 0; c < 3; c++)
      ([for (final p in border) pixels[p * 4 + c]]..sort())[border.length ~/ 2],
  ];
  bool backdrop(int p) {
    for (var c = 0; c < 3; c++) {
      if ((pixels[p * 4 + c] - color[c]).abs() > 28) return false;
    }
    return true;
  }

  if (border.where(backdrop).length < border.length * .94) return null;
  final visited = Uint8List(count);
  final queue = Int32List(count);
  var head = 0, tail = 0;
  void push(int i) {
    if (visited[i] == 0 && backdrop(i)) {
      visited[i] = 1;
      queue[tail++] = i;
    }
  }

  border.forEach(push);
  while (head < tail) {
    final p = queue[head++];
    if (p >= w) push(p - w);
    if (p < count - w) push(p + w);
    if (p % w != 0) push(p - 1);
    if (p % w != w - 1) push(p + 1);
  }
  if (count - tail < count * .03 || count - tail > count * .86) return null;
  return Uint8List.fromList([for (final v in visited) v == 0 ? 255 : 0]);
}
