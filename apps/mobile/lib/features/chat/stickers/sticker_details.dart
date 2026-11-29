part of 'sticker_surface.dart';

final _hiddenStickerIds = FutureProvider.autoDispose
    .family<Set<int>, StickerRoom>((ref, room) {
      final store = ref.watch(stickerLibraryProvider);
      void refresh() => ref.invalidateSelf();
      store.addListener(refresh);
      ref.onDispose(() => store.removeListener(refresh));
      return store.hiddenPlacements(
        AccountId.parse(room.accountId),
        room.roomToken,
      );
    });

typedef _StickerAttributionKey = ({StickerRoom room, int source, int target});
final _stickerAttribution = FutureProvider.autoDispose
    .family<CachedChatMessage?, _StickerAttributionKey>((ref, key) async {
      final chat = ref.watch(chatRepositoryProvider);
      final service = ref.watch(chatServiceProvider);
      final room = key.room;
      Future<CachedChatMessage?> read(int id) => chat.getMessage(
        accountId: room.accountId,
        roomToken: room.roomToken,
        messageId: id,
      );
      final cached = await read(key.source);
      if (cached != null) return cached.deleted ? null : cached;
      final target = await read(key.target);
      await service.loadMessageContext(
        accountId: room.accountId,
        roomToken: room.roomToken,
        messageId: key.source,
        threadId: target?.threadId,
      );
      final fetched = await read(key.source);
      return fetched?.deleted == true ? null : fetched;
    });

Future<void> writeStickerPlacement(
  OwnTalkExtensionsService service, {
  required StickerRoom room,
  required int messageId,
  required int targetId,
  StickerPosition? position,
}) async {
  await service.featureRequest(
    accountId: room.accountId,
    feature: stickerPlacementFeature,
    path: ['room', room.roomToken, 'sticker', '$messageId'],
    method: position == null ? 'DELETE' : 'PUT',
    query: position == null ? {'targetId': '$targetId'} : null,
    values: position == null
        ? null
        : {'targetId': targetId, ...position.toJson()},
  );
}

Iterable<ChatContextMenuEntry> placedStickerDetailsAction(
  BuildContext context,
  WidgetRef ref,
  StoredAccount account,
  String roomToken,
  int target,
) sync* {
  if (ref.read(stickerPlacementSupportProvider(account.id)).valueOrNull !=
      true) {
    return;
  }
  final room = (accountId: account.id, roomToken: roomToken);
  final data = ref.read(stickerPlacementsProvider(room));
  if (data.forTarget(target).isEmpty) return;
  yield ChatContextMenuEntry(
    key: const Key('placed-sticker-details'),
    icon: Icons.layers_outlined,
    label: AppLocalizations.of(context).stickerDetails,
    onSelected: () => _showStickerDetails(context, account, room, target, data),
  );
}

Future<void> _showStickerDetails(
  BuildContext context,
  StoredAccount account,
  StickerRoom room,
  int target,
  RoomStickerPlacements data, {
  int? selected,
}) => showDialog<void>(
  context: context,
  builder: (_) => _StickerDetails(
    account: account,
    room: room,
    target: target,
    data: data,
    selected: selected,
  ),
);

class _StickerDetails extends ConsumerStatefulWidget {
  const _StickerDetails({
    required this.account,
    required this.room,
    required this.target,
    required this.data,
    this.selected,
  });
  final StoredAccount account;
  final StickerRoom room;
  final int target;
  final RoomStickerPlacements data;
  final int? selected;
  @override
  ConsumerState<_StickerDetails> createState() => _StickerDetailsState();
}

class _StickerDetailsState extends ConsumerState<_StickerDetails> {
  late int? selected = widget.selected;
  bool busy = false;
  String? feedback;

