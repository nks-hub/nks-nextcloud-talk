part of 'sticker_surface.dart';

typedef _LegacyCopy = ({ScrollPosition? scroll, int target, int message});

final _legacyCopies = ChangeNotifierProvider.autoDispose
    .family<_LegacyCopies, StickerRoom>((_, _) => _LegacyCopies());

class _LegacyCopies extends ChangeNotifier {
  final _visible = <Object, _LegacyCopy>{};
  bool _disposed = false;

  bool contains(_LegacyCopy copy) => _visible.containsValue(copy);

  void update(Object owner, _LegacyCopy? copy) {
    if (_disposed || _visible[owner] == copy) return;
    if (copy == null) {
      _visible.remove(owner);
    } else {
      _visible[owner] = copy;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Earlier servers stored the image in a reply. Keep that reply available if
/// it has any content of its own or the attached image is out of view.
class LegacyStickerReply extends ConsumerWidget {
  const LegacyStickerReply({
    super.key,
    required this.room,
    required this.message,
    required this.child,
  });
  final StickerRoom room;
  final ChatMessage message;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = message.messageParameters.entries.singleOrNull;
    final parent = message.parent;
    if (parent is! ChatFullParent ||
        file == null ||
        stickerFileName(file.value) == null ||
        (message.message.trim().isNotEmpty &&
            message.message.trim() != '{${file.key}}') ||
        message.reactions.isNotEmpty ||
        (message.threadReplies ?? 0) > 0 ||
        message.isThread == true ||
        (message.lastEditTimestamp ?? 0) > 0 ||
        message.metadata['pinnedAt'] != null) {
      return child;
    }
    final scroll = Scrollable.maybeOf(context)?.position;
    if (scroll == null) return child;
    final copy = (
      scroll: scroll,
      target: parent.messageId,
      message: message.messageId,
    );
    return ref.watch(_legacyCopies(room).select((data) => data.contains(copy)))
        ? const SizedBox.shrink()
        : child;
  }
}

class _VisibleLegacyLayer extends StatefulWidget {
  const _VisibleLegacyLayer({
    required this.tracker,
    required this.target,
    required this.message,
    required this.child,
  });
  final _LegacyCopies tracker;
  final int target, message;
  final Widget child;

  @override
  State<_VisibleLegacyLayer> createState() => _VisibleLegacyLayerState();
}

class _VisibleLegacyLayerState extends State<_VisibleLegacyLayer> {
  ScrollPosition? _scroll;
  bool _scheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Scrollable.maybeOf(context)?.position;
    if (_scroll != next) {
      _scroll?.removeListener(_measure);
      _scroll = next;
      next?.addListener(_measure);
    }
    _measure();
  }

  void _measure() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted) return;
      final box = context.findRenderObject();
      final viewport = RenderAbstractViewport.maybeOf(box);
      final visible =
          _scroll != null &&
          box is RenderBox &&
          box.hasSize &&
          viewport != null &&
          viewport.paintBounds.overlaps(
            MatrixUtils.transformRect(
              box.getTransformTo(viewport),
              box.paintBounds,
            ),
          );
      widget.tracker.update(
        this,
        visible
            ? (scroll: _scroll, target: widget.target, message: widget.message)
            : null,
      );
    });
  }

  @override
  void dispose() {
    _scroll?.removeListener(_measure);
    final tracker = widget.tracker;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => tracker.update(this, null),
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
