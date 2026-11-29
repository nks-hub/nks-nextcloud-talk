import 'dart:math' as math;
import 'dart:typed_data';

import 'sticker_editor_mask.dart';
part 'sticker_min_cut.dart';

/// Estimate an object from its appearance and the colours reachable from the
/// image border. A tap supplies a foreground seed and selects the component.
Uint8List? estimateStickerSubject(StickerMask mask, {int? x, int? y}) {
  if (mask.width < 12 || mask.height < 12 || (x == null) != (y == null)) {
    return null;
  }
  if (x != null && (x < 0 || x >= mask.width || y! < 0 || y >= mask.height)) {
    return null;
  }
  if (x != null && mask.pixels[(y! * mask.width + x) * 4 + 3] == 0) return null;
  final grid = _Grid(mask);
  if (grid.width < 5 || grid.height < 5) return null;
  final tap = x == null
      ? null
      : (y! ~/ grid.step) * grid.width + x ~/ grid.step;
  final prior = grid.foregroundPrior(tap);
  if (prior == null) return null;
  final labels = grid.cut(prior, tap);
  if (!grid.keepSubject(labels, tap)) return null;
  return grid.expand(labels);
}

final class _Grid {
  _Grid(this.input)
    : step = (math.max(input.width, input.height) / 128).ceil() {
    width = (input.width + step - 1) ~/ step;
    height = (input.height + step - 1) ~/ step;
    count = width * height;
    rgb = Uint8List(count * 3);
    bins = Uint16List(count);
    rim = Uint8List(count);
    final pixels = input.pixels;
    for (var row = 0; row < height; row++) {
      for (var col = 0; col < width; col++) {
        final cell = row * width + col,
            startX = col * step,
            startY = row * step;
        final endX = math.min(startX + step, input.width),
            endY = math.min(startY + step, input.height);
        var red = 0, green = 0, blue = 0;
        for (var y = startY; y < endY; y++) {
          var src = (y * input.width + startX) * 4;
          for (var x = startX; x < endX; x++, src += 4) {
            red += pixels[src];
            green += pixels[src + 1];
            blue += pixels[src + 2];
          }
        }
        final samples = (endX - startX) * (endY - startY), i = cell * 3;
        rgb[i] = red ~/ samples;
        rgb[i + 1] = green ~/ samples;
        rgb[i + 2] = blue ~/ samples;
        bins[cell] =
            (rgb[i] >> 4) << 8 | (rgb[i + 1] >> 4) << 4 | rgb[i + 2] >> 4;
        rim[cell] = math.min(
          math.min(col, width - 1 - col),
          math.min(row, height - 1 - row),
        );
      }
    }
  }

  final StickerMask input;
  final int step;
  late final int width, height, count;
  late final Uint8List rgb, rim;
  late final Uint16List bins;

  /// Minimum-barrier distance: keep the lowest colour range seen along a
  /// path from any border pixel. A smooth ramp can still lead to a distinct
  /// foreground colour, even when no single neighbouring edge is very large.
  Uint16List _borderBarriers() {
    final barrier = Uint16List(count);
    for (var channel = 0; channel < 3; channel++) {
      final low = Uint8List(count), high = Uint8List(count);
      for (var p = 0; p < count; p++) {
        low[p] = rim[p] == 0 ? rgb[3 * p + channel] : 0;
        high[p] = rim[p] == 0 ? low[p] : 255;
      }
      void visit(int p, int q) {
        final value = rgb[3 * p + channel];
        final lo = math.min(value, low[q]), hi = math.max(value, high[q]);
        if (hi - lo < high[p] - low[p]) {
          low[p] = lo;
          high[p] = hi;
        }
      }

      for (var pass = 0; pass < 3; pass++) {
        for (var p = width + 1; p < count - width - 1; p++) {
          if (rim[p] == 0) continue;
          visit(p, p - 1);
          visit(p, p - width);
        }
        for (var p = count - width - 2; p >= width + 1; p--) {
          if (rim[p] == 0) continue;
          visit(p, p + 1);
          visit(p, p + width);
        }
      }
      for (var p = 0; p < count; p++) {
        barrier[p] += high[p] - low[p];
      }
    }
    return barrier;
  }

