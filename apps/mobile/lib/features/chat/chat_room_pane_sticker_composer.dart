part of 'chat_room_pane.dart';

extension _ChatRoomStickerComposer on _ChatRoomPaneState {
  /// Dragging a selection out of a message is what every other desktop chat
  /// client does; on touch the same gesture opens the message actions, so it
  /// stays off there. One region above the whole timeline, not one inside
  /// each bubble: a region nested under the bubble sits deeper in the gesture
  /// arena and beats the bubble's long press, which kills the actions sheet.
  Widget _pointerSelectable(Widget timeline) {
    return switch (defaultTargetPlatform) {
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux => ChatContextMenuArea(
        collector: _contextMenu,
        forwardFile: (path) => unawaited(_forwardMessage('', filePath: path)),
        child: SelectionArea(
          // The message's own right-click menu offers the selection; the
          // region's toolbar would open a second menu on top of it.
          contextMenuBuilder: (_, _) => const SizedBox.shrink(),
          onSelectionChanged: (content) => _selectedText = content?.plainText,
          child: timeline,
        ),
      ),
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.fuchsia => timeline,
    };
  }

  Widget _stickerTimeline(bool canUse, Widget timeline) {
    final room = _key, generation = _textSendGeneration;
    return StickerConversationActions(
      onUse: canUse
          ? (bytes) {
              if (_sameStickerRoom(room, generation)) {
                unawaited(_selectComposerSticker(bytes));
              }
            }
          : null,
      child: _pointerSelectable(timeline),
    );
  }

  Future<void> _selectComposerSticker(Uint8List bytes) async {
    if (_sending || _stickerSubmitting || _isReadOnlyNow()) return;
    final room = _key, generation = _textSendGeneration;
    final reply = _replyTo;
    if (room.threadId != null && _currentThreadContext == null) return;
    _closeEmojiPicker();
    if (reply != null && _canAttachSticker(room)) {
      await _placeComposerReplySticker(bytes, reply, room, generation);
      return;
    }
    _update(() => _pendingSticker = bytes);
  }

  Future<void> _placeComposerReplySticker(
    Uint8List bytes,
    CachedChatMessage reply,
    ChatRoomProviderKey room,
    int generation,
  ) async {
    if (reply.messageId <= 0 ||
        reply.deleted ||
        reply.systemMessage.isNotEmpty) {
      return;
    }
    final size = ref
        .read(
          stickerPlacementsProvider((
            accountId: room.accountId,
            roomToken: room.roomToken,
          )),
        )
        .targetSize(reply.messageId);
    await _previewStickerLayer(
      bytes,
      room: room,
      generation: generation,
      target: reply.messageId,
      label: reply.displayText,
      position: StickerPosition.forTarget(size).change(x: .86, y: .14),
      onPlaced: () {
        if (identical(_pendingSticker, bytes)) {
          _update(() => _pendingSticker = null);
        }
        if (identical(_replyTo, reply) &&
            _composer.text.isEmpty &&
            _pendingSticker == null &&
            !_mediaComposerController.hasPreparedAttachment) {
          _cancelComposerReply();
        }
      },
    );
  }

