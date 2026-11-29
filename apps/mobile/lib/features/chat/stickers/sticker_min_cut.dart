part of 'sticker_subject_estimate.dart';

/// Residual graph for a four-connected image grid. Each undirected neighbour
/// pair shares one pair of residual arcs. Storage is bounded by the grid size.
final class _GridCut {
  _GridCut(int count)
    : source = count,
      sink = count + 1,
      head = Int32List(count + 2)..fillRange(0, count + 2, -1),
      to = Int32List(6 * count),
      next = Int32List(6 * count),
      capacity = Int32List(6 * count),
      level = Int32List(count + 2),
      current = Int32List(count + 2),
      queue = Int32List(count + 2),
      path = Int32List(count + 2);

  final int source, sink;
  final Int32List head, to, next, capacity, level, current, queue, path;
  int _edges = 0;

  void reset() {
    _edges = 0;
    head.fillRange(0, head.length, -1);
  }

  void _pair(int a, int b, int forward, int back) {
    to[_edges] = b;
    next[_edges] = head[a];
    capacity[_edges] = forward;
    head[a] = _edges++;
    to[_edges] = a;
    next[_edges] = head[b];
    capacity[_edges] = back;
    head[b] = _edges++;
  }

  void join(int a, int b, int weight) => _pair(a, b, weight, weight);

  void prefer(int node, int foreground) {
    if (foreground > 0) _pair(source, node, foreground, 0);
    if (foreground < 0) _pair(node, sink, -foreground, 0);
  }

  bool _levels() {
    level.fillRange(0, level.length, -1);
    queue[0] = source;
    level[source] = 0;
    var read = 0, write = 1;
    while (read < write) {
      final node = queue[read++];
      for (var edge = head[node]; edge != -1; edge = next[edge]) {
        final target = to[edge];
        if (capacity[edge] == 0 || level[target] >= 0) continue;
        level[target] = level[node] + 1;
        queue[write++] = target;
      }
    }
    return level[sink] >= 0;
  }

  /// Dinic blocking flow, with an explicit path to avoid recursion on a narrow
  /// object. After the last breadth-first search the source side is foreground.
  Uint8List solve() {
    while (_levels()) {
      current.setAll(0, head);
      var node = source, depth = 0;
      while (true) {
        if (node == sink) {
          var flow = 0x7fffffff, firstFull = 0;
          for (var i = 0; i < depth; i++) {
            final available = capacity[path[i]];
            if (available < flow) {
              flow = available;
              firstFull = i;
            }
          }
          for (var i = 0; i < depth; i++) {
            final edge = path[i];
            capacity[edge] -= flow;
            capacity[edge ^ 1] += flow;
          }
          depth = firstFull;
          node = to[path[depth] ^ 1];
          current[node] = next[path[depth]];
          continue;
        }
        var edge = current[node];
        while (edge != -1 &&
            (capacity[edge] == 0 || level[to[edge]] != level[node] + 1)) {
          edge = next[edge];
        }
        current[node] = edge;
        if (edge == -1) {
          if (depth == 0) break;
          level[node] = -1;
          final previous = path[--depth];
          node = to[previous ^ 1];
          current[node] = next[previous];
        } else {
          path[depth++] = edge;
          node = to[edge];
        }
      }
    }
    final foreground = Uint8List(source);
    for (var i = 0; i < source; i++) {
      if (level[i] >= 0) foreground[i] = 1;
    }
    return foreground;
  }
}
