part of 'chat_message_content.dart';

ChatGalleryImage? chatGalleryImage(StoredAccount account, ChatMessage message) {
  if (message.deleted ||
      message.messageType != 'comment' ||
      message.systemMessage.isNotEmpty) {
    return null;
  }
  final files = message.messageParameters.values.where((p) => p.type == 'file');
  if (files.length != 1 || stickerFileName(files.single) != null) return null;
  return _galleryFile(account, files.single, message);
}

List<ChatGalleryImage> sharedPhotosInMessage(
  StoredAccount account,
  ChatMessage message,
) {
  if (message.deleted ||
      message.messageType != 'comment' ||
      message.systemMessage.isNotEmpty) {
    return const [];
  }
  return [
    for (final file in message.messageParameters.values)
      if (file.type == 'file')
        ?_galleryFile(account, file, message, originalOnlyAllowed: true),
  ];
}

ChatGalleryImage? _galleryFile(
  StoredAccount account,
  ChatRichObjectParameter file,
  ChatMessage message, {
  bool originalOnlyAllowed = false,
}) {
  final sticker = stickerFileName(file);
  final mime = sticker == null ? _mimeType(file) : 'image/png';
  final preview = _previewUri(account, file, mime);
  final original = _davAttachment(account, file)?.uri;
  if (original == null ||
      mime == null ||
      !mime.startsWith('image/') ||
      (preview == null && !originalOnlyAllowed)) {
    return null;
  }
  return ChatGalleryImage(
    previewUri: preview == null ? original : _fullScreenPreviewUri(preview),
    smallerPreviewUri: preview,
    originalUri: original,
    contentType: mime,
    name: sticker ?? file.name ?? '',
    noteTarget: _photoNoteTarget(
      message.roomToken.value,
      message.messageId,
      file,
    ),
  );
}

/// The photo behind [file] as its notes need it, when it is a picture with a
/// preview whose original can be opened.
NotedPhoto? notedPhoto(
  WidgetRef ref,
  StoredAccount account,
  String token,
  int messageId,
  ChatRichObjectParameter file,
) {
  final mime = _mimeType(file);
  final uri = _davAttachment(account, file)?.uri;
  final target = _photoNoteTarget(token, messageId, file);
  if (mime == null ||
      uri == null ||
      target == null ||
      _previewUri(account, file, mime) == null) {
    return null;
  }
  return (
    account: account,
    target: target,
    repository: ref.read(chatMediaRepositoryProvider),
    uri: uri,
    contentType: mime,
    name: file.name ?? '',
  );
}

PhotoNoteTarget? _photoNoteTarget(
  String token,
  int messageId,
  ChatRichObjectParameter file,
) {
  final id = int.tryParse(file.id ?? '');
  return id == null || id < 1 || messageId < 1
      ? null
      : (room: token, message: messageId, file: id);
}

ChatRichObjectParameter _fileOf(ChatMessage message) =>
    message.messageParameters.values.singleWhere((p) => p.type == 'file');

final class ChatPhotoAlbumContent extends ConsumerWidget {
  const ChatPhotoAlbumContent({
    super.key,
    required this.account,
    required this.messages,
    required this.foregroundColor,
    required this.onMessageActions,
    required this.onReactionTap,
    this.onOpenParent,
    this.showReplyPreview = true,
  });

  final StoredAccount account;
  final List<ChatMessage> messages;
  final Color foregroundColor;
  final ValueChanged<ChatMessage> onMessageActions;
  final void Function(ChatMessage, String) onReactionTap;
  final ValueChanged<int>? onOpenParent;
  final bool showReplyPreview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = [...this.messages]
      ..sort(
        (a, b) => ChatPhotoAlbumReference.tryParse(a.referenceId)!.index
            .compareTo(ChatPhotoAlbumReference.tryParse(b.referenceId)!.index),
      );
    final images = messages.map((m) => chatGalleryImage(account, m)!).toList();
    final visibleCount = math.min(4, messages.length);
    Widget photoSurface(int index, Widget photo) {
      final message = messages[index];
      return StickerBubbleSurface(
        account: account,
        room: message.roomToken.value,
        target: message.messageId,
        overlayRestoreButton: true,
        child: photo,
      );
    }

