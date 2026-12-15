part of 'photo_notes.dart';

// A second note can be an edit to a row far outside the viewport.
AsyncValue<List<CachedChatMessage>> watchMessagesWithPhotoNotes(
  WidgetRef ref,
  ChatRoomProviderKey key,
  ChatMessage? Function(CachedChatMessage) parse,
) {
  final messages = chatMessagesProvider(key);
  ref.listen(messages, (before, after) {
    final old = before?.valueOrNull, rows = after.asData?.value;
    if (old == null || rows == null || identical(old, rows)) return;
    final signal = photoNoteSignalsProvider((
      accountId: key.accountId,
      roomToken: key.roomToken,
    ));
    if (!ref.exists(signal)) return;
    final markers = {
      for (final m in old)
        if (m.referenceId.startsWith(PhotoNoteMessage.referencePrefix))
          m.messageId: m.rawJson,
    };
    for (final row in rows.reversed) {
      if (!row.referenceId.startsWith(PhotoNoteMessage.referencePrefix)) {
        continue;
      }
      final previous = markers[row.messageId];
      if (previous == row.rawJson ||
          (previous == null &&
              old.isNotEmpty &&
              row.messageId <= old.last.messageId)) {
        continue;
      }
      final message = parse(row);
      if (message != null && PhotoNoteMessage.tryParse(message) != null) {
        ref.read(signal).emit();
        return;
      }
    }
  });
  return ref.watch(messages);
}

const _summaryFeature = 'chat.photoNotesSummary';
const _summaryBatch = 25;

final _summarySupport = FutureProvider.autoDispose.family<bool, String>(
  (ref, account) => ref
      .watch(ownTalkExtensionsServiceProvider)
      .supports(account, _summaryFeature),
);

/// How many pins and replies a photo has, and the newest post among them.
final class PhotoNoteSummary {
  const PhotoNoteSummary({
    required this.pins,
    required this.replies,
    required this.lastId,
    required this.lastPin,
    required this.lastAuthor,
    required this.lastText,
  });

  factory PhotoNoteSummary.fromJson(Map<String, dynamic> row) {
    final last = row['last'] as Map<String, dynamic>;
    return PhotoNoteSummary(
      pins: row['pins'] as int,
      replies: row['replies'] as int,
      lastId: last['id'] as String,
      lastPin: last['pinId'] as String,
      lastAuthor: last['author'] as String,
      lastText: last['body'] as String,
    );
  }

  final int pins, replies;
  final String lastId, lastPin, lastAuthor, lastText;
}

typedef PhotoNoteRoom = ({String accountId, String roomToken});

final photoNoteSummariesProvider = Provider.autoDispose
    .family<RoomPhotoNotes, PhotoNoteRoom>((ref, room) {
      final service = ref.watch(ownTalkExtensionsServiceProvider);
      final notes = RoomPhotoNotes((photos) async {
        final response = await service.featureRequest(
          accountId: room.accountId,
          feature: _summaryFeature,
          path: ['room', room.roomToken, 'photo-notes'],
          query: {
            'photos': [
              for (final photo in photos) '${photo.message}:${photo.file}',
            ].join(','),
          },
        );
        return {
          for (final row
              in (response['items'] as List).cast<Map<String, dynamic>>())
            (
              room: room.roomToken,
              message: row['messageId'] as int,
              file: row['fileId'] as int,
            ): PhotoNoteSummary.fromJson(
              row,
            ),
        };
      })..active = ref.read(windowActiveProvider);
      final signals = ref.watch(photoNoteSignalsProvider(room));
      signals.addListener(notes.refresh);
      ref
        ..onDispose(() => signals.removeListener(notes.refresh))
        ..listen(windowActiveProvider, (_, active) => notes.active = active)
        ..onDispose(notes.dispose);
      return notes;
    });

