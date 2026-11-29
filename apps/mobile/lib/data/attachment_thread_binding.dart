import 'dart:convert';

import 'package:talk_protocol/talk_protocol.dart';

import 'app_database.dart';

final class AttachmentThreadBinding {
  const AttachmentThreadBinding._({
    required this.targetId,
    required this.isNamed,
    required this.title,
  });

  factory AttachmentThreadBinding.fromCachedTarget({
    required CachedChatMessage? target,
    required String accountId,
    required String roomToken,
    required AttachmentMetadata metadata,
  }) {
    final targetId = metadata.threadId ?? metadata.replyTo;
    if (target == null ||
        target.deleted ||
        target.accountId != accountId ||
        target.roomToken != roomToken ||
        targetId == null ||
        target.messageId != targetId) {
      throw StateError('Attachment thread binding is invalid');
    }

    final ChatMessage message;
    try {
      message = ChatMessage.fromJson(jsonDecode(target.rawJson));
    } on FormatException {
      throw StateError('Attachment thread binding is invalid');
    } on TalkProtocolException {
      throw StateError('Attachment thread binding is invalid');
    }
    if (message.deleted ||
        message.messageId != targetId ||
        message.roomToken.value != roomToken) {
      throw StateError('Attachment thread binding is invalid');
    }

    // A quoted child keeps its own message ID. Talk assigns the thread ID.
    final threadId = message.threadId;
    final isChild = threadId != null && threadId > 0 && threadId != targetId;
    if (isChild) {
      if (metadata.replyTo != targetId ||
          metadata.threadId != null ||
          target.threadId != threadId ||
          message.isThread == true) {
        throw StateError('Attachment reply target is invalid');
      }
    } else if (!_isRootThreadId(threadId, targetId) ||
        !_isRootThreadId(target.threadId, targetId)) {
      throw StateError('Attachment thread binding is invalid');
    }

    if (message.isThread == true) {
      final title = message.threadTitle?.trim();
      if (target.threadId != targetId ||
          message.threadId != targetId ||
          title == null ||
          title.isEmpty ||
          title.length > 200) {
        throw StateError('Attachment thread binding is invalid');
      }
      return AttachmentThreadBinding._(
        targetId: targetId,
        isNamed: true,
        title: title,
      );
    }
    return AttachmentThreadBinding._(
      targetId: targetId,
      isNamed: false,
      title: null,
    );
  }

  final int targetId;
  final bool isNamed;
  final String? title;

  AttachmentMetadata applyTo(AttachmentMetadata metadata) => AttachmentMetadata(
    kind: metadata.kind,
    caption: metadata.caption,
    photoAlbum: metadata.photoAlbum,
    replyTo: isNamed ? null : targetId,
    threadId: isNamed ? targetId : null,
    threadTitle: isNamed ? title : null,
    silent: metadata.silent,
  );

  bool matches(AttachmentMetadata metadata) =>
      metadata.replyTo == (isNamed ? null : targetId) &&
      metadata.threadId == (isNamed ? targetId : null) &&
      metadata.threadTitle == (isNamed ? title : null);
}

bool _isRootThreadId(int? threadId, int targetId) =>
    threadId == null || threadId == 0 || threadId == targetId;
