import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'sticker_editor_mask.dart';
import 'sticker_desktop_subject.dart';
import 'sticker_subject_estimate.dart';

const _channel = MethodChannel('com.nkshub.nextcloudtalk/sticker_subject');

Future<Uint8List?> liftStickerSubject(
  StickerMask mask, {
  int? x,
  int? y,
}) async {
  final native =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);
  if (x == null && y == null) {
    switch (await compute(_sourceAlpha, mask)) {
      case _SourceAlpha.invisible:
        return null;
      case _SourceAlpha.cutout:
        return _keepAlpha(mask);
      case _SourceAlpha.opaque:
        break;
    }
  }
  if (native) {
    final subject = await _nativeSubject(mask, x: x, y: y);
    if (subject != null) return subject;
  }
  final desktop =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux);
  return compute(_offlineSubject, (mask, x, y, desktop));
}

Uint8List? _offlineSubject((StickerMask, int?, int?, bool) input) {
  final (mask, x, y, desktop) = input;
  if (x == null && y == null) {
    final simple = _simpleBackdrop(mask);
    if (simple != null) return simple;
  }
  if (desktop) {
    final found = desktopStickerSubject(mask, x: x, y: y);
    if (found != null) return found;
  }
  return estimateStickerSubject(mask, x: x, y: y);
}

Future<Uint8List?> _nativeSubject(StickerMask mask, {int? x, int? y}) async {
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
Uint8List? simpleStickerSubject(StickerMask mask) =>
    switch (_sourceAlpha(mask)) {
      _SourceAlpha.invisible => null,
      _SourceAlpha.cutout => _keepAlpha(mask),
      _SourceAlpha.opaque => _simpleBackdrop(mask),
    };

Uint8List? _simpleBackdrop(StickerMask mask) {
  final w = mask.width, h = mask.height;
  final count = w * h;
  final pixels = mask.pixels;
  if (w < 3 || h < 3) return null;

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

Uint8List _keepAlpha(StickerMask mask) =>
    Uint8List(mask.width * mask.height)
      ..fillRange(0, mask.width * mask.height, 255);

enum _SourceAlpha { invisible, cutout, opaque }

_SourceAlpha _sourceAlpha(StickerMask mask) {
  var clear = 0, opaque = 0;
  final pixels = mask.pixels;
  final count = mask.width * mask.height;
  for (var i = 3; i < pixels.length; i += 4) {
    if (pixels[i] < 16) clear++;
    if (pixels[i] >= 128) opaque++;
  }
  if (opaque == 0) return _SourceAlpha.invisible;
  return clear > count * .08 ? _SourceAlpha.cutout : _SourceAlpha.opaque;
}
