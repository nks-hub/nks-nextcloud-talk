import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart'
    show EagerGestureRecognizer, kPrimaryButton;
import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';

import 'sticker_image.dart';

const stickerPlacementFeature = 'chat.stickerPlacements';

@immutable
class StickerPosition {
  const StickerPosition({
    this.x = .8,
    this.y = .35,
    this.scale = .32,
    this.rotation = 0,
  });

  final double x, y, scale, rotation;

  static StickerPosition forTarget(Size? size) {
    if (size == null || size.isEmpty) return const StickerPosition();
    return StickerPosition(
      scale: math.min(.32, .6 * size.height / size.width).clamp(.05, 1),
    );
  }

  static StickerPosition? fromMap(Map<String, dynamic> data) {
    double? read(String key, double min, double max) {
      final v = data[key];
      return v is num && v.isFinite && v >= min && v <= max
          ? v.toDouble()
          : null;
    }

    final x = read('x', 0, 1), y = read('y', 0, 1);
    final scale = read('scale', .05, 1), angle = read('rotation', -180, 180);
    if (x == null || y == null || scale == null || angle == null) return null;
    return StickerPosition(x: x, y: y, scale: scale, rotation: angle);
  }

  Map<String, Object?> toJson() => {
    'x': x,
    'y': y,
    'scale': scale,
    'rotation': rotation,
  };

  StickerPosition change({
    double? x,
    double? y,
    double? scale,
    double? rotation,
  }) => StickerPosition(
    x: (x ?? this.x).clamp(0, 1),
    y: (y ?? this.y).clamp(0, 1),
    scale: (scale ?? this.scale).clamp(.05, 1),
    rotation: (rotation ?? this.rotation).clamp(-180, 180),
  );

  @override
  bool operator ==(Object other) =>
      other is StickerPosition &&
      other.x == x &&
      other.y == y &&
      other.scale == scale &&
      other.rotation == rotation;
  @override
  int get hashCode => Object.hash(x, y, scale, rotation);

  /// The centre stays on the message; the sticker may reach past its edges.
  Rect bounds(Size size) => Rect.fromCenter(
    center: Offset(x * size.width, y * size.height),
    width: size.width * scale,
    height: size.width * scale,
  );

  bool overhangs(Size size) {
    final rect = bounds(size), radians = rotation * math.pi / 180;
    final reach =
        rect.width * (math.cos(radians).abs() + math.sin(radians).abs()) / 2;
    return rect.center.dx < reach ||
        rect.center.dy < reach ||
        rect.center.dx > size.width - reach ||
        rect.center.dy > size.height - reach;
  }
}

/// Everything outside the box it clips, for the part of a sticker the
/// message's own layer cuts off.
class StickerOverhangClip extends CustomClipper<Path> {
  const StickerOverhangClip();
  @override
  Path getClip(Size size) => Path()
    ..fillType = PathFillType.evenOdd
    // A sticker is at most as wide as its message and centred on it.
    ..addRect((Offset.zero & size).inflate(size.longestSide))
    ..addRect(Offset.zero & size);
  @override
  bool shouldReclip(StickerOverhangClip oldClipper) => false;
}

class StickerOnSurface extends StatelessWidget {
  const StickerOnSurface({
    super.key,
    required this.position,
    required this.size,
    required this.child,
  });
  final StickerPosition position;
  final Size size;
  final Widget child;
  @override
  Widget build(BuildContext context) => Positioned.fromRect(
    rect: position.bounds(size),
    child: Transform.rotate(
      angle: position.rotation * math.pi / 180,
      child: child,
    ),
  );
}

typedef StickerTargetPreview = ({Uint8List bytes, Size size});

Future<StickerPosition?> chooseStickerPosition(
  BuildContext context, {
  required String target,
  required Uint8List bytes,
  StickerPosition? initial,
  StickerTargetPreview? preview,
}) => showDialog<StickerPosition>(
  context: context,
  builder: (_) => _StickerPlacementEditor(
    target: target,
    bytes: bytes,
    initial: initial ?? StickerPosition.forTarget(preview?.size),
    preview: preview,
  ),
);

class _StickerPlacementEditor extends StatefulWidget {
  const _StickerPlacementEditor({
    required this.target,
    required this.bytes,
    required this.initial,
    required this.preview,
  });
  final String target;
  final Uint8List bytes;
  final StickerPosition initial;
  final StickerTargetPreview? preview;

  @override
  State<_StickerPlacementEditor> createState() =>
      _StickerPlacementEditorState();
}

class _StickerPlacementEditorState extends State<_StickerPlacementEditor> {
  late StickerPosition position = widget.initial;
  late StickerPosition start;
  // Room around the message, so a sticker that hangs over its edge shows.
  static const _margin = 56.0;
  Size surface = Size.zero;
  Offset origin = Offset.zero;
  Offset handleCenter = Offset.zero;
  Offset handleVector = Offset.zero;
  int? handlePointer;

  double _angle(double degrees) => (degrees + 180) % 360 - 180;

