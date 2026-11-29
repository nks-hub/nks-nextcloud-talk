part of 'sticker_surface.dart';

final _hiddenStickerIds = FutureProvider.autoDispose
    .family<Set<Object>, StickerRoom>((ref, room) {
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

Future<void> writeStickerLayerOrPlacement(
  OwnTalkExtensionsService service, {
  required StickerRoom room,
  required PlacedSticker item,
  StickerPosition? position,
}) async {
  final layer = item.layerId;
  if (layer == null) {
    return writeStickerPlacement(
      service,
      room: room,
      messageId: item.messageId!,
      targetId: item.targetId,
      position: position,
    );
  }
  await service.featureRequest(
    accountId: room.accountId,
    feature: stickerLayerFeature,
    path: [
      'room',
      room.roomToken,
      'sticker-layers',
      item.targetId.toString(),
      layer,
      if (position != null) 'position',
    ],
    method: position == null ? 'DELETE' : 'PUT',
    values: position?.toJson(),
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
          true &&
      ref.read(stickerLayerSupportProvider(account.id)).valueOrNull != true) {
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
  Object? selected,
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
  final Object? selected;
  @override
  ConsumerState<_StickerDetails> createState() => _StickerDetailsState();
}

class _StickerDetailsState extends ConsumerState<_StickerDetails> {
  late Object? selected =
      widget.selected ?? widget.data.forTarget(widget.target).lastOrNull?.id;
  bool busy = false;
  String? feedback;

  @override
  void initState() {
    super.initState();
    widget.data.addListener(_updated);
  }

  void _updated() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.data.removeListener(_updated);
    super.dispose();
  }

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

  Future<Uint8List> _bytes(PlacedSticker item) => ref.read(
    placedStickerBytesProvider((
      account: widget.account,
      room: widget.room,
      item: item,
    )).future,
  );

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
      await writeStickerLayerOrPlacement(
        ref.read(ownTalkExtensionsServiceProvider),
        room: widget.room,
        item: item,
        position: position,
      );
    } catch (_) {
      return strings.stickerPlacementFailed;
    }
    placements.moved(item, position);
    if (mounted) Navigator.of(context).pop();
    return null;
  }

  Future<String?> _remove(PlacedSticker item) async {
    final service = ref.read(ownTalkExtensionsServiceProvider);
    final placements = widget.data;
    final strings = AppLocalizations.of(context);
    try {
      await writeStickerLayerOrPlacement(
        service,
        room: widget.room,
        item: item,
      );
    } catch (_) {
      placements.refresh();
      return strings.stickerRemoveFailed;
    }
    if (mounted) Navigator.of(context).pop();
    placements.removed(item);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final items = widget.data.forTarget(widget.target).reversed.toList();
    final item = selected == null
        ? items.firstOrNull
        : items.where((i) => i.id == selected).firstOrNull;
    final muted =
        ref.watch(_hiddenStickerIds(widget.room)).valueOrNull ??
        const <Object>{};
    final hidden = item != null && muted.contains(item.id);
    final sender = item?.messageId == null
        ? null
        : ref.watch(
            _stickerAttribution((
              room: widget.room,
              source: item!.messageId!,
              target: item.targetId,
            )),
          );
    final user = sender?.valueOrNull;
    final local = MaterialLocalizations.of(context);
    final author = item?.authorId;
    String? senderName;
    if (author != null) {
      final names = ref
          .watch(callParticipantNamesProvider(widget.room))
          .valueOrNull;
      senderName = names?['actor:users:$author'] ?? author;
    } else if (user != null) {
      senderName = user.actorDisplayName.isEmpty
          ? user.actorId
          : user.actorDisplayName;
    }
    final timestamp = item?.createdAt ?? user?.timestamp ?? 0;
    final date = timestamp <= 0
        ? null
        : DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    return AlertDialog(
      title: Text(strings.stickerDetails),
      scrollable: true,
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (items.length > 1 || (item == null && items.isNotEmpty))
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
                              selected = items[n].id;
                              feedback = null;
                            }),
                      icon: SizedBox.square(
                        dimension: 32,
                        child: _StickerImage(
                          account: widget.account,
                          room: widget.room,
                          item: items[n],
                        ),
                      ),
                    ),
                ],
              ),
            if (item == null)
              Semantics(liveRegion: true, child: Text(strings.stickerLayerGone))
            else ...[
              Padding(
                padding: const EdgeInsets.all(12),
                child: SizedBox.square(
                  dimension: 80,
                  child: _StickerImage(
                    account: widget.account,
                    room: widget.room,
                    item: item,
                  ),
                ),
              ),
              if (senderName != null) ...[
                Text(
                  senderName,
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
                              item.id,
                              hide: !hidden,
                            );
                        return null;
                      }),
              ),
              if (item.canEdit && item.layerId != null)
                ListTile(
                  key: const Key('remove-overlay-sticker'),
                  leading: const Icon(Icons.layers_clear_outlined),
                  title: Text(strings.stickerRemovePlacement),
                  onTap: busy ? null : () => _act(() => _remove(item)),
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