  Widget _stickerPreview(Uint8List bytes, {required bool captionSupported}) {
    final strings = AppLocalizations.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StickerImage.memory(
              bytes,
              key: const Key('composer-sticker-preview'),
              width: 64,
              height: 64,
              fit: BoxFit.contain,
              semanticLabel: strings.stickerComposePreview,
            ),
            IconButton(
              key: const Key('remove-composer-sticker'),
              tooltip: strings.stickerRemoveFromMessage,
              icon: const Icon(Icons.close),
              onPressed: _stickerSubmitting
                  ? null
                  : () => _update(() => _pendingSticker = null),
            ),
            if (!captionSupported)
              Flexible(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _composer,
                  builder: (context, value, _) => value.text.trim().isEmpty
                      ? const SizedBox.shrink()
                      : Text(
                          strings.stickerCaptionUnsupported,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _composerSendButton(
    AppLocalizations strings, {
    required bool canSendSilently,
    required bool canSchedule,
  }) {
    final busy = _sending || _stickerSubmitting;
    return SizedBox.square(
      dimension: 48,
      child: Stack(
        fit: StackFit.expand,
        children: [
          IconButton(
            key: const Key('send-message'),
            onPressed: busy ? null : _send,
            tooltip: strings.sendMessage,
            // A plain arrow in the theme colour, like the other actions in the
            // row; the filled disc is gone.
            color: Theme.of(context).colorScheme.primary,
            icon: busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send_rounded),
          ),
          MouseRegion(
            // The overlay takes every pointer, so the button underneath never
            // sees a hover; the cursor and the tooltip are given back here.
            cursor: busy ? SystemMouseCursors.basic : SystemMouseCursors.click,
            child: Tooltip(
              message: strings.sendMessage,
              excludeFromSemantics: true,
              triggerMode: TooltipTriggerMode.manual,
              child: GestureDetector(
                key: const Key('send-message-gesture'),
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: busy ? null : _send,
                onLongPress: busy
                    ? null
                    : () => unawaited(
                        _openSendOptions(
                          canSendSilently: canSendSilently,
                          canSchedule: canSchedule,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _uploadSticker(Uint8List bytes) async {
    if (_stickerSubmitting || _isReadOnlyNow()) return;
    final room = _key,
        generation = _textSendGeneration,
        thread = _currentThreadContext;
    if (room.threadId != null && thread == null) return;
    final composerReply = _replyTo;
    final reply = composerReply?.messageId ?? thread?.replyTo;
    final text = _composer.text.trim();
    final strings = AppLocalizations.of(context);
    if (composerReply != null && _canAttachSticker(room)) {
      await _placeComposerReplySticker(bytes, composerReply, room, generation);
      return;
    }
    _update(() => _stickerSubmitting = true);
    if (_emojiPickerOpen) _closeEmojiPicker();
    try {
      if (composerReply != null) {
        final layers = ref.read(stickerLayerSupportProvider(room.accountId));
        if (layers.asData?.value != false) {
          _showLocationSnackBar(
            layers.isLoading
                ? strings.mediaCapabilityChecking
                : strings.stickerPlacementFailed,
          );
          return;
        }
        final sendReply = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            content: Text(strings.stickerSeparateReplyHint),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(strings.cancel),
              ),
              FilledButton(
                key: const Key('confirm-separate-sticker-reply'),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(strings.stickerSendAsReply),
              ),
            ],
          ),
        );
        if (sendReply != true ||
            !_sameStickerRoom(room, generation) ||
            !identical(_replyTo, composerReply) ||
            !identical(_pendingSticker, bytes) ||
            _isReadOnlyNow() ||
            _canAttachSticker(room)) {
          return;
        }
      }
      final deps = await ref.read(
        chatAttachmentDependenciesProvider(room).future,
      );
      if (!_sameStickerRoom(room, generation) || _isReadOnlyNow()) return;
      final caption = deps.profile.caption && text.isNotEmpty ? text : null;
      final metadata = AttachmentMetadata(
        caption: caption,
        kind: AttachmentMessageKind.file,
        replyTo: reply,
        threadId: reply == null ? thread?.networkThreadId : null,
        silent: _silentSend,
      );
      if (!deps.profile.supports(metadata)) {
        _showLocationSnackBar(strings.mediaCapabilityUnavailable);
        return;
      }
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
        await deps.service.enqueue(request);
      } catch (_) {
        await deps.source.discard(source.handle);
        rethrow;
      }
      if (mounted && _sameStickerRoom(room, generation)) {
        if (identical(_pendingSticker, bytes)) {
          _update(() => _pendingSticker = null);
          if (caption != null) _clearConsumedCaption(room, caption);
        }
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
      if (_sameStickerRoom(room, generation)) {
        _update(() => _stickerSubmitting = false);
      }
    }
  }
}