  Widget _handle(BuildContext canvas, Size size) {
    final rect = position.bounds(size);
    final hit = math.min(44.0, size.shortestSide);
    final inset = hit / 2;
    final right = rect.center.dx <= size.width / 2;
    final below = rect.center.dy <= size.height / 2;
    final distance = math.max(rect.width / 2, 28.0);
    final center = Offset(
      (rect.center.dx + (right ? distance : -distance)).clamp(
        inset,
        size.width - inset,
      ),
      (rect.center.dy + (below ? distance : -distance)).clamp(
        inset,
        size.height - inset,
      ),
    );
    final colors = Theme.of(context).colorScheme;
    return Positioned.fromRect(
      rect: Rect.fromCenter(center: center, width: hit, height: hit),
      child: MouseRegion(
        cursor: SystemMouseCursors.grab,
        child: RawGestureDetector(
          key: const Key('sticker-transform-handle'),
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          gestures: {
            EagerGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                  EagerGestureRecognizer.new,
                  (_) {},
                ),
          },
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (details) {
              if (handlePointer != null || details.buttons != kPrimaryButton) {
                return;
              }
              handlePointer = details.pointer;
              start = position;
              handleCenter = (canvas.findRenderObject()! as RenderBox)
                  .localToGlobal(rect.center);
              handleVector = details.position - handleCenter;
            },
            onPointerUp: (event) {
              if (event.pointer == handlePointer) handlePointer = null;
            },
            onPointerCancel: (event) {
              if (event.pointer == handlePointer) handlePointer = null;
            },
            onPointerMove: (details) {
              if (handlePointer != details.pointer) return;
              final vector = details.position - handleCenter;
              if (handleVector.distance < 2 || vector.distance < 2) return;
              setState(
                () => position = start.change(
                  scale: start.scale * vector.distance / handleVector.distance,
                  rotation: _angle(
                    start.rotation +
                        (vector.direction - handleVector.direction) *
                            180 /
                            math.pi,
                  ),
                ),
              );
            },
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.primary,
                  border: Border.all(color: colors.surface, width: 2),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.rotate_right,
                    size: 18,
                    color: colors.onPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return AlertDialog(
      title: Text(strings.stickerPlace),
      content: SizedBox(
        width: 380,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(strings.stickerPlaceHint),
              const SizedBox(height: 12),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => setState(
                  () => position = position.change(
                    x: (d.localPosition.dx - _margin) / surface.width,
                    y: (d.localPosition.dy - _margin) / surface.height,
                  ),
                ),
                onScaleStart: (d) {
                  start = position;
                  origin = d.localFocalPoint;
                },
                onScaleUpdate: (d) {
                  final delta = d.localFocalPoint - origin;
                  setState(
                    () => position = start.change(
                      x: start.x + delta.dx / surface.width,
                      y: start.y + delta.dy / surface.height,
                      scale: start.scale * d.scale,
                      rotation: _angle(
                        start.rotation + d.rotation * 180 / math.pi,
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(_margin),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 240),
                    child: AspectRatio(
                      aspectRatio: widget.preview?.size.aspectRatio ?? 2.8,
                      child: LayoutBuilder(
                        builder: (canvas, box) {
                          final size = surface = box.biggest;
                          return Stack(
                            key: const Key('sticker-placement-canvas'),
                            fit: StackFit.expand,
                            clipBehavior: Clip.none,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: ColoredBox(
                                  color: colors.secondaryContainer,
                                  child: switch (widget.preview) {
                                    final preview? => Image.memory(
                                      preview.bytes,
                                      fit: BoxFit.fill,
                                      semanticLabel: widget.target,
                                    ),
                                    null => Padding(
                                      padding: const EdgeInsets.all(14),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          widget.target,
                                          maxLines: 4,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: colors.onSecondaryContainer,
                                          ),
                                        ),
                                      ),
                                    ),
                                  },
                                ),
                              ),
                              StickerOnSurface(
                                position: position,
                                size: size,
                                child: DecoratedBox(
                                  position: DecorationPosition.foreground,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: colors.primary,
                                      width: 1,
                                    ),
                                  ),
                                  child: StickerImage.memory(
                                    widget.bytes,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              _handle(canvas, size),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              Text(strings.stickerSize),
              Slider(
                value: position.scale,
                semanticFormatterCallback: (value) =>
                    '${strings.stickerSize} ${(100 * value).round()}%',
                min: .05,
                max: 1,
                onChanged: (v) =>
                    setState(() => position = position.change(scale: v)),
              ),
              Text(strings.stickerAngle),
              Slider(
                value: position.rotation,
                semanticFormatterCallback: (value) =>
                    '${strings.stickerAngle} ${value.round()}°',
                min: -180,
                max: 180,
                onChanged: (v) =>
                    setState(() => position = position.change(rotation: v)),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        FilledButton(
          key: const Key('confirm-sticker-placement'),
          onPressed: () => Navigator.pop(context, position),
          child: Text(strings.stickerPlaceConfirm),
        ),
      ],
    );
  }
}
