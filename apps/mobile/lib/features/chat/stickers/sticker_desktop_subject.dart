import 'dart:ffi';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:path/path.dart' as p;

import 'sticker_editor_mask.dart';

typedef _NativeLift =
    Int32 Function(
      Pointer<Void>,
      Pointer<Utf8>,
      Pointer<Uint8>,
      Int32,
      Int32,
      Pointer<Uint8>,
    );
typedef _Lift =
    int Function(
      Pointer<Void>,
      Pointer<Utf8>,
      Pointer<Uint8>,
      int,
      int,
      Pointer<Uint8>,
    );
const _edge = 320;

/// Runs on the editor's worker isolate. The model and library ship together.
Uint8List? desktopStickerSubject(
  StickerMask mask, {
  int? x,
  int? y,
  String? bundle,
}) {
  if (!Platform.isWindows && !Platform.isLinux) return null;
  if (mask.width < 1 ||
      mask.height < 1 ||
      mask.width > 512 ||
      mask.height > 512 ||
      mask.pixels.length != mask.width * mask.height * 4) {
    return null;
  }
  final root = bundle ?? p.dirname(Platform.resolvedExecutable);
  final model = p.join(root, 'data', 'stickers', 'u2netp.onnx');
  final native = Platform.isWindows
      ? p.join(root, 'owntalk_sticker_subject.dll')
      : p.join(root, 'lib', 'libowntalk_sticker_subject.so');
  if (!File(model).existsSync() || !File(native).existsSync()) return null;
  final runtime = Platform.isWindows
      ? p.join(root, 'owntalk_sticker_ort.dll')
      : p.join(root, 'lib', 'libowntalk_sticker_ort.so');
  final Pointer<Void> api;
  final _Lift lift;
  try {
    api = DynamicLibrary.open(runtime).lookup<Void>('OrtGetApiBase');
    lift = DynamicLibrary.open(
      native,
    ).lookupFunction<_NativeLift, _Lift>('sticker_foreground');
  } on ArgumentError {
    return null;
  }
  return using((arena) {
    final input = arena<Uint8>(mask.pixels.length);
    input.asTypedList(mask.pixels.length).setAll(0, mask.pixels);
    final output = arena<Uint8>(_edge * _edge);
    final ok = lift(
      api,
      model.toNativeUtf8(allocator: arena),
      input,
      mask.width,
      mask.height,
      output,
    );
    if (ok == 0) return null;
    final matte = output.asTypedList(_edge * _edge);
    if (x != null &&
        y != null &&
        !_isolateAt(matte, x * _edge ~/ mask.width, y * _edge ~/ mask.height)) {
      return null;
    }
    return _resize(matte, mask.width, mask.height);
  });
}

// A tap selects only its connected object. Retain the soft border around it.
bool _isolateAt(Uint8List matte, int x, int y) {
  if (x < 0 || y < 0 || x >= _edge || y >= _edge) return false;
  final seed = y * _edge + x;
  if (matte[seed] < 112) return false;
  final seen = Uint8List(matte.length);
  final queue = Int32List(matte.length);
  var head = 0, tail = 1;
  queue[0] = seed;
  seen[seed] = 1;
  void visit(int index) {
    if (seen[index] == 0 && matte[index] >= 12) {
      seen[index] = 1;
      queue[tail++] = index;
    }
  }

  while (head < tail) {
    final i = queue[head++];
    if (i % _edge > 0) visit(i - 1);
    if (i % _edge < _edge - 1) visit(i + 1);
    if (i >= _edge) visit(i - _edge);
    if (i < matte.length - _edge) visit(i + _edge);
  }
  if (tail < 12) return false;
  for (var i = 0; i < matte.length; i++) {
    if (seen[i] == 0) matte[i] = 0;
  }
  return true;
}

Uint8List? _resize(Uint8List matte, int width, int height) {
  final result = Uint8List(width * height);
  var solid = 0;
  for (var y = 0; y < height; y++) {
    final sy = ((y + .5) * _edge / height - .5).clamp(0.0, _edge - 1.0);
    final top = sy.floor() * _edge,
        bottom = math.min(top + _edge, matte.length - _edge);
    final dy = sy - sy.floor();
    for (var x = 0; x < width; x++) {
      final sx = ((x + .5) * _edge / width - .5).clamp(0.0, _edge - 1.0);
      final l = sx.floor(), r = math.min(l + 1, _edge - 1), dx = sx - l;
      final a = (1 - dx) * matte[top + l] + dx * matte[top + r];
      final b = (1 - dx) * matte[bottom + l] + dx * matte[bottom + r];
      final opacity = ((1 - dy) * a + dy * b).round();
      result[y * width + x] = opacity < 4 ? 0 : opacity;
      if (opacity >= 128) solid++;
    }
  }
  return solid > 0 && solid < result.length ? result : null;
}
