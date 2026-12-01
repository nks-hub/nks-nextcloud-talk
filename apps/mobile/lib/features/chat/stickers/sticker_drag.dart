import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HardwareKeyboard;

import 'sticker_placement.dart';

typedef StickerBytes = Future<Uint8List> Function();
typedef StickerDropHandler = ({
  bool Function(BuildContext target) accepts,
  Future<void> Function(
    StickerBytes bytes,
    int target,
    StickerPosition position,
  )
  place,
});

/// Reveal the messages behind (or above) the drawer without removing the
/// widget that owns the active pointer.
class StickerDragBackdrop extends StatefulWidget {
  const StickerDragBackdrop({
    super.key,
    required this.child,
    this.collapse = false,
  });
  final Widget child;
  final bool collapse;

  @override
  State<StickerDragBackdrop> createState() => _BackdropState();
}

class _BackdropState extends State<StickerDragBackdrop> {
  bool dragging = false;
  void showTimeline(bool value) {
    if (mounted && dragging != value) setState(() => dragging = value);
  }

  @override
  Widget build(BuildContext context) => widget.collapse
      ? Offstage(offstage: dragging, child: widget.child)
      : IgnorePointer(
          ignoring: dragging,
          child: Opacity(opacity: dragging ? 0 : 1, child: widget.child),
        );
}

class StickerDragSource extends StatefulWidget {
  const StickerDragSource({
    super.key,
    required this.handler,
    required this.preview,
    required this.loadBytes,
    required this.child,
  });
  final StickerDropHandler handler;
  final Widget preview;
  final StickerBytes loadBytes;
  final Widget child;

  @override
  State<StickerDragSource> createState() => _DragSourceState();
}

class _DragSourceState extends State<StickerDragSource> {
  late final drag = _StickerDrag(this);
  _BackdropState? backdrop;

  void start() {
    drag.start();
    backdrop = context.findAncestorStateOfType<_BackdropState>();
    backdrop?.showTimeline(true);
  }

  void finish(DraggableDetails _) {
    drag.stop();
    backdrop?.showTimeline(false);
    backdrop = null;
  }

  @override
  void dispose() {
    drag.stop();
    final oldBackdrop = backdrop;
    if (oldBackdrop != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => oldBackdrop.showTimeline(false),
      );
    }
    drag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final feedback = ListenableBuilder(
      listenable: drag,
      child: widget.preview,
      builder: (context, preview) => FractionalTranslation(
        translation: const Offset(-.5, -.5),
        child: Opacity(
          opacity: drag.hover == null ? .94 : 0,
          child: Transform.rotate(
            angle: drag.angle,
            child: SizedBox.square(dimension: 64 * drag.zoom, child: preview),
          ),
        ),
      ),
    );
    Widget draggable(bool mouse, Widget child) => _InputDraggable(
      mouse: mouse,
      data: drag,
      feedback: feedback,
      onDragStarted: start,
      onDragEnd: finish,
      child: child,
    );
    return Listener(
      onPointerDown: drag.rememberPointer,
      child: draggable(false, draggable(true, widget.child)),
    );
  }
}

/// Mouse presses can drag immediately. A touch can scroll the drawer until
/// the user holds still to lift a sticker.
class _InputDraggable extends Draggable<_StickerDrag> {
  const _InputDraggable({
    required this.mouse,
    required super.data,
    required super.feedback,
    required super.child,
    required super.onDragStarted,
    required super.onDragEnd,
  }) : super(
         dragAnchorStrategy: pointerDragAnchorStrategy,
         rootOverlay: true,
         maxSimultaneousDrags: 1,
       );
  final bool mouse;

  @override
  MultiDragGestureRecognizer createRecognizer(
    GestureMultiDragStartCallback onStart,
  ) {
    final MultiDragGestureRecognizer recognizer = mouse
        ? ImmediateMultiDragGestureRecognizer(
            supportedDevices: const {
              PointerDeviceKind.mouse,
              PointerDeviceKind.trackpad,
            },
          )
        : DelayedMultiDragGestureRecognizer(
            supportedDevices: const {
              PointerDeviceKind.touch,
              PointerDeviceKind.stylus,
              PointerDeviceKind.invertedStylus,
            },
          );
    return recognizer
      ..onStart = (position) => data!.active ? null : onStart(position);
  }
}

class _StickerDrag extends ChangeNotifier {
  _StickerDrag(this.source);
  final _DragSourceState source;
  late StickerDragSource lifted;
  bool active = false;
  int? first, second;
  int? view;
  Offset primary = Offset.zero,
      secondary = Offset.zero,
      initialVector = Offset.zero;
  double zoom = 1, angle = 0, initialZoom = 1, initialAngle = 0;
  BuildContext? hover;
  Offset local = Offset.zero;
  EagerGestureRecognizer? secondaryGesture;