/// Summaries of the photos on screen, read together instead of one by one.
class RoomPhotoNotes extends ChangeNotifier {
  RoomPhotoNotes(this._load, {this.interval = const Duration(seconds: 30)});

  final Duration interval;
  final Future<Map<PhotoNoteTarget, PhotoNoteSummary>> Function(
    List<PhotoNoteTarget> photos,
  )
  _load;
  final _photos = <PhotoNoteTarget, int>{};
  final _items = <PhotoNoteTarget, PhotoNoteSummary>{};
  Timer? _timer;
  bool _active = true, _running = false, _again = false, _disposed = false;

  PhotoNoteSummary? of(PhotoNoteTarget photo) => _items[photo];

  set active(bool value) {
    if (_active == value) return;
    _active = value;
    value ? refresh() : _timer?.cancel();
  }

  void add(PhotoNoteTarget photo) {
    final count = _photos.update(photo, (n) => n + 1, ifAbsent: () => 1);
    if (count == 1) refresh();
  }

  void remove(PhotoNoteTarget photo) {
    final count = _photos[photo] ?? 0;
    if (count > 1) {
      _photos[photo] = count - 1;
      return;
    }
    // The summary stays, so scrolling back does not make the badge jump in.
    _photos.remove(photo);
    if (_photos.isEmpty) _timer?.cancel();
  }

  void refresh() {
    if (_disposed || !_active || _photos.isEmpty) return;
    if (_running) {
      _again = true;
      return;
    }
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 180), _read);
  }

  Future<void> _read() async {
    _running = true;
    final photos = _photos.keys.toList();
    try {
      for (var i = 0; i < photos.length && !_disposed; i += _summaryBatch) {
        final batch = photos.skip(i).take(_summaryBatch).toList();
        final found = await _load(batch);
        if (_disposed) return;
        for (final photo in batch) {
          final summary = found[photo];
          summary == null ? _items.remove(photo) : _items[photo] = summary;
        }
        notifyListeners();
      }
    } on Object {
      // What is already shown stays; the next round asks again.
    } finally {
      _running = false;
      if (!_disposed && _active && _photos.isNotEmpty) {
        if (_again) {
          _again = false;
          refresh();
        } else {
          _timer = Timer(interval, _read);
        }
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}

typedef SeenPhotoPost = ({String photo, String post});

String _photoKey(PhotoNoteTarget photo) =>
    '${photo.room}/${photo.message}/${photo.file}';

/// The newest post of each photo this device has already opened.
final class PhotoNoteSeenStore extends AccountCollectionStore<SeenPhotoPost> {
  PhotoNoteSeenStore({Directory? directory})
    : super('photo-notes-seen-v1', directory);

  static const _maximum = 500;

  Future<void> mark(AccountId account, PhotoNoteTarget photo, String post) =>
      update(account, (entries) {
        final key = _photoKey(photo);
        entries
          ..removeWhere((entry) => entry.photo == key)
          ..add((photo: key, post: post));
        if (entries.length > _maximum) {
          entries.removeRange(0, entries.length - _maximum);
        }
      });

  @override
  SeenPhotoPost decode(Map<String, Object?> json) =>
      (photo: json['photo']! as String, post: json['post']! as String);

  @override
  Map<String, Object?> encode(SeenPhotoPost entry) => {
    'photo': entry.photo,
    'post': entry.post,
  };
}

final photoNoteSeenStoreProvider = Provider<PhotoNoteSeenStore>((ref) {
  final store = PhotoNoteSeenStore();
  ref.onDispose(store.dispose);
  return store;
});

final _seenPosts = FutureProvider.autoDispose
    .family<Map<String, String>, String>((ref, account) async {
      final store = ref.watch(photoNoteSeenStoreProvider);
      void changed() => ref.invalidateSelf();
      store.addListener(changed);
      ref.onDispose(() => store.removeListener(changed));
      return {
        for (final entry in await store.read(AccountId.parse(account)))
          entry.photo: entry.post,
      };
    });

/// The pins of a photo in the conversation: how many there are, the newest
/// post and a dot while it is unread. Nothing is drawn for a photo without
/// pins or on a server that cannot count them.
class PhotoNotesBadge extends ConsumerWidget {
  const PhotoNotesBadge({super.key, required this.photo, this.compact = false});

  final NotedPhoto photo;

  /// Only the counts, for a tile of an album.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(_summarySupport(photo.account.id)).valueOrNull != true) {
      return const SizedBox.shrink();
    }
    final notes = ref.watch(
      photoNoteSummariesProvider((
        accountId: photo.account.id,
        roomToken: photo.target.room,
      )),
    );
    return _WatchedPhoto(
      key: ValueKey((identityHashCode(notes), photo.target)),
      notes: notes,
      target: photo.target,
      builder: (context, summary) =>
          _PhotoNotesChip(photo: photo, summary: summary, compact: compact),
    );
  }
}

