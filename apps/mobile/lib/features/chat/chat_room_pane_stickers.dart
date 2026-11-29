part of 'chat_room_pane.dart';

extension _ChatRoomStickers on _ChatRoomPaneState {
  bool _sameStickerRoom(ChatRoomProviderKey room, int generation) =>
      _hasActiveElement && room == _key && generation == _textSendGeneration;

  Iterable<ChatContextMenuEntry> _stickerActions(
    CachedChatMessage message,
    ChatMessage? parsed, {
    required bool canReply,
  }) sync* {
    if (message.deleted ||
        message.messageId <= 0 ||
        message.systemMessage.isNotEmpty) {
      return;
    }
    final strings = AppLocalizations.of(context);
    yield* placedStickerDetailsAction(
      context,
      ref,
      widget.account,
      _key.roomToken,
      message.messageId,
    );
    final image = parsed == null
        ? null
        : sharedPhotosInMessage(widget.account, parsed).singleOrNull;
    final sticker =
        image != null && isStickerFile(image.name, image.contentType);
    if (image != null) {
      yield ChatContextMenuEntry(
        key: Key(
          sticker ? 'save-received-sticker' : 'create-sticker-from-message',
        ),
        icon: sticker ? Icons.bookmark_add_outlined : Icons.content_cut,
        label: sticker ? strings.stickerSave : strings.stickerEditorTitle,
        onSelected: () => unawaited(_useMessageImage(parsed!, save: sticker)),
      );
      if (sticker) {
        yield ChatContextMenuEntry(
          key: const Key('remix-received-sticker'),
          icon: Icons.edit_outlined,
          label: strings.stickerMakeVariant,
          onSelected: () =>
              unawaited(_useMessageImage(parsed!, isSticker: true)),
        );
      }
    }
    final canAttachInThread =
        _currentThreadContext != null &&
        !_isReadOnlyNow() &&
        ref.read(chatMessageActionsProfileProvider(_key)).valueOrNull?.reply ==
            true;
    if ((!canReply && !canAttachInThread) ||
        ref
                .read(stickerPlacementSupportProvider(widget.account.id))
                .valueOrNull !=
            true) {
      return;
    }
    yield ChatContextMenuEntry(
      key: const Key('place-sticker-on-message'),
      icon: Icons.add_reaction_outlined,
      label: strings.stickerPlace,
      onSelected: () => unawaited(_placeSticker(message)),
    );
    final parent = parsed?.parent;
    if (sticker &&
        parent is ChatFullParent &&
        message.actorType == 'users' &&
        message.actorId == widget.account.loginName) {
      yield ChatContextMenuEntry(
        key: const Key('change-sticker-placement'),
        icon: Icons.open_with,
        label: strings.stickerEditPlacement,
        onSelected: () =>
            unawaited(_editPlacedSticker(parsed!, parent.message)),
      );
      yield ChatContextMenuEntry(
        key: const Key('remove-sticker-placement'),
        icon: Icons.layers_clear_outlined,
        label: strings.stickerRemovePlacement,
        onSelected: () => unawaited(
          _removePlacedSticker(message.messageId, parent.messageId),
        ),
      );
    }
  }