    void open(int index) {
      final navigator = Navigator.of(context);
      final opener = ref.read(appSettingsOpenerProvider);
      unawaited(
        showAuthenticatedImageGallery(
          context,
          account: account,
          images: images,
          initialIndex: index,
          repository: ref.read(chatMediaRepositoryProvider),
          photoSurface: photoSurface,
          openAppSettings: opener.open,
          onImageActions: (index) {
            if (!context.mounted) {
              navigator.pop();
              return;
            }
            if (index >= visibleCount &&
                (ref
                            .read(stickerPlacementSupportProvider(account.id))
                            .valueOrNull ==
                        true ||
                    ref
                            .read(stickerLayerSupportProvider(account.id))
                            .valueOrNull ==
                        true)) {
              final photo = messages[index];
              ref
                  .read(
                    stickerPlacementsProvider((
                      accountId: account.id,
                      roomToken: photo.roomToken.value,
                    )),
                  )
                  .retainGalleryPreview(photo.messageId);
            }
            navigator.pop();
            onMessageActions(messages[index]);
          },
          onOpenFile: (index) {
            final message = messages[index];
            final open = _attachmentOpenFile(
              context,
              ref,
              account: account,
              parameter: _fileOf(message),
              roomToken: message.roomToken.value,
              messageId: message.messageId,
              index: 0,
            );
            if (open != null) unawaited(open());
          },
          onForward: (index) =>
              _forwardFileAction(context, _fileOf(messages[index]))?.call(),
        ),
      );
    }

    return SizedBox(
      width: 360,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ChatMessageContent(
            account: account,
            message: messages.first,
            fallbackText: '',
            foregroundColor: foregroundColor,
            showReplyPreview: showReplyPreview,
            showAttachments: false,
            onOpenParent: onOpenParent,
            onReactionTap: (emoji) => onReactionTap(messages.first, emoji),
          ),
          const SizedBox(height: 4),
          GridView.builder(
            key: Key('chat-photo-album-${messages.first.messageId}'),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: visibleCount,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 4,
              mainAxisSpacing: 4,
            ),
            itemBuilder: (context, index) {
              final message = messages[index];
              final parameter = _fileOf(message);
              return GestureDetector(
                onLongPress: () => onMessageActions(message),
                onSecondaryTap: () => onMessageActions(message),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    photoSurface(
                      index,
                      _ChatAttachment(
                        account: account,
                        parameter: parameter,
                        roomToken: message.roomToken.value,
                        messageId: message.messageId,
                        index: 0,
                        compact: true,
                        onOpenImage: () => open(index),
                      ),
                    ),
                    if (notedPhoto(
                          ref,
                          account,
                          message.roomToken.value,
                          message.messageId,
                          parameter,
                        )
                        case final photo?)
                      PositionedDirectional(
                        start: 6,
                        top: 6,
                        child: PhotoNotesBadge(photo: photo, compact: true),
                      ),
                    if (index == visibleCount - 1 &&
                        messages.length > visibleCount)
                      PositionedDirectional(
                        end: 6,
                        bottom: 6,
                        child: Material(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            onTap: () => open(index),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              child: Text(
                                '+${messages.length - visibleCount}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          for (final message in messages.skip(1))
            if (message.reactions.isNotEmpty ||
                message.message.trim() !=
                    '{${message.messageParameters.entries.singleWhere((e) => e.value.type == 'file').key}}')
              ChatMessageContent(
                account: account,
                message: message,
                fallbackText: '',
                foregroundColor: foregroundColor,
                showReplyPreview: false,
                showAttachments: false,
                onReactionTap: (emoji) => onReactionTap(message, emoji),
              ),
        ],
      ),
    );
  }
}