class _WatchedPhoto extends StatefulWidget {
  const _WatchedPhoto({
    super.key,
    required this.notes,
    required this.target,
    required this.builder,
  });

  final RoomPhotoNotes notes;
  final PhotoNoteTarget target;
  final Widget Function(BuildContext context, PhotoNoteSummary summary) builder;

  @override
  State<_WatchedPhoto> createState() => _WatchedPhotoState();
}

class _WatchedPhotoState extends State<_WatchedPhoto> {
  @override
  void initState() {
    super.initState();
    widget.notes.add(widget.target);
  }

  @override
  void dispose() {
    widget.notes.remove(widget.target);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.notes,
    builder: (context, _) => switch (widget.notes.of(widget.target)) {
      final summary? => widget.builder(context, summary),
      null => const SizedBox.shrink(),
    },
  );
}

class _PhotoNotesChip extends ConsumerWidget {
  const _PhotoNotesChip({
    required this.photo,
    required this.summary,
    required this.compact,
  });

  final NotedPhoto photo;
  final PhotoNoteSummary summary;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(
      context,
    ).textTheme.labelMedium?.copyWith(color: scheme.onSurface);
    final author =
        ref
            .watch(
              callParticipantNamesProvider((
                accountId: photo.account.id,
                roomToken: photo.target.room,
              )),
            )
            .valueOrNull?['actor:users:${summary.lastAuthor}'] ??
        summary.lastAuthor;
    final seen = ref.watch(_seenPosts(photo.account.id)).valueOrNull;
    final unread =
        seen != null &&
        summary.lastAuthor != photo.account.loginName &&
        seen[_photoKey(photo.target)] != summary.lastId;
    final counts =
        '${strings.photoPinsCount(summary.pins)}, '
        '${strings.photoPinRepliesCount(summary.replies)}';
    final message = '$counts. $author: ${summary.lastText}';
    Widget count(IconData icon, int value) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: scheme.onSurface),
        const SizedBox(width: 3),
        Text('$value', style: style),
      ],
    );
    return Padding(
      padding: EdgeInsets.only(top: compact ? 0 : 6),
      child: Semantics(
        button: true,
        label: unread ? '$message. ${strings.photoNotesUnread}' : message,
        excludeSemantics: true,
        child: Tooltip(
          message: message,
          excludeFromSemantics: true,
          child: Material(
            color: scheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: Key(
                'photo-notes-badge-${photo.target.message}-${photo.target.file}',
              ),
              onTap: () => unawaited(
                openPhotoNotes(context, photo, pin: summary.lastPin),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    if (unread)
                      Container(
                        key: const Key('photo-notes-unread'),
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    count(Icons.location_on_outlined, summary.pins),
                    if (summary.replies > 0)
                      count(Icons.chat_bubble_outline, summary.replies),
                    if (!compact)
                      Flexible(
                        child: Text(
                          '$author: ${summary.lastText}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
