import 'dart:math' as math;
import 'dart:typed_data';

/// The drag gives foreground samples in the middle and background samples
/// just outside the box. Crossing a strong color edge costs more than
/// walking the same distance across a smooth surface.
Uint8List boxedStickerRegion(
  Uint8List rgba,
  int width,
  int height,
  int x0,
  int y0,
  int x1,
  int y1,
) {
  final left = math.min(x0, x1).clamp(0, width - 1);
  final top = math.min(y0, y1).clamp(0, height - 1);
  final right = math.max(x0, x1).clamp(0, width - 1);
  final bottom = math.max(y0, y1).clamp(0, height - 1);
  final cols = right - left + 3, rows = bottom - top + 3;
  final area = cols * rows;
  const far = 1 << 28;
  final inside = Int32List(area)..fillRange(0, area, far);
  final outside = Int32List(area)..fillRange(0, area, far);
  final horizontal = Uint16List(area), vertical = Uint16List(area);

  int stepCost(int a, int b) {
    var delta = 0;
    for (var c = 0; c < 4; c++) {
      delta = math.max(delta, (rgba[a + c] - rgba[b + c]).abs());
    }
    return 5 + (delta * delta ~/ 10);
  }

  for (var y = 0; y < rows; y++) {
    final py = (top - 1 + y).clamp(0, height - 1);
    final previousY = (top - 2 + y).clamp(0, height - 1);
    final dy = (2 * y - rows + 1) / (rows - 2);
    for (var x = 0; x < cols; x++) {
      final px = (left - 1 + x).clamp(0, width - 1);
      final p = y * cols + x, pixel = (py * width + px) * 4;
      if (x > 0) {
        final previousX = (left - 2 + x).clamp(0, width - 1);
        horizontal[p] = stepCost(pixel, (py * width + previousX) * 4);
      }
      if (y > 0) vertical[p] = stepCost(pixel, (previousY * width + px) * 4);
      final dx = (2 * x - cols + 1) / (cols - 2);
      if (x == 0 ||
          x == cols - 1 ||
          y == 0 ||
          y == rows - 1 ||
          rgba[pixel + 3] == 0) {
        outside[p] = 0;
      } else if (dx * dx + dy * dy <= .25) {
        inside[p] = 0;
      }
    }
  }

  // Forward/backward sweeps approximate the shortest paths in both maps.
  // Limit passes even on large, noisy photos.
  for (var pass = 0; pass < 6; pass++) {
    var changed = false;
    void relax(int p, int q, int cost) {
      final fg = inside[q] + cost, bg = outside[q] + cost;
      if (fg < inside[p]) {
        inside[p] = fg;
        changed = true;
      }
      if (bg < outside[p]) {
        outside[p] = bg;
        changed = true;
      }
    }

    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < cols; x++) {
        final p = y * cols + x;
        if (x > 0) relax(p, p - 1, horizontal[p]);
        if (y > 0) relax(p, p - cols, vertical[p]);
      }
    }
    for (var y = rows - 1; y >= 0; y--) {
      for (var x = cols - 1; x >= 0; x--) {
        final p = y * cols + x;
        if (x + 1 < cols) relax(p, p + 1, horizontal[p + 1]);
        if (y + 1 < rows) relax(p, p + cols, vertical[p + cols]);
      }
    }
    if (!changed) break;
  }
  final coverage = Uint8List(width * height);
  for (var y = 1; y < rows - 1; y++) {
    for (var x = 1; x < cols - 1; x++) {
      final p = y * cols + x, target = (top + y - 1) * width + left + x - 1;
      if (inside[p] < outside[p] * 2 && rgba[target * 4 + 3] > 0) {
        coverage[target] = 255;
      }
    }
  }
  return coverage;
}
