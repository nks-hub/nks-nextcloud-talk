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
    if (!canReply ||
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
  }) async {
    final room = _key, generation = _textSendGeneration;
    final result = await editSticker(context, bytes, isSticker: isSticker);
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
    final preview = ref
        .read(
          stickerPlacementsProvider((
            accountId: room.accountId,
            roomToken: room.roomToken,
          )),
        )
        .preview(target.messageId);
    final sticker = await showDialog<Uint8List>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.stickerPlace),
        content: SizedBox(
          width: 370,
          height: 270,
          child: StickerLibraryPanel(
            account: AccountId.parse(room.accountId),
            library: library,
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
    final snapshot = await preview;
    if (!mounted || !_sameStickerRoom(room, generation)) return;
    final position = await chooseStickerPosition(
      context,
      preview: snapshot,
      target: target.displayText,
      bytes: sticker,
    );
    if (position != null && _sameStickerRoom(room, generation)) {
      await _uploadSticker(
        sticker,
        target: target.messageId,
        position: position,
      );
    }
  }

  Future<void> _sendSticker(Uint8List bytes) => _uploadSticker(bytes);

  Future<void> _uploadSticker(
    Uint8List bytes, {
    int? target,
    StickerPosition? position,
  }) async {
    if (_stickerSubmitting || _isReadOnlyNow()) return;
    final room = _key,
        generation = _textSendGeneration,
        thread = _currentThreadContext;
    if (room.threadId != null && thread == null) return;
    final composerReply = target == null ? _replyTo : null;
    final reply = target ?? composerReply?.messageId ?? thread?.replyTo;
    final metadata = AttachmentMetadata(
      kind: AttachmentMessageKind.file,
      replyTo: reply,
      threadId: reply == null ? thread?.networkThreadId : null,
      silent: _silentSend,
    );
    final strings = AppLocalizations.of(context);
    _stickerSubmitting = true;
    if (_emojiPickerOpen) _closeEmojiPicker();
    try {
      final deps = await ref.read(
        chatAttachmentDependenciesProvider(room).future,
      );
      if (!_sameStickerRoom(room, generation) || _isReadOnlyNow()) return;
      final source = await deps.source.copyFromStream(
        stream: Stream.value(bytes),
        mimeType: 'image/png',
        displayName: 'owntalk-sticker-${const Uuid().v4()}.png',
        expectedByteLength: bytes.length,
      );
      try {
        if (!_sameStickerRoom(room, generation) || _isReadOnlyNow()) {
          await deps.source.discard(source.handle);
          return;
        }
        final request = await deps.resolver.resolve(
          accountId: AccountId.parse(room.accountId),
          roomToken: ConversationToken.parse(
            room.roomToken,
            path: r'$.roomToken',
          ),
          source: source,
          metadata: metadata,
        );
        if (!_sameStickerRoom(room, generation) || _isReadOnlyNow()) {
          await deps.source.discard(source.handle);
          return;
        }
        if (position != null && target != null) {
          await ref
              .read(stickerPlacementDeliveryProvider)
              .enqueue(deps.service, request, position);
        } else {
          await deps.service.enqueue(request);
        }
      } catch (_) {
        await deps.source.discard(source.handle);
        rethrow;
      }
      if (mounted && _sameStickerRoom(room, generation)) {
        if (composerReply != null && identical(_replyTo, composerReply)) {
          _cancelComposerReply();
        }
        _nudgeLiveSync();
      }
    } catch (_) {
      if (mounted && _sameStickerRoom(room, generation)) {
        _showLocationSnackBar(strings.stickerSendFailed);
      }
    } finally {
      _stickerSubmitting = false;
    }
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
      await service.featureRequest(
        accountId: room.accountId,
        feature: stickerPlacementFeature,
        path: ['room', room.roomToken, 'sticker', '${source.messageId}'],
        method: 'PUT',
        values: {'targetId': parent.messageId, ...pos.toJson()},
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
      await ref
          .read(ownTalkExtensionsServiceProvider)
          .featureRequest(
            accountId: room.accountId,
            feature: stickerPlacementFeature,
            path: ['room', room.roomToken, 'sticker', '$source'],
            method: 'DELETE',
            query: {'targetId': '$target'},
          );
      if (mounted && _sameStickerRoom(room, generation)) _refreshStickers();
    } catch (_) {
      if (mounted && _sameStickerRoom(room, generation)) {
        _showLocationSnackBar(strings.stickerPlacementFailed);
      }
    }
  }
}