  Future<void> _createStickerFromGallery() async {
    final room = _key, generation = _textSendGeneration;
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final picked = await pickStickerPhotoOnIos();
        if (picked != null && _sameStickerRoom(room, generation)) {
          await _editAndSaveSticker(
            picked.photo,
            isSticker: false,
            motion: picked.motion,
          );
        }
        return;
      }
      final selection = await const PlatformAttachmentSelectionBackend()
          .selectImage(AttachmentPickerSource.gallery);
      if (selection == null || !_sameStickerRoom(room, generation)) return;
      const limit = 24 * 1024 * 1024;
      if (selection.byteLength < 1 || selection.byteLength > limit) {
        throw const FormatException();
      }
      final bytes = BytesBuilder(copy: false);
      await for (final chunk in selection.openRead()) {
        if (!mounted || !_sameStickerRoom(room, generation)) return;
        if (bytes.length + chunk.length > limit) throw const FormatException();
        bytes.add(chunk);
      }
      if (mounted && _sameStickerRoom(room, generation)) {
        await _editAndSaveSticker(bytes.takeBytes(), isSticker: false);
      }
    } catch (_) {
      if (mounted && _sameStickerRoom(room, generation)) {
        _showLocationSnackBar(AppLocalizations.of(context).stickerImageError);
      }
    }
  }

  Future<Uint8List?> _originalStickerImage(
    ChatMessage msg, {
    required int limit,
  }) async {
    final image = sharedPhotosInMessage(widget.account, msg).singleOrNull;
    if (image == null) return null;
    final file = await ref
        .read(chatMediaRepositoryProvider)
        .loadOriginalFile(
          account: widget.account,
          uri: image.originalUri,
          expectedContentType: image.contentType,
          maximumBytes: limit,
        );
    return file.body;
  }

  Future<void> _useMessageImage(
    ChatMessage msg, {
    bool save = false,
    bool isSticker = false,
  }) async {
    final room = _key, generation = _textSendGeneration;
    try {
      final bytes = await _originalStickerImage(
        msg,
        limit: save || isSticker
            ? StickerLibrary.maxItemBytes
            : 24 * 1024 * 1024,
      );
      if (bytes == null || !_sameStickerRoom(room, generation)) return;
      if (save) {
        await _storeSticker(bytes);
      } else {
        await _editAndSaveSticker(bytes, isSticker: isSticker);
      }
    } catch (_) {
      if (mounted && _sameStickerRoom(room, generation)) {
        _showLocationSnackBar(AppLocalizations.of(context).stickerImageError);
      }
    }
  }

  Future<void> _makeStickerVariant(Uint8List bytes) =>
      _editAndSaveSticker(bytes, isSticker: true);

  Future<void> _editAndSaveSticker(
    Uint8List bytes, {
    required bool isSticker,
    Future<Uint8List?>? motion,
  }) async {
    final room = _key, generation = _textSendGeneration;
    final result = await editSticker(
      context,
      bytes,
      isSticker: isSticker,
      motion: motion,
    );
    if (result != null && _sameStickerRoom(room, generation)) {
      await _storeSticker(result);
    }
  }

  Future<void> _storeSticker(Uint8List bytes) async {
    final room = _key, generation = _textSendGeneration;
    final strings = AppLocalizations.of(context);
    String result;
    try {
      await ref
          .read(stickerLibraryProvider)
          .save(AccountId.parse(room.accountId), bytes);
      result = strings.stickerSaved;
    } on StickerLibraryFull {
      result = strings.stickerLibraryFull;
    } catch (_) {
      result = strings.stickerLibraryFailed;
    }
    if (mounted && _sameStickerRoom(room, generation)) {
      _showLocationSnackBar(result);
    }
  }

  Future<void> _placeSticker(CachedChatMessage target) async {
    final room = _key, generation = _textSendGeneration;
    final strings = AppLocalizations.of(context);
    final library = ref.read(stickerLibraryProvider);
    final targetSize = ref
        .read(
          stickerPlacementsProvider((
            accountId: room.accountId,
            roomToken: room.roomToken,
          )),
        )
        .targetSize(target.messageId);
    final sticker = await showDialog<Uint8List>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.stickerPlace),
        content: SizedBox(
          width: 370,
          height: 270,
          child: StickerPackPicker(
            account: AccountId.parse(room.accountId),
            library: library,
            sync: ref.read(stickerLibrarySyncProvider),
            onSelected: (bytes) => Navigator.of(ctx).pop(bytes),
            onCreate: _createStickerFromGallery,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(strings.cancel),
          ),
        ],
      ),
    );
    if (!mounted || sticker == null || !_sameStickerRoom(room, generation)) {
      return;
    }
    if (ref.read(stickerPlacementSupportProvider(room.accountId)).valueOrNull !=
        true) {
      _showLocationSnackBar(strings.stickerPlacementFailed);
      return;
    }
    await _uploadSticker(
      sticker,
      target: target.messageId,
      position: StickerPosition.forTarget(targetSize).change(x: .86, y: .14),
    );
  }

  StickerDropHandler _stickerDropHandler(
    ChatRoomProviderKey room,
    int generation,
  ) {
    bool enabled() =>
        mounted &&
        _sameStickerRoom(room, generation) &&
        _emojiPickerOpen &&
        !_stickerSubmitting &&
        !_sending &&
        !_isReadOnlyNow() &&
        (room.threadId == null || _currentThreadContext != null) &&
        ref.read(chatMessageActionsProfileProvider(room)).valueOrNull?.reply ==
            true &&
        ref.read(stickerPlacementSupportProvider(room.accountId)).valueOrNull ==
            true;
    return (
      accepts: (target) =>
          enabled() &&
          identical(target.findAncestorStateOfType<_ChatRoomPaneState>(), this),
      place: (read, target, position) async {
        if (!enabled()) return;
        try {
          final bytes = await read();
          if (enabled()) {
            await _uploadSticker(bytes, target: target, position: position);
          }
        } catch (_) {
          if (mounted && _sameStickerRoom(room, generation)) {
            _showLocationSnackBar(
              AppLocalizations.of(context).stickerSendFailed,
            );
          }
        }
      },
    );
  }

  void _refreshStickers() {
    ref
        .read(
          stickerPlacementsProvider((
            accountId: _key.accountId,
            roomToken: _key.roomToken,
          )),
        )
        .refresh();
  }

  Future<void> _editPlacedSticker(
    ChatMessage source,
    ChatMessage parent,
  ) async {
    final room = _key,
        generation = _textSendGeneration,
        strings = AppLocalizations.of(context);
    final service = ref.read(ownTalkExtensionsServiceProvider);
    try {
      final bytes = await _originalStickerImage(
        source,
        limit: StickerLibrary.maxItemBytes,
      );
      if (bytes == null || !_sameStickerRoom(room, generation)) return;
      final result = await service.featureRequest(
        accountId: room.accountId,
        feature: stickerPlacementFeature,
        path: ['room', room.roomToken, 'stickers'],
        query: {'targetIds': '${parent.messageId}'},
      );
      if (!mounted || !_sameStickerRoom(room, generation)) return;
      final items = result['items'] as List;
      final own = items
          .whereType<Map<String, dynamic>>()
          .where((row) => row['messageId'] == source.messageId)
          .firstOrNull;
      final snapshot = await ref
          .read(
            stickerPlacementsProvider((
              accountId: room.accountId,
              roomToken: room.roomToken,
            )),
          )
          .preview(parent.messageId);
      if (!mounted || !_sameStickerRoom(room, generation)) return;
      final pos = await chooseStickerPosition(
        context,
        preview: snapshot,
        target: resolveChatMessagePlaceholders(
          parent.message,
          parent.messageParameters,
        ),
        bytes: bytes,
        initial: own == null ? null : StickerPosition.fromMap(own),
      );
      if (pos == null ||
          !_sameStickerRoom(room, generation) ||
          _isReadOnlyNow()) {
        return;
      }
      await writeStickerPlacement(
        service,
        room: (accountId: room.accountId, roomToken: room.roomToken),
        messageId: source.messageId,
        targetId: parent.messageId,
        position: pos,
      );
      if (mounted && _sameStickerRoom(room, generation)) _refreshStickers();
    } catch (_) {
      if (mounted && _sameStickerRoom(room, generation)) {
        _showLocationSnackBar(strings.stickerPlacementFailed);
      }
    }
  }

  Future<void> _removePlacedSticker(int source, int target) async {
    final room = _key,
        generation = _textSendGeneration,
        strings = AppLocalizations.of(context);
    try {
      await writeStickerPlacement(
        ref.read(ownTalkExtensionsServiceProvider),
        room: (accountId: room.accountId, roomToken: room.roomToken),
        messageId: source,
        targetId: target,
      );
      if (mounted && _sameStickerRoom(room, generation)) _refreshStickers();
    } catch (_) {
      if (mounted && _sameStickerRoom(room, generation)) {
        _showLocationSnackBar(strings.stickerPlacementFailed);
      }
    }
  }
}
