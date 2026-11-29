part of 'chat_room_pane.dart';

extension _ChatRoomStickerComposer on _ChatRoomPaneState {
  void _selectComposerSticker(Uint8List bytes) {
    if (_stickerSubmitting || _isReadOnlyNow()) return;
    _update(() => _pendingSticker = bytes);
    _closeEmojiPicker();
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
    final text = target == null ? _composer.text.trim() : '';
    final strings = AppLocalizations.of(context);
    _update(() => _stickerSubmitting = true);
    if (_emojiPickerOpen) _closeEmojiPicker();
    try {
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
        if (target == null && identical(_pendingSticker, bytes)) {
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