  Float32List? foregroundPrior(int? tap) {
    final barrier = _borderBarriers();
    final hist = Uint32List(766),
        whole = Uint32List(4096),
        outside = Uint32List(4096);
    for (var p = 0; p < count; p++) {
      hist[barrier[p]]++;
      whole[bins[p]]++;
      if (rim[p] < 2) outside[bins[p]]++;
    }
    var distinct = 0, interiorOnly = 0;
    for (var k = 0; k < 4096; k++) {
      if (whole[k] < math.max(2, count * .002)) continue;
      distinct++;
      if (outside[k] == 0) interiorOnly += whole[k];
    }
    // A repeated background pattern can have strong edges everywhere.
    if (distinct <= 8 && interiorOnly < count * .01) return null;
    var q = 0, seen = 0;
    while (q < 765 && seen + hist[q] < count * .93) {
      seen += hist[q];
      q++;
    }
    final peak = hist.lastIndexWhere((n) => n > math.max(1, count * .001));
    if (peak < 12) return null;
    final scale = math.max(24, q);
    final prior = Float32List(count);
    final cx = tap == null ? .5 : ((tap % width) + .5) / width;
    final cy = tap == null ? .5 : ((tap ~/ width) + .5) / height;
    final rarity = _borderColourDistance(whole, outside);
    // Estimate the centre and spread of colours uncommon on the border.
    // An elongated cluster favours the object's axis over nearby clutter.
    var weight = 0.0,
        sumX = 0.0,
        sumY = 0.0,
        sumXX = 0.0,
        sumYY = 0.0,
        sumXY = 0.0;
    for (var p = 0; p < count; p++) {
      final x = (p % width + .5) / width, y = (p ~/ width + .5) / height;
      final dx = x - cx, dy = y - cy;
      final rare = rarity[bins[p]], rareSquared = rare * rare;
      final proximity = math.exp(-(dx * dx + dy * dy) * (tap == null ? 2 : 10));
      final w = rareSquared * rareSquared * proximity;
      weight += w;
      sumX += w * x;
      sumY += w * y;
      sumXX += w * x * x;
      sumYY += w * y * y;
      sumXY += w * x * y;
    }
    final hasFocus = weight > count * .0015;
    final mx = hasFocus ? sumX / weight : cx,
        my = hasFocus ? sumY / weight : cy;
    final vx = hasFocus ? math.max(.002, sumXX / weight - mx * mx) + .001 : .12;
    final vy = hasFocus ? math.max(.002, sumYY / weight - my * my) + .001 : .12;
    final xy = hasFocus
        ? (sumXY / weight - mx * my).clamp(
            -.85 * math.sqrt(vx * vy),
            .85 * math.sqrt(vx * vy),
          )
        : 0.0;
    final det = vx * vy - xy * xy;
    final small = (1 - math.sqrt(det) / .05).clamp(0.0, 1.0);
    final elongated = ((vx + vy) / math.sqrt(det) - 2).clamp(0.0, 1.0);
    final shapeWeight = .26 + .65 * small * elongated;
    for (var p = 0; p < count; p++) {
      final x = (p % width + .5) / width, y = (p ~/ width + .5) / height;
      final dx = x - cx, dy = y - cy, ax = x - mx, ay = y - my;
      final proximity = math.exp(-(dx * dx + dy * dy) * (tap == null ? 3 : 10));
      final focused = (vy * ax * ax + vx * ay * ay - 2 * xy * ax * ay) / det;
      final salience = math.min(1.5, barrier[p] / scale),
          rare = rarity[bins[p]];
      final base =
          (salience * .78 + proximity * (tap == null ? .28 : .52)) *
          (tap == null ? 1 : .8);
      prior[p] = hasFocus
          ? base * .76 +
                .33 * rare +
                shapeWeight * (1 - focused / 2.7).clamp(-3.5, 1.0)
          : base;
    }
    return _geodesicPrior(prior, tap);
  }

  Float32List _borderColourDistance(Uint32List whole, Uint32List outside) {
    final palette = [
      for (var i = 0; i < 4096; i++)
        if (outside[i] >= 2) i,
    ];
    final rarity = Float32List(4096);
    for (var i = 0; i < 4096; i++) {
      if (whole[i] == 0) continue;
      var nearest = 256;
      for (final b in palette) {
        final dr = (i >> 8) - (b >> 8),
            dg = ((i >> 4) & 15) - ((b >> 4) & 15),
            db = (i & 15) - (b & 15);
        nearest = math.min(nearest, dr * dr + 2 * dg * dg + db * db);
      }
      rarity[i] = math.min(1.0, math.sqrt(nearest) / 7);
    }
    return rarity;
  }

