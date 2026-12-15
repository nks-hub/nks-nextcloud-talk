part of 'photo_notes.dart';

// A covered viewer leaves polling to the versioned discussion on top of it.
List<_Pin> _viewerPins(BuildContext context, WidgetRef ref, NotedPhoto photo) {
  if (ModalRoute.isCurrentOf(context) == false ||
      ref.watch(_support(photo.account.id)).valueOrNull != true) {
    return const [];
  }
  return ref
          .watch(
            _discussion((
              account: photo.account.id,
              photo: photo.target,
              version: null,
            )),
          )
          .pins ??
      const [];
}

/// Draws the pins of [photo] over [child], which has to be exactly the picture.
class PhotoPinsOverlay extends ConsumerWidget {
  const PhotoPinsOverlay({super.key, required this.photo, required this.child});

  final NotedPhoto photo;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pins = _viewerPins(context, ref, photo);
    if (pins.isEmpty) return child;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, box) => Stack(
              children: [
                for (final (index, pin) in pins.indexed)
                  _PhotoPinMark(
                    key: Key('photo-pin-${pin.entry.id}'),
                    point: pin.point,
                    size: box.biggest,
                    label: '${index + 1}',
                    onTap: () => unawaited(
                      openPhotoNotes(context, photo, pin: pin.entry.id),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Hides the pins drawn by [PhotoPinsOverlay]. Absent while there are none.
class PhotoPinsToggle extends ConsumerWidget {
  const PhotoPinsToggle({
    super.key,
    required this.photo,
    required this.visible,
    required this.onChanged,
  });

  final NotedPhoto photo;
  final bool visible;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final pins = _viewerPins(context, ref, photo);
    if (pins.isEmpty) return const SizedBox.shrink();
    return IconButton(
      key: const Key('photo-pins-toggle'),
      color: Colors.white,
      tooltip: visible ? strings.photoPinsHide : strings.photoPinsShow,
      icon: Icon(
        visible ? Icons.location_off_outlined : Icons.location_on_outlined,
      ),
      onPressed: () => onChanged(!visible),
    );
  }
}

/// One numbered pin at [point], a fraction of [size], the photo it sits on.
class _PhotoPinMark extends StatelessWidget {
  static const diameter = 40.0;

  const _PhotoPinMark({
    super.key,
    required this.point,
    required this.size,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final Offset point;
  final Size size;
  final String label;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final name = '${AppLocalizations.of(context).photoPin} $label';
    final color = selected ? Colors.amber.shade800 : Colors.indigo.shade700;
    final button = IgnorePointer(
      ignoring: onTap == null,
      child: Semantics(
        button: onTap != null,
        label: name,
        child: Tooltip(
          message: name,
          child: IconButton.filled(
            style: IconButton.styleFrom(
              backgroundColor: color,
              disabledBackgroundColor: color,
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white, width: 2),
              padding: EdgeInsets.zero,
            ),
            onPressed: onTap,
            icon: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // Both the viewer and the editor zoom the photo beneath the marker.
    final transform = context
        .findAncestorWidgetOfExactType<InteractiveViewer>()
        ?.transformationController;
    Widget position(double scale, Widget child) {
      final side = (diameter / scale).clamp(0.0, size.shortestSide);
      double start(double fraction, double length) =>
          (fraction * length - side / 2).clamp(0.0, length - side);
      return Positioned(
        left: start(point.dx, size.width),
        top: start(point.dy, size.height),
        width: side,
        height: side,
        child: FittedBox(
          child: SizedBox.square(dimension: diameter, child: child),
        ),
      );
    }

    if (transform == null) return position(1, button);
    return ValueListenableBuilder<Matrix4>(
      valueListenable: transform,
      child: button,
      builder: (_, matrix, child) =>
          position(matrix.getMaxScaleOnAxis(), child!),
    );
  }
}
