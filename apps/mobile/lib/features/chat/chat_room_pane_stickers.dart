part of 'chat_room_pane.dart';

extension _ChatRoomStickers on _ChatRoomPaneState {
  bool _sameStickerRoom(ChatRoomProviderKey room, int generation) =>
      _hasActiveElement && room == _key && generation == _textSendGeneration;

  Iterable<ChatContextMenuEntry> _stickerActions(
    CachedChatMessage message,
    ChatMessage? parsed,
  ) sync* {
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
    if (_isReadOnlyNow()) return;
    if (_canAttachSticker(_key)) {
      yield ChatContextMenuEntry(
        key: const Key('place-sticker-on-message'),
        icon: Icons.add_reaction_outlined,
        label: strings.stickerPlace,
        onSelected: () => unawaited(_placeSticker(message)),
      );
    }
    final parent = parsed?.parent;
    if (sticker &&
        parent is ChatFullParent &&
        ref
                .read(stickerPlacementSupportProvider(widget.account.id))
                .valueOrNull ==
            true &&
        ref
            .read(
              stickerPlacementsProvider((
                accountId: _key.accountId,
                roomToken: _key.roomToken,
              )),
            )
            .forTarget(parent.messageId)
            .any(
              (item) => item.messageId == message.messageId && item.canEdit,
            )) {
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

  Future<void> _createSticker() async {
    final room = _key, generation = _textSendGeneration;
    final strings = AppLocalizations.of(context);
    final source = await chooseStickerSource(context);
    if (source == null || !_sameStickerRoom(room, generation)) return;
    try {
      final picked = await ref.read(stickerInputPickerProvider)(source);
      if (picked == null || !_sameStickerRoom(room, generation)) return;
      if (source == StickerInputSource.file) {
        final png = await importSticker(picked.photo);
        if (_sameStickerRoom(room, generation)) await _storeSticker(png);
      } else {
        await _editAndSaveSticker(
          picked.photo,
          isSticker: false,
          motion: picked.motion,
        );
      }
    } catch (error) {
      if (!_sameStickerRoom(room, generation)) return;
      final message = switch (error) {
        ImageAttachmentPickerException(
          code: ImageAttachmentPickerError.cameraPermissionDenied,
        ) =>
          strings.attachmentCameraDenied,
        ImageAttachmentPickerException(
          code: ImageAttachmentPickerError.cameraUnavailable,
        ) =>
          strings.attachmentCameraUnavailable,
        ImageAttachmentPickerException(
          code: ImageAttachmentPickerError.galleryPermissionDenied,
        ) =>
          strings.attachmentGalleryDenied,
        ImageAttachmentPickerException(
          code: ImageAttachmentPickerError.galleryUnavailable,
        ) =>
          strings.attachmentGalleryUnavailable,
        _ =>
          source == StickerInputSource.file
              ? strings.stickerImportError
              : strings.stickerImageError,
      };
      _showLocationSnackBar(message);
    }
  }

  Future<Uint8List?> _originalStickerImage(
    ChatMessage msg, {
    required int limit,
  }) async {
    final image = sharedPhotosInMessage(widget.account, msg).singleOrNull;
    if (image == null) return null;
    if (isStickerFile(image.name, image.contentType)) {
      return ref.read(
        stickerFileProvider((
          account: widget.account,
          uri: image.originalUri,
        )).future,
      );
    }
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
            onCreate: _createSticker,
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
    await _previewStickerLayer(
      sticker,
      room: room,
      generation: generation,
      target: target.messageId,
      label: target.displayText,
      position: StickerPosition.forTarget(targetSize).change(x: .86, y: .14),
    );
  }

  Future<bool> _previewStickerLayer(
    Uint8List bytes, {
    required ChatRoomProviderKey room,
    required int generation,
    required int target,
    required String label,
    required StickerPosition position,
    VoidCallback? onPlaced,
  }) async {
    if (!_sameStickerRoom(room, generation) ||
        _stickerSubmitting ||
        _sending ||
        !_canAttachSticker(room)) {
      return false;
    }
    _update(() => _stickerSubmitting = true);
    StickerPosition? chosen;
    try {
      final placements = ref.read(
        stickerPlacementsProvider((
          accountId: room.accountId,
          roomToken: room.roomToken,
        )),
      );
      final preview = await placements.preview(target, includeLayers: true);
      if (!mounted ||
          !_sameStickerRoom(room, generation) ||
          !_canAttachSticker(room)) {
        return false;
      }
      chosen = await chooseStickerPosition(
        context,
        target: label,
        bytes: bytes,
        initial: position,
        preview: preview,
      );
    } finally {
      if (_sameStickerRoom(room, generation)) {
        _update(() => _stickerSubmitting = false);
      }
    }
    if (chosen == null || !_sameStickerRoom(room, generation)) return false;
    return _attachStickerLayer(
      bytes,
      room: room,
      generation: generation,
      target: target,
      id: const Uuid().v4(),
      position: chosen,
      onPlaced: onPlaced,
    );
  }

  bool _canAttachSticker(ChatRoomProviderKey room) =>
      !_isReadOnlyNow() &&
      (room.threadId == null || _currentThreadContext != null) &&
      ref.read(stickerLayerSupportProvider(room.accountId)).valueOrNull == true;

  Future<bool> _attachStickerLayer(
    Uint8List bytes, {
    required ChatRoomProviderKey room,
    required int generation,
    required String id,
    required int target,
    required StickerPosition position,
    VoidCallback? onPlaced,
  }) async {
    if (!_sameStickerRoom(room, generation) ||
        _stickerSubmitting ||
        _sending ||
        target <= 0 ||
        !_canAttachSticker(room)) {
      return false;
    }
    final strings = AppLocalizations.of(context);
    final key = (accountId: room.accountId, roomToken: room.roomToken);
    _update(() => _stickerSubmitting = true);
    if (_emojiPickerOpen) _closeEmojiPicker();
    try {
      final item = await createStickerLayer(
        ref.read(ownTalkExtensionsServiceProvider),
        room: key,
        target: target,
        id: id,
        bytes: bytes,
        position: position,
      );
      if (_sameStickerRoom(room, generation)) {
        ref.read(stickerPlacementsProvider(key)).confirmed(item);
        onPlaced?.call();
      }
      return true;
    } catch (error) {
      if (_sameStickerRoom(room, generation)) {
        _showLocationSnackBar(
          strings.stickerPlacementFailed,
          action: canRetryStickerLayer(error)
              ? SnackBarAction(
                  label: strings.retry,
                  onPressed: () => unawaited(
                    _attachStickerLayer(
                      bytes,
                      room: room,
                      generation: generation,
                      id: id,
                      target: target,
                      position: position,
                      onPlaced: onPlaced,
                    ),
                  ),
                )
              : null,
        );
      }
      return false;
    } finally {
      if (_sameStickerRoom(room, generation)) {
        _update(() => _stickerSubmitting = false);
      }
    }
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
        _canAttachSticker(room);
    return (
      accepts: (target) =>
          enabled() &&
          identical(target.findAncestorStateOfType<_ChatRoomPaneState>(), this),
      place: (read, target, position) async {
        if (!enabled()) return;
        try {
          final bytes = await read();
          if (mounted && enabled()) {
            await _previewStickerLayer(
              bytes,
              room: room,
              generation: generation,
              target: target,
              label: AppLocalizations.of(context).stickerPlace,
              position: position,
            );
          }
        } catch (_) {
          if (mounted && _sameStickerRoom(room, generation)) {
            _showLocationSnackBar(
              AppLocalizations.of(context).stickerPlacementFailed,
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
      if (own == null || own['canEdit'] != true) return;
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
        initial: StickerPosition.fromMap(own),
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
