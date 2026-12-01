part of 'sticker_surface.dart';

class _PlacedStickerHandle extends StatefulWidget {
  const _PlacedStickerHandle({
    super.key,
    required this.item,
    required this.size,
    required this.surface,
    required this.child,
    required this.overhang,
    required this.onReveal,
    required this.onDetails,
    required this.onMove,
  });
  final PlacedSticker item;
  final Size size;
  final LayerLink surface;
  final Widget child, overhang;
  final VoidCallback onReveal, onDetails;
  final Future<void> Function(StickerPosition) onMove;
  @override
  State<_PlacedStickerHandle> createState() => _PlacedStickerHandleState();
}

class _PlacedStickerHandleState extends State<_PlacedStickerHandle> {
  int? primary, second;
  Offset? first, other;
  Offset startPoint = Offset.zero, startVector = Offset.zero;
  StickerPosition? start, preview;
  bool held = false, changed = false, writing = false;
  final _overhang = OverlayPortalController();

  void _start(LongPressStartDetails d) {
    if (writing) return;
    held = true;
    changed = false;
    if (!widget.item.canEdit) return;
    start = widget.item.position;
    first = startPoint = d.globalPosition;
    GestureBinding.instance.pointerRouter.addGlobalRoute(_pointer);
    setState(() => preview = start);
  }

  void _pointer(PointerEvent event) {
    if (!held || !mounted || start == null) return;
    if (event is PointerCancelEvent && event.pointer == primary) {
      _reset();
      setState(() => preview = null);
      return;
    }
    if (event.pointer != primary) {
      if (event is PointerDownEvent &&
          second == null &&
          event.kind == ui.PointerDeviceKind.touch) {
        second = event.pointer;
        other = event.position;
        startPoint = first!;
        start = preview;
        startVector = other! - first!;
        return;
      }
      if (event.pointer != second) return;
      if (event is PointerUpEvent || event is PointerCancelEvent) {
        second = null;
        other = null;
        start = preview;
        startPoint = first!;
        return;
      }
      if (event is! PointerMoveEvent) return;
      other = event.position;
    } else {
      if (event is! PointerMoveEvent) return;
      first = event.position;
    }
    final delta = first! - startPoint;
    final vector = other == null ? null : other! - first!;
    final pinch = vector != null && startVector.distance > 1;
    if (!changed &&
        delta.distance < kTouchSlop &&
        (!pinch || (vector - startVector).distance < kTouchSlop)) {
      return;
    }
    final base = start!;
    final turn = pinch
        ? (vector.direction - startVector.direction) * 180 / math.pi
        : 0.0;
    final angle = pinch
        ? (base.rotation + turn + 540) % 360 - 180
        : base.rotation;
    setState(() {
      changed = true;
      preview = base.change(
        x: base.x + delta.dx / widget.size.width,
        y: base.y + delta.dy / widget.size.height,
        scale: pinch
            ? base.scale * vector.distance / startVector.distance
            : base.scale,
        rotation: angle,
      );
    });
  }

  void _reset() {
    if (held && start != null) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_pointer);
    }
    held = false;
    primary = null;
    second = null;
    start = null;
    first = null;
    other = null;
  }

  Future<void> _end() async {
    if (!held) return;
    final result = preview;
    final move =
        changed &&
        result != null &&
        result != widget.item.position &&
        widget.item.canEdit;
    _reset();
    if (!move) {
      setState(() => preview = null);
      widget.onDetails();
      return;
    }
    writing = true;
    try {
      await widget.onMove(result);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).stickerPlacementFailed),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          writing = false;
          preview = null;
        });
      }
    }
  }

  @override
  void dispose() {
    _reset();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final position = preview ?? widget.item.position;
    final over = position.overhangs(widget.size);
    if (over != _overhang.isShowing) over ? _overhang.show() : _overhang.hide();
    return StickerOnSurface(
      position: position,
      size: widget.size,
      // The message clips its own layer and later rows paint over it. The
      // part past the edge is repeated above the whole timeline.
      // shortcut: that part does not take touches, upgrade when a sticker
      // needs to be grabbed outside its message.
      child: OverlayPortal(
        controller: _overhang,
        overlayChildBuilder: (_) => Align(
          alignment: Alignment.topLeft,
          child: CompositedTransformFollower(
            link: widget.surface,
            showWhenUnlinked: false,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: SizedBox.fromSize(
                  size: widget.size,
                  child: ClipPath(
                    clipper: const StickerOverhangClip(),
                    clipBehavior: Clip.hardEdge,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        StickerOnSurface(
                          position: position,
                          size: widget.size,
                          child: widget.overhang,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        child: Semantics(
          button: true,
          label: strings.stickerDetails,
          onLongPress: widget.onDetails,
          child: Listener(
            onPointerDown: (event) {
              if (!held && primary == null && event.buttons == kPrimaryButton) {
                primary = event.pointer;
              }
            },
            onPointerUp: (event) {
              if (!held && event.pointer == primary) primary = null;
            },
            onPointerCancel: (event) {
              if (!held && event.pointer == primary) primary = null;
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onDetails,
              onDoubleTap: widget.onReveal,
              onLongPressStart: _start,
              onLongPressEnd: (_) => _end(),
              onSecondaryTap: widget.onDetails,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