  void rememberPointer(PointerDownEvent event) {
    if (active) return;
    first = event.pointer;
    view = event.viewId;
    primary = event.position;
  }

  void start() {
    active = true;
    lifted = source.widget;
    zoom = 1;
    angle = 0;
    hover = null;
    GestureBinding.instance.pointerRouter.addGlobalRoute(track);
  }

  void stop() {
    if (!active) return;
    GestureBinding.instance.pointerRouter.removeGlobalRoute(track);
    secondaryGesture?.dispose();
    secondaryGesture = null;
    first = second = null;
    hover = null;
    active = false;
  }

  void track(PointerEvent event) {
    if (event.kind != PointerDeviceKind.touch || event.viewId != view) return;
    if (event is PointerDownEvent && event.pointer != first && second == null) {
      second = event.pointer;
      secondary = event.position;
      initialVector = secondary - primary;
      initialZoom = zoom;
      initialAngle = angle;
      // The adjusting finger must not open the photo or scroll its message.
      secondaryGesture ??= EagerGestureRecognizer();
      secondaryGesture!.addPointer(event);
    } else if (event is PointerMoveEvent) {
      if (event.pointer == first) {
        primary = event.position;
      } else if (event.pointer == second) {
        secondary = event.position;
      } else {
        return;
      }
      if (second == null || initialVector.distance < 2) return;
      final vector = secondary - primary;
      if (vector.distance < 2) return;
      zoom = (initialZoom * vector.distance / initialVector.distance).clamp(
        .2,
        4,
      );
      final rotation =
          initialAngle + vector.direction - initialVector.direction;
      angle = math.atan2(math.sin(rotation), math.cos(rotation));
      notifyListeners();
    } else if ((event is PointerUpEvent || event is PointerCancelEvent) &&
        event.pointer == second) {
      second = null;
    }
  }

  bool accepts(BuildContext context) =>
      active && source.mounted && lifted.handler.accepts(context);

  void scroll(PointerSignalEvent event) {
    if (!active || event is! PointerScrollEvent || event.scrollDelta.dy == 0) {
      return;
    }
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      if (!active) return;
      final delta = event.scrollDelta.dy;
      if (HardwareKeyboard.instance.isShiftPressed) {
        final rotation = angle - delta * math.pi / 720;
        angle = math.atan2(math.sin(rotation), math.cos(rotation));
      } else {
        zoom = (zoom * math.exp(-delta / 500)).clamp(.2, 4);
      }
      notifyListeners();
    });
  }

  void move(BuildContext context, Offset point) {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !accepts(context)) return;
    hover = context;
    local = box.globalToLocal(point);
    notifyListeners();
  }

  StickerPosition position(Size size, Offset offset) {
    final initial = StickerPosition.forTarget(size);
    return initial.change(
      x: offset.dx / size.width,
      y: offset.dy / size.height,
      scale: initial.scale * zoom,
      rotation: angle * 180 / math.pi,
    );
  }

  void leave(BuildContext context) {
    if (hover != context) return;
    hover = null;
    if (source.mounted) notifyListeners();
  }
}

class StickerDropTarget extends StatelessWidget {
  const StickerDropTarget({
    super.key,
    required this.target,
    required this.child,
  });
  final int target;
  final Widget child;

  @override
  Widget build(BuildContext context) => DragTarget<_StickerDrag>(
    key: ValueKey('sticker-drop-$target'),
    onWillAcceptWithDetails: (details) => details.data.accepts(context),
    onMove: (details) => details.data.move(context, details.offset),
    onLeave: (drag) => drag?.leave(context),
    onAcceptWithDetails: (details) {
      final drag = details.data;
      final box = context.findRenderObject() as RenderBox?;
      if (!drag.accepts(context) ||
          box == null ||
          !box.hasSize ||
          box.size.isEmpty) {
        return;
      }
      final position = drag.position(
        box.size,
        box.globalToLocal(details.offset),
      );
      final source = drag.lifted;
      unawaited(source.handler.place(source.loadBytes, target, position));
    },
    builder: (context, candidates, rejected) {
      final drag = candidates.firstOrNull;
      return Listener(
        behavior: HitTestBehavior.translucent,
        onPointerSignal: drag?.scroll,
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            child,
            if (drag != null && drag.source.mounted)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primary,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: LayoutBuilder(
                      builder: (context, box) => ListenableBuilder(
                        listenable: drag,
                        child: drag.lifted.preview,
                        builder: (context, preview) => Stack(
                          clipBehavior: Clip.none,
                          children: [
                            if (!box.biggest.isEmpty)
                              StickerOnSurface(
                                position: drag.position(
                                  box.biggest,
                                  drag.local,
                                ),
                                size: box.biggest,
                                child: preview!,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}
