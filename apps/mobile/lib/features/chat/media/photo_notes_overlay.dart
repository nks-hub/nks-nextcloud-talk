part of 'photo_notes.dart';

typedef _PhotoPinsKey = ({String account, PhotoNoteTarget photo});

/// The pins of the photo's current version, for drawing them over it.
final _photoPins = FutureProvider.autoDispose.family<List<_Pin>, _PhotoPinsKey>(
  (ref, key) async {
    if (!await ref.watch(_support(key.account).future)) return const [];
    final photo = key.photo;
    final response = await ref
        .watch(ownTalkExtensionsServiceProvider)
        .featureRequest(
          accountId: key.account,
          feature: _feature,
          path: [
            'room',
            photo.room,
            'photo',
            '${photo.message}',
            '${photo.file}',
            'notes',
          ],
        );
    return [
      for (final pin in response['notes'] as List) _Pin.fromJson(pin as Map),
    ];
  },
);

/// Draws the pins of [photo] over [child], which has to be exactly the picture.
class PhotoPinsOverlay extends ConsumerWidget {
  const PhotoPinsOverlay({super.key, required this.photo, required this.child});

  final NotedPhoto photo;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pins =
        ref
            .watch(_photoPins((account: photo.account.id, photo: photo.target)))
            .valueOrNull ??
        const [];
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
    final pins = ref
        .watch(_photoPins((account: photo.account.id, photo: photo.target)))
        .valueOrNull;
    if (pins == null || pins.isEmpty) return const SizedBox.shrink();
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
    final diameter = 40.0.clamp(0.0, size.shortestSide);
    return Positioned(
      left: point.dx * size.width - diameter / 2,
      top: point.dy * size.height - diameter / 2,
      width: diameter,
      height: diameter,
      child: Semantics(
        button: onTap != null,
        label: name,
        child: Tooltip(
          message: name,
          child: IconButton.filled(
            style: IconButton.styleFrom(
              backgroundColor: selected
                  ? Colors.amber.shade800
                  : Colors.indigo.shade700,
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white, width: 2),
              padding: EdgeInsets.zero,
            ),
            onPressed: onTap,
            icon: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
