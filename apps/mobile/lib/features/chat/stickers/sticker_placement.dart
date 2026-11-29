import 'dart:math' as math;

import 'package:flutter/foundation.dart';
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

  Rect bounds(Size size) {
    final radians = rotation * math.pi / 180;
    final extent = math.cos(radians).abs() + math.sin(radians).abs();
    final side = math.min(size.width * scale, size.shortestSide / extent);
    final half = math.min(size.shortestSide / 2, side * extent / 2);
    return Rect.fromCenter(
      center: Offset(
        (x * size.width).clamp(half, size.width - half),
        (y * size.height).clamp(half, size.height - half),
      ),
      width: side,
      height: side,
    );
  }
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
  Offset origin = Offset.zero;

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
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: AspectRatio(
                  aspectRatio: widget.preview?.size.aspectRatio ?? 2.8,
                  child: LayoutBuilder(
                    builder: (_, box) {
                      final size = box.biggest;
                      return GestureDetector(
                        key: const Key('sticker-placement-canvas'),
                        onTapUp: (d) => setState(
                          () => position = position.change(
                            x: d.localPosition.dx / size.width,
                            y: d.localPosition.dy / size.height,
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
                              x: start.x + delta.dx / size.width,
                              y: start.y + delta.dy / size.height,
                              scale: start.scale * d.scale,
                              rotation:
                                  start.rotation + d.rotation * 180 / math.pi,
                            ),
                          );
                        },
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: ColoredBox(
                            color: colors.secondaryContainer,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (widget.preview case final preview?)
                                  Image.memory(
                                    preview.bytes,
                                    fit: BoxFit.fill,
                                    semanticLabel: widget.target,
                                  )
                                else
                                  Padding(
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
                                StickerOnSurface(
                                  position: position,
                                  size: size,
                                  child: StickerImage.memory(
                                    widget.bytes,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Text(strings.stickerSize),
              Slider(
                value: position.scale,
                min: .05,
                max: 1,
                onChanged: (v) =>
                    setState(() => position = position.change(scale: v)),
              ),
              Text(strings.stickerAngle),
              Slider(
                value: position.rotation,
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