  /// Blend the appearance estimate with edge-weighted distances to the
  /// foreground seeds and the background. A tap supplies a local seed area.
  Float32List _geodesicPrior(Float32List prior, int? tap) {
    const far = 1 << 27;
    final fg = Int32List(count)..fillRange(0, count, far),
        bg = Int32List(count)..fillRange(0, count, far);
    final hor = Uint16List(count), vert = Uint16List(count);
    int cost(int p, int q) => 6 + math.min(500, _colourGap(p, q) ~/ 30);
    final tx = tap == null ? 0 : tap % width,
        ty = tap == null ? 0 : tap ~/ width;

    for (var p = 0; p < count; p++) {
      if (p % width > 0) hor[p] = cost(p, p - 1);
      if (p >= width) vert[p] = cost(p, p - width);
      final dx = p % width - tx, dy = p ~/ width - ty;
      final seed = tap == null
          ? prior[p] > .84
          : dx * dx + dy * dy < count * .004;
      if (seed) fg[p] = 0;
      if (rim[p] == 0 || prior[p] < .17) bg[p] = 0;
    }
    for (var pass = 0; pass < 5; pass++) {
      void relax(int p, int q, int w) {
        fg[p] = math.min(fg[p], fg[q] + w);
        bg[p] = math.min(bg[p], bg[q] + w);
      }

      for (var p = 0; p < count; p++) {
        if (p % width > 0) relax(p, p - 1, hor[p]);
        if (p >= width) relax(p, p - width, vert[p]);
      }
      for (var p = count - 1; p >= 0; p--) {
        if (p % width + 1 < width) relax(p, p + 1, hor[p + 1]);
        if (p + width < count) relax(p, p + width, vert[p + width]);
      }
    }
    if (fg[0] >= far) return prior;
    for (var p = 0; p < count; p++) {
      final probability = bg[p] / (bg[p] + fg[p] + 1);
      prior[p] =
          (tap == null ? .65 : .5) * prior[p] +
          (tap == null ? .42 : .85) * probability;
    }
    return prior;
  }

  int _colourGap(int a, int b) {
    final dr = rgb[3 * a] - rgb[3 * b],
        dg = rgb[3 * a + 1] - rgb[3 * b + 1],
        db = rgb[3 * a + 2] - rgb[3 * b + 2];
    return dr * dr + dg * dg + db * db;
  }

  /// Alternate between foreground/background colour models and a minimum cut.
  /// The terminal edges encode appearance and location, and neighbour edges
  /// favour keeping similar adjacent colours on the same side.
  Uint8List cut(Float32List prior, int? tap) {
    final horizontal = Uint16List(count), vertical = Uint16List(count);
    var total = 0.0, edges = 0;
    for (var p = 0; p < count; p++) {
      if (p % width > 0) {
        total += _colourGap(p, p - 1);
        edges++;
      }
      if (p >= width) {
        total += _colourGap(p, p - width);
        edges++;
      }
    }
    final beta = 1 / (2 * total / edges + 1);
    int smooth(int a, int b) =>
        (12 + 135 * math.exp(-beta * _colourGap(a, b))).round();
    for (var p = 0; p < count; p++) {
      if (p % width > 0) horizontal[p] = smooth(p, p - 1);
      if (p >= width) vertical[p] = smooth(p, p - width);
    }
    Uint8List? labels;
    final tx = tap == null ? 0 : tap % width,
        ty = tap == null ? 0 : tap ~/ width;
    final tapRadius = math.max(1, math.min(width, height) * .027);
    final graph = _GridCut(count);
    for (var round = 0; round < 3; round++) {
      final fg = Float64List(4096), bg = Float64List(4096);
      for (var p = 0; p < count; p++) {
        final dx = p % width - tx, dy = p ~/ width - ty;
        if (tap != null && dx * dx + dy * dy < tapRadius * tapRadius * 3) {
          fg[bins[p]] += 3;
        } else if (labels != null) {
          if (labels[p] != 0) {
            fg[bins[p]]++;
          } else {
            bg[bins[p]]++;
          }
        } else if (prior[p] > .61 && rim[p] > 1) {
          fg[bins[p]]++;
        } else if (prior[p] < .30 || rim[p] < 2) {
          bg[bins[p]]++;
        }
      }
      final odds = _colourOdds(fg, bg);
      if (round != 0) graph.reset();
      for (var p = 0; p < count; p++) {
        if (p % width > 0) graph.join(p, p - 1, horizontal[p]);
        if (p >= width) graph.join(p, p - width, vertical[p]);
        final dx = p % width - tx, dy = p ~/ width - ty;
        final clicked =
            tap != null && dx * dx + dy * dy <= tapRadius * tapRadius;
        final score = clicked
            ? 5000
            : rim[p] == 0
            ? -1000
            : ((prior[p] - .53) * (round == 0 ? 8 : 5) +
                      odds[bins[p]] * (round == 0 ? .75 : 1.15)) *
                  32;
        graph.prefer(p, score.round());
      }
      final previous = labels;
      labels = graph.solve();
      if (previous != null) {
        var changed = 0;
        for (var p = 0; p < count; p++) {
          if (previous[p] != labels[p]) changed++;
        }
        if (changed < count * .002) break;
      }
    }
    return labels!;
  }