  Future<void> _act(Future<String?> Function() action) async {
    if (busy) return;
    setState(() {
      busy = true;
      feedback = null;
    });
    final strings = AppLocalizations.of(context);
    try {
      final result = await action();
      if (mounted) setState(() => feedback = result);
    } on StickerLibraryFull {
      if (mounted) setState(() => feedback = strings.stickerLibraryFull);
    } catch (_) {
      if (mounted) setState(() => feedback = strings.stickerLibraryFailed);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<Uint8List> _bytes(PlacedSticker item) {
    final uri = chatDavFileUri(
      widget.account,
      DavRelativePath.parse(item.filePath),
    );
    return ref.read(
      stickerFileProvider((account: widget.account, uri: uri)).future,
    );
  }

  Future<String?> _save(PlacedSticker item) async {
    final bytes = await _bytes(item);
    if (!mounted) return null;
    final message = AppLocalizations.of(context).stickerSaved;
    await ref
        .read(stickerLibraryProvider)
        .save(AccountId.parse(widget.room.accountId), bytes);
    return message;
  }

  Future<String?> _edit(PlacedSticker item) async {
    final bytes = await _bytes(item);
    if (!mounted) return null;
    final preview = await widget.data.preview(widget.target);
    if (!mounted) return null;
    final strings = AppLocalizations.of(context);
    final position = await chooseStickerPosition(
      context,
      target: strings.stickerTab,
      bytes: bytes,
      preview: preview,
      initial: item.position,
    );
    if (position == null || !mounted) return null;
    final placements = widget.data;
    try {
      await writeStickerPlacement(
        ref.read(ownTalkExtensionsServiceProvider),
        room: widget.room,
        messageId: item.messageId,
        targetId: item.targetId,
        position: position,
      );
    } catch (_) {
      return strings.stickerPlacementFailed;
    }
    placements.moved(item, position);
    if (mounted) Navigator.of(context).pop();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final items = widget.data.forTarget(widget.target).reversed.toList();
    final item =
        items.where((i) => i.messageId == selected).firstOrNull ??
        items.firstOrNull;
    final muted =
        ref.watch(_hiddenStickerIds(widget.room)).valueOrNull ?? const <int>{};
    final hidden = item != null && muted.contains(item.messageId);
    final sender = item == null
        ? null
        : ref.watch(
            _stickerAttribution((
              room: widget.room,
              source: item.messageId,
              target: item.targetId,
            )),
          );
    final user = sender?.valueOrNull;
    final local = MaterialLocalizations.of(context);
    final date = user == null || user.timestamp <= 0
        ? null
        : DateTime.fromMillisecondsSinceEpoch(user.timestamp * 1000);
    return AlertDialog(
      title: Text(strings.stickerDetails),
      scrollable: true,
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (items.length > 1)
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  for (var n = 0; n < items.length; n++)
                    IconButton(
                      tooltip: strings.stickerItemLabel(n + 1),
                      isSelected: item == items[n],
                      style: IconButton.styleFrom(
                        backgroundColor: item == items[n]
                            ? Theme.of(context).colorScheme.secondaryContainer
                            : null,
                      ),
                      onPressed: busy
                          ? null
                          : () => setState(() {
                              selected = items[n].messageId;
                              feedback = null;
                            }),
                      icon: SizedBox.square(
                        dimension: 32,
                        child: _StickerImage(
                          account: widget.account,
                          path: items[n].filePath,
                        ),
                      ),
                    ),
                ],
              ),
            if (item != null) ...[
              Padding(
                padding: const EdgeInsets.all(12),
                child: SizedBox.square(
                  dimension: 80,
                  child: _StickerImage(
                    account: widget.account,
                    path: item.filePath,
                  ),
                ),
              ),
              if (user != null) ...[
                Text(
                  user.actorDisplayName.isEmpty
                      ? user.actorId
                      : user.actorDisplayName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (date != null)
                  Text(
                    '${local.formatMediumDate(date)} · ${local.formatTimeOfDay(TimeOfDay.fromDateTime(date), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))}',
                  ),
              ] else if (sender?.isLoading == true)
                const LinearProgressIndicator()
              else
                Text(strings.stickerDetailsUnavailable),
              const SizedBox(height: 8),
              ListTile(
                key: const Key('save-overlay-sticker'),
                leading: const Icon(Icons.bookmark_add_outlined),
                title: Text(strings.stickerSave),
                onTap: busy ? null : () => _act(() => _save(item)),
              ),
              if (item.canEdit)
                ListTile(
                  key: const Key('edit-overlay-sticker'),
                  leading: const Icon(Icons.open_with),
                  title: Text(strings.stickerEditPlacement),
                  onTap: busy ? null : () => _act(() => _edit(item)),
                ),
              ListTile(
                key: const Key('hide-overlay-sticker'),
                leading: Icon(
                  hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                title: Text(
                  hidden
                      ? strings.stickerShowHidden
                      : strings.stickerHideOnDevice,
                ),
                onTap: busy
                    ? null
                    : () => _act(() async {
                        await ref
                            .read(stickerLibraryProvider)
                            .hidePlacement(
                              AccountId.parse(widget.room.accountId),
                              widget.room.roomToken,
                              item.messageId,
                              hide: !hidden,
                            );
                        return null;
                      }),
              ),
              if (feedback != null)
                Semantics(liveRegion: true, child: Text(feedback!)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(local.closeButtonLabel),
        ),
      ],
    );
  }
}
