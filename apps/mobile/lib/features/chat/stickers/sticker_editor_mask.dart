import 'dart:math' as math;
import 'dart:typed_data';

import 'sticker_editor_region.dart';

/// An editable coverage mask. The input image's own alpha is always retained.
final class StickerMask {
  StickerMask(this.width, this.height, this.pixels, {required bool selectAll})
    : coverage = Uint8List(width * height) {
    if (selectAll) coverage.fillRange(0, coverage.length, 255);
  }

  final int width;
  final int height;
  final Uint8List pixels;
  Uint8List coverage;

  int _colorDifference(int a, int b) {
    final i = a * 4, j = b * 4;
    var maximum = 0;
    for (var c = 0; c < 4; c++) {
      maximum = math.max(maximum, (pixels[i + c] - pixels[j + c]).abs());
    }
    return maximum;
  }

  /// Compares how strong an edge separates each pixel from the tap and
  /// from the outside. A path through a low-contrast gradient stays connected.
  Uint16List _barriers(List<int> seeds) {
    const unseen = 256;
    final costs = Uint16List(width * height)
      ..fillRange(0, width * height, unseen);
    final buckets = List.generate(256, (_) => <int>[]);
    for (final seed in seeds) {
      if (costs[seed] != 0) {
        costs[seed] = 0;
        buckets[0].add(seed);
      }
    }
    for (var cost = 0; cost < buckets.length; cost++) {
      final queue = buckets[cost];
      while (queue.isNotEmpty) {
        final point = queue.removeLast();
        if (costs[point] != cost) continue;
        void visit(int next) {
          final barrier = math.max(cost, _colorDifference(point, next));
          if (barrier < costs[next]) {
            costs[next] = barrier;
            buckets[barrier].add(next);
          }
        }

        final x = point % width;
        if (x > 0) visit(point - 1);
        if (x + 1 < width) visit(point + 1);
        if (point >= width) visit(point - width);
        if (point + width < costs.length) visit(point + width);
      }
    }
    return costs;
  }

  void selectAt(int x, int y) {
    final seed = y * width + x;
    if (pixels[seed * 4 + 3] == 0) return;
    final border = <int>[];
    void add(int i) {
      // A subject touching the edge can still be separated from the background.
      if (_colorDifference(i, seed) > 18) border.add(i);
    }

    for (var i = 0; i < width; i++) {
      add(i);
      add((height - 1) * width + i);
    }
    for (var j = 1; j < height - 1; j++) {
      add(j * width);
      add(j * width + width - 1);
    }
    coverage = Uint8List(width * height);
    if (border.isNotEmpty) {
      final foreground = _barriers([seed]), background = _barriers(border);
      for (var i = 0; i < coverage.length; i++) {
        if (foreground[i] < background[i] && pixels[i * 4 + 3] != 0) {
          coverage[i] = 255;
        }
      }
    }
    // Ambiguous flat regions still give the user a useful first brush mark.
    if (coverage[seed] == 0) {
      stroke(
        x.toDouble(),
        y.toDouble(),
        x.toDouble(),
        y.toDouble(),
        brushRadius,
        true,
      );
    }
  }

  double get brushRadius => math.max(1.0, math.min(width, height) * .038);

  void selectBox(int x0, int y0, int x1, int y1) {
    coverage = boxedStickerRegion(pixels, width, height, x0, y0, x1, y1);
  }

  void stroke(
    double x0,
    double y0,
    double x1,
    double y1,
    double radius,
    bool add,
  ) {
    final dx = x1 - x0, dy = y1 - y0;
    final length2 = dx * dx + dy * dy;
    final left = math.max(0, (math.min(x0, x1) - radius - 1).floor());
    final right = math.min(width - 1, (math.max(x0, x1) + radius + 1).ceil());
    final top = math.max(0, (math.min(y0, y1) - radius - 1).floor());
    final bottom = math.min(height - 1, (math.max(y0, y1) + radius + 1).ceil());
    for (var y = top; y <= bottom; y++) {
      for (var x = left; x <= right; x++) {
        final t = length2 == 0
            ? 0.0
            : (((x - x0) * dx + (y - y0) * dy) / length2).clamp(0.0, 1.0);
        final ox = x - (x0 + t * dx), oy = y - (y0 + t * dy);
        final alpha =
            ((radius + .5 - math.sqrt(ox * ox + oy * oy)).clamp(0.0, 1.0) * 255)
                .round();
        final index = y * width + x;
        coverage[index] = add
            ? math.max(coverage[index], alpha)
            : math.min(coverage[index], 255 - alpha);
      }
    }
  }
}