  /// Determine colour likelihoods with a separable triangular kernel, so two
  /// shades on opposite sides of a histogram bin get similar evidence.
  Float64List _colourOdds(Float64List fg, Float64List bg) {
    Float64List smooth(Float64List src) {
      var next = Float64List(4096);
      for (final stride in [1, 16, 256]) {
        for (var i = 0; i < 4096; i++) {
          final digit = i ~/ stride % 16;
          next[i] =
              src[i] * 2 +
              src[digit == 0 ? i : i - stride] +
              src[digit == 15 ? i : i + stride];
        }
        final previous = src;
        src = next;
        next = previous;
      }
      return src;
    }

    final a = smooth(fg), b = smooth(bg);
    final f = a.fold(0.0, (x, y) => x + y), g = b.fold(0.0, (x, y) => x + y);
    final odds = Float64List(4096);
    if (f > 0 && g > 0) {
      for (var i = 0; i < 4096; i++) {
        odds[i] = math
            .log((a[i] / f + .00008) / (b[i] / g + .00008))
            .clamp(-5.0, 5.0);
      }
    }
    return odds;
  }

  bool keepSubject(Uint8List labels, int? tap) {
    final queue = Int32List(count), component = Int32List(count);
    var id = 0, best = 0, second = 0, choice = 0;
    for (var p = 0; p < count; p++) {
      if (labels[p] == 0 || component[p] != 0) continue;
      id++;
      var read = 0, write = 1;
      queue[0] = p;
      component[p] = id;
      void add(int n) {
        if (labels[n] != 0 && component[n] == 0) {
          component[n] = id;
          queue[write++] = n;
        }
      }

      while (read < write) {
        final i = queue[read++], x = i % width;
        if (x > 0) add(i - 1);
        if (x + 1 < width) add(i + 1);
        if (i >= width) add(i - width);
        if (i + width < count) add(i + width);
      }
      if (tap != null) {
        if (component[tap] == id) {
          best = write;
          choice = id;
          break;
        }
      } else if (write > best) {
        second = best;
        best = write;
        choice = id;
      } else {
        second = math.max(second, write);
      }
    }
    if (best < count * .006 ||
        best > count * .92 ||
        (tap == null && second > best * .76)) {
      return false;
    }
    for (var p = 0; p < count; p++) {
      labels[p] = component[p] == choice ? 1 : 0;
    }
    return true;
  }

  /// Joint bilateral upsampling only evaluates colour weights where the four
  /// grid samples disagree. Uniform foreground/background needs no weighting.
  Uint8List? expand(Uint8List labels) {
    final w = input.width, h = input.height, out = Uint8List(w * h);
    final pixels = input.pixels;
    final left = Int32List(w), right = Int32List(w), wx = Float32List(w);
    for (var x = 0; x < w; x++) {
      final gx = ((x + .5) / step - .5).clamp(0.0, width - 1.0);
      left[x] = gx.floor();
      right[x] = math.min(left[x] + 1, width - 1);
      wx[x] = gx - left[x];
    }
    for (var y = 0; y < h; y++) {
      final gy = ((y + .5) / step - .5).clamp(0.0, height - 1.0);
      final top = gy.floor(),
          bottom = math.min(top + 1, height - 1),
          fy = gy - top;
      for (var x = 0; x < w; x++) {
        final p = y * w + x, i = p * 4;
        if (pixels[i + 3] == 0) continue;
        final a = top * width + left[x],
            b = top * width + right[x],
            c = bottom * width + left[x],
            d = bottom * width + right[x];
        final sum = labels[a] + labels[b] + labels[c] + labels[d];
        if (sum == 0) continue;
        if (sum == 4) {
          out[p] = 255;
          continue;
        }
        double weight(int grid, double spatial) {
          final src = grid * 3,
              dr = rgb[src] - pixels[i],
              dg = rgb[src + 1] - pixels[i + 1],
              db = rgb[src + 2] - pixels[i + 2];
          return spatial / (64 + dr * dr + dg * dg + db * db);
        }

        final fx = wx[x],
            wa = weight(a, (1 - fx) * (1 - fy)),
            wb = weight(b, fx * (1 - fy)),
            wc = weight(c, (1 - fx) * fy),
            wd = weight(d, fx * fy);
        final fg =
            (labels[a] * wa +
                labels[b] * wb +
                labels[c] * wc +
                labels[d] * wd) /
            (wa + wb + wc + wd);
        out[p] = ((fg - .12) / .76 * 255).round().clamp(0, 255);
      }
    }
    return out.any((value) => value != 0) ? out : null;
  }
}
