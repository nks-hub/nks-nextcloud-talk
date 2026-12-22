part of 'photo_notes.dart';

class _PhotoCanvas extends StatefulWidget {
  const _PhotoCanvas({
    required this.image,
    required this.showZoom,
    required this.pins,
    required this.selected,
    required this.draft,
    required this.placing,
    required this.focusNode,
    required this.transform,
    required this.onPick,
    required this.onSelect,
  });
  final ui.Image image;
  final bool showZoom;
  final List<_Pin> pins;
  final String? selected;
  final Offset? draft;
  final bool placing;
  final FocusNode focusNode;
  final TransformationController transform;
  final ValueChanged<Offset>? onPick;
  final ValueChanged<String>? onSelect;
  @override
  State<_PhotoCanvas> createState() => _PhotoCanvasState();
}

class _PhotoCanvasState extends State<_PhotoCanvas> {
  Offset _cursor = const Offset(.5, .5);
  Size _viewport = Size.zero, _fitted = Size.zero;
  Rect _photo = Rect.zero;
  Offset? _target;

  Offset _relative(Offset local) => Offset(
    (local.dx / _photo.width).clamp(0, 1),
    (local.dy / _photo.height).clamp(0, 1),
  );

  @override
  void didUpdateWidget(_PhotoCanvas old) {
    super.didUpdateWidget(old);
    if (widget.placing && !old.placing && !_photo.isEmpty) {
      final center = widget.transform.toScene(_photo.center);
      _cursor = _relative(center - _photo.topLeft);
    }
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    final pick = widget.onPick;
    if (!widget.placing || pick == null || event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      pick(_cursor);
      return KeyEventResult.handled;
    }
    final delta = {
      LogicalKeyboardKey.arrowLeft: const Offset(-.02, 0),
      LogicalKeyboardKey.arrowRight: const Offset(.02, 0),
      LogicalKeyboardKey.arrowUp: const Offset(0, -.02),
      LogicalKeyboardKey.arrowDown: const Offset(0, .02),
    }[key];
    if (delta == null) return KeyEventResult.ignored;
    setState(() {
      final moved = _cursor + delta;
      _cursor = Offset(moved.dx.clamp(0, 1), moved.dy.clamp(0, 1));
    });
    return KeyEventResult.handled;
  }

  void _centerOn(Offset scene, double scale) {
    final offset = _photo.center - scene * scale;
    widget.transform.value = Matrix4.identity()
      ..translateByDouble(
        offset.dx.clamp(_viewport.width * (1 - scale), 0.0),
        offset.dy.clamp(_viewport.height * (1 - scale), 0.0),
        0,
        1,
      )
      ..scaleByDouble(scale, scale, 1, 1);
  }

  void _zoom(double factor) {
    final current = widget.transform.value.getMaxScaleOnAxis();
    _centerOn(
      widget.transform.toScene(_photo.center),
      (current * factor).clamp(1.0, 6.0),
    );
  }

  void _reveal() {
    final point = _target;
    if (!mounted || point == null || _photo.isEmpty) return;
    final matrix = widget.transform.value;
    final scale = matrix.getMaxScaleOnAxis();
    if (scale <= 1) return;
    final scene =
        _photo.topLeft +
        Offset(_photo.width * point.dx, _photo.height * point.dy);
    final visible = (Offset.zero & _viewport).deflate(
      _PhotoPinMark.diameter / 2,
    );
    if (!visible.contains(MatrixUtils.transformPoint(matrix, scene))) {
      _centerOn(scene, scale);
    }
  }

  Widget _picture(BuildContext context, BoxConstraints box) {
    final size = applyBoxFit(
      BoxFit.contain,
      Size(widget.image.width.toDouble(), widget.image.height.toDouble()),
      box.biggest,
    ).destination;
    if (size.isEmpty) return const SizedBox.shrink();
    final selected = widget.pins
        .where((pin) => pin.entry.id == widget.selected)
        .firstOrNull;
    final marker = widget.draft ?? (widget.placing ? _cursor : null);
    final target = marker ?? selected?.point;
    // Follow a new selection or keyboard resize, never a manual pan.
    // Placing the photo rounds its size, so _photo.size cannot be compared.
    if (target != _target || _viewport != box.biggest || _fitted != size) {
      _target = target;
      _fitted = size;
      _viewport = box.biggest;
      _photo = Alignment.center.inscribe(size, Offset.zero & _viewport);
      if (target != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
      }
    }

    final pick = widget.onPick;
    final select = widget.onSelect;
    return Center(
      child: SizedBox.fromSize(
        size: size,
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                key: const Key('photo-pin-surface'),
                behavior: HitTestBehavior.opaque,
                onTapUp: pick == null
                    ? null
                    : (tap) => pick(_relative(tap.localPosition)),
                child: RawImage(image: widget.image, fit: BoxFit.fill),
              ),
            ),
            for (final (i, item) in widget.pins.indexed)
              _PhotoPinMark(
                point: item.point,
                size: size,
                label: '${i + 1}',
                onTap: select == null ? null : () => select(item.entry.id),
                selected: item == selected,
              ),
            if (marker != null)
              _PhotoPinMark(
                point: marker,
                size: size,
                label: '+',
                onTap: null,
                selected: true,
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    return ColoredBox(
      color: Colors.black,
      child: LayoutBuilder(
        builder: (context, box) => Column(
          children: [
            if (widget.showZoom && box.maxHeight >= 180)
              Material(
                color: Colors.transparent,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      color: Colors.white,
                      tooltip: s.zoomOut,
                      icon: const Icon(Icons.remove),
                      onPressed: () => _zoom(.8),
                    ),
                    IconButton(
                      color: Colors.white,
                      tooltip: s.resetZoom,
                      icon: const Icon(Icons.center_focus_strong),
                      onPressed: () =>
                          widget.transform.value = Matrix4.identity(),
                    ),
                    IconButton(
                      color: Colors.white,
                      tooltip: s.zoomIn,
                      icon: const Icon(Icons.add),
                      onPressed: () => _zoom(1.25),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: Focus(
                focusNode: widget.focusNode,
                onKeyEvent: _key,
                child: InteractiveViewer(
                  transformationController: widget.transform,
                  maxScale: 6,
                  child: LayoutBuilder(builder: _picture),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
