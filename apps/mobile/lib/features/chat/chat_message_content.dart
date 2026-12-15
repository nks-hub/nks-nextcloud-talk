import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:talk_protocol/talk_protocol.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app_providers.dart';
import '../../core/desktop_metrics.dart';
import '../../core/giphy_reference.dart';
import '../../data/app_database.dart';
import '../owntalk_extensions/checklist_widget.dart';
import '../../data/chat_media_repository.dart';
import '../../data/chat_media_cache.dart';
import 'references/reference_resolver.dart';
import '../../platform/media/voice_platform_adapters.dart';
import '../../platform/media/voice_transcription.dart';
import '../../l10n/generated/app_localizations.dart';
import 'chat_context_menu.dart';
import 'chat_wallpaper.dart';
import 'chat_selection.dart';
import 'emoji_only_message.dart';
import 'stickers/sticker_attachment.dart';
import 'stickers/sticker_surface.dart';
import 'voice_duration.dart';
import 'voice_waveform.dart';
import 'location_map.dart';
import 'poll_dialog.dart';
import 'composer/giphy.dart';
import 'media/authenticated_image_viewer.dart';
import 'media/authenticated_image_gallery.dart';
import 'media/photo_notes.dart'
    show NotedPhoto, PhotoNoteTarget, PhotoNotesBadge;
import 'media/chat_attachment_opener.dart';
import 'media/chat_attachment_exporter.dart';
import 'media/chat_image_copy_action.dart';
import 'media/chat_image_exporter.dart';
import 'media/image_clipboard.dart';
import 'media/text_attachment_viewer.dart';

part 'chat_message_attachment_content.dart';
part 'chat_attachment_actions.dart';
part 'chat_photo_album_content.dart';
part 'chat_message_image_content.dart';
part 'chat_message_voice_content.dart';
part 'chat_message_giphy_content.dart';
part 'chat_message_reference_content.dart';
part 'chat_message_rich_content.dart';
part 'chat_message_reaction_summary.dart';
part 'chat_location_preview.dart';

http.Client _createLocationTileClient(String accountId) => http.Client();

/// What a bubble derives from its message before any styling.
typedef _RenderedMessage = ({
  String serverUrl,
  ServerBase server,
  RichChatDocument document,
  ({List<Uri> references, bool hasOverflow}) giphy,
  List<Uri> references,
});

/// Kept per message instance: a bubble is rebuilt whenever the pane is, and
/// parsing the markdown again for an unchanged message was most of that
/// rebuild. Entries go with the message they belong to.
final _renderedMessages = Expando<_RenderedMessage>();
final _voiceCaptions = Expando<RichChatDocument>();
final _stickerCaptions = Expando<RichChatDocument>();

RichChatDocument _stickerCaption(
  ChatMessage message,
  _RenderedMessage rendered,
  Set<String> keys,
) {
  final document = rendered.document;
  final cached = _stickerCaptions[document];
  if (cached != null) return cached;
  var text = message.message.trimRight();
  // Talk appends file markers to captions. Leave literal markers in code alone.
  for (final node in document.nodes.toList().reversed) {
    if (node.children.isNotEmpty ||
        node.kind == RichChatSemanticKind.softBreak ||
        (node.kind == RichChatSemanticKind.text && node.text!.trim().isEmpty)) {
      continue;
    }
    final key = node.parameterKey;
    if (!keys.contains(key)) break;
    final marker = '{$key}';
    if (!text.endsWith(marker)) break;
    text = text.substring(0, text.length - marker.length).trimRight();
  }
  return _stickerCaptions[document] = text == message.message.trimRight()
      ? document
      : renderRichChatMessage(
          message: text,
          markdownEnabled: message.markdown == true,
          parameters: message.messageParameters,
          server: rendered.server,
        );
}

class _InlineStickerPictures extends InheritedWidget {
  const _InlineStickerPictures({required this.keys, required super.child});
  final Set<String> keys;
  @override
  bool updateShouldNotify(_InlineStickerPictures oldWidget) =>
      !setEquals(keys, oldWidget.keys);
}

RichChatDocument _desktopVoiceCaption(
  StoredAccount account,
  ChatMessage message,
  _RenderedMessage rendered,
  MapEntry<String, ChatRichObjectParameter> file,
) {
  final document = rendered.document;
  final text = message.message.trimRight();
  final marker = '{${file.key}}';
  if (!text.endsWith(marker) ||
      _objectLink(file.value) != null ||
      _mimeType(file.value)?.startsWith('audio/') != true ||
      _davAttachment(account, file.value) == null) {
    return document;
  }
  final cached = _voiceCaptions[document];
  if (cached != null) return cached;
  // A marker in a code block is part of the caption. A rich file marker is
  // already represented by the player. Linked markers keep their file menu.
  final last = document.nodes
      .where(
        (node) =>
            node.children.isEmpty && (node.text?.trim().isNotEmpty ?? true),
      )
      .lastOrNull;
  if (last?.parameterKey != file.key) return document;
  return _voiceCaptions[document] = renderRichChatMessage(
    message: text.substring(0, text.length - marker.length).trimRight(),
    markdownEnabled: message.markdown == true,
    parameters: message.messageParameters,
    server: rendered.server,
  );
}

_RenderedMessage _renderMessage(StoredAccount account, ChatMessage message) {
  final cached = _renderedMessages[message];
  if (cached != null && cached.serverUrl == account.serverUrl) {
    return cached;
  }
  final server = ServerBase.parse(account.serverUrl);
  final document = renderRichChatMessage(
    message: message.message,
    markdownEnabled:
        message.markdown == true || exactGiphyResource(message.message) != null,
    parameters: message.messageParameters,
    server: server,
  );
  return _renderedMessages[message] = (
    serverUrl: account.serverUrl,
    server: server,
    document: document,
    giphy: _giphyReferences(document),
    references: _messageReferences(message, document),
  );
}

bool hasOnlyStickerAttachments(StoredAccount account, ChatMessage message) {
  final files = message.messageParameters.values.where(
    (file) => file.type == 'file',
  );
  return files.isNotEmpty &&
      files.every(
        (file) =>
            stickerFileName(file) != null &&
            _davAttachment(account, file) != null,
      );
}

final class ChatMessageContent extends StatelessWidget {
  const ChatMessageContent({
    super.key,
    required this.account,
    required this.message,
    required this.fallbackText,
    required this.foregroundColor,
    this.showReplyPreview = true,
    this.showAttachments = true,
    this.onReactionTap,
    this.onOpenParent,
    this.locationTileClientFactory = _createLocationTileClient,
  });

  final StoredAccount account;
  final ChatMessage? message;
  final String fallbackText;
  final Color foregroundColor;
  final bool showReplyPreview;
  final bool showAttachments;

  /// Toggles the account's own reaction for the tapped emoji. `null` renders
  /// the existing reactions read-only (e.g. for a deleted message).
  final ValueChanged<String>? onReactionTap;

  /// Jumps to the quoted original, identified by its message id. `null`
  /// renders the reply preview as a plain, non-interactive quote.
  final ValueChanged<int>? onOpenParent;
  final LocationTileClientFactory locationTileClientFactory;

  @override
  Widget build(BuildContext context) {
    final parsed = message;
    if (parsed == null) {
      return Text(fallbackText, style: TextStyle(color: foregroundColor));
    }
    final rendered = _renderMessage(account, parsed);
    final attachments = parsed.messageParameters.entries
        .where((entry) => entry.value.type == 'file')
        .toList(growable: false);
    final desktopVoiceLayout = showAttachments && context.usesDesktopDensity;
    final stickerKeys = <String>{
      for (final attachment in attachments)
        if (showAttachments &&
            stickerFileName(attachment.value) != null &&
            _davAttachment(account, attachment.value) != null)
          attachment.key,
    };
    final stickerBody =
        stickerKeys.isNotEmpty && stickerKeys.length == attachments.length;
    final document = stickerKeys.isNotEmpty
        ? _stickerCaption(parsed, rendered, stickerKeys)
        : desktopVoiceLayout && attachments.length == 1
        ? _desktopVoiceCaption(account, parsed, rendered, attachments.single)
        : rendered.document;
    final captionEmpty =
        document != rendered.document && document.root.children.isEmpty;
    // A standalone file card already shows the name. Keep the original
    // rich object when it carries a link or the card cannot be opened.
    final standalone =
        attachments.length == 1 &&
        parsed.message.trim() == '{${attachments.single.key}}';
    final file = standalone ? attachments.single.value : null;
    final mime = file == null ? null : _mimeType(file);
    final attachmentOnly =
        file != null &&
        (stickerKeys.isNotEmpty ||
            _previewUri(account, file, mime) != null ||
            (showAttachments &&
                mime != null &&
                !mime.startsWith('audio/') &&
                _objectLink(file) == null &&
                _davAttachment(account, file) != null));
    final checklist = parsed.deleted || parsed.systemMessage.isNotEmpty
        ? null
        : checklistLines(parsed.message);
    final giphySelection = rendered.giphy;
    final references = rendered.references;
    Widget caption(Widget child) => stickerBody
        ? ChatBackgroundChip(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: child,
          )
        : child;
    final content = _PollViewerScope(
      account: account,
      message: parsed,
      child: _LocationTileScope(
        accountId: account.id,
        clientFactory: locationTileClientFactory,
        child: Column(
          key: Key('chat-rich-content-${parsed.messageId}'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showReplyPreview && parsed.parent != null) ...[
              _ReplyPreview(
                account: account,
                message: parsed,
                onOpenParent: onOpenParent,
              ),
              const SizedBox(height: 8),
            ],
            if (!attachmentOnly && !captionEmpty)
              if (giphySelection.references.isEmpty)
                if (attachments.isEmpty &&
                    parsed.messageParameters.isEmpty &&
                    isEmojiOnlyMessage(parsed.message))
                  ChatEnlargedEmoji(
                    key: Key('chat-enlarged-emoji-${parsed.messageId}'),
                    text: parsed.message.trim(),
                    color: foregroundColor,
                    step:
                        ChatEmojiSizeReference.tryParse(
                          parsed.referenceId,
                        )?.step ??
                        0,
                  )
                else if (checklist != null)
                  SharedChecklistPreview(
                    accountId: account.id,
                    token: parsed.roomToken.value,
                    id: parsed.messageId,
                    lines: checklist,
                    source: parsed.message,
                    fallback: RichChatDocumentContent(
                      document: document,
                      foregroundColor: foregroundColor,
                    ),
                  )
                else
                  caption(
                    RichChatDocumentContent(
                      document: document,
                      foregroundColor: foregroundColor,
                    ),
                  )
              else
                _GiphyRichDocument(
                  accountId: account.id,
                  document: document,
                  foregroundColor: foregroundColor,
                  references: giphySelection.references,
                  hasOverflow: giphySelection.hasOverflow,
                ),
            for (var index = 0; index < references.length; index++)
              _ChatMessageReferenceContent(
                account: account,
                target: ReferenceResolutionTarget(
                  accountId: account.id,
                  server: rendered.server,
                  reference: references[index],
                ),
                index: index,
                foregroundColor: foregroundColor,
              ),
            for (
              var index = 0;
              showAttachments && index < attachments.length;
              index++
            ) ...[
              if ((!attachmentOnly && !captionEmpty) || index > 0)
                const SizedBox(height: 8),
              _ChatAttachment(
                key: Key('chat-attachment-${parsed.messageId}-$index'),
                account: account,
                parameter: attachments[index].value,
                roomToken: parsed.roomToken.value,
                messageId: parsed.messageId,
                index: index,
                showVoiceName:
                    !desktopVoiceLayout ||
                    _mimeType(attachments[index].value)?.startsWith('audio/') !=
                        true ||
                    !document.nodes.any(
                      (node) => node.parameterKey == attachments[index].key,
                    ),
              ),
            ],
            if (parsed.reactions.isNotEmpty) ...[
              const SizedBox(height: 8),
              _ReactionSummary(message: parsed, onTap: onReactionTap),
            ],
          ],
        ),
      ),
    );
    return stickerKeys.isEmpty
        ? content
        : _InlineStickerPictures(keys: stickerKeys, child: content);
  }
}

/// An emoji-only message at the jumbo size, which wraps like any text, or at
/// the larger size the sender picked with [step] (0 for none). A held emoji is
/// scaled down rather than wrapped when the bubble is too narrow for it,
/// whatever the text scale.
final class ChatEnlargedEmoji extends StatelessWidget {
  const ChatEnlargedEmoji({
    super.key,
    required this.text,
    required this.color,
    required this.step,
  });

  final String text;
  final Color color;
  final int step;

  @override
  Widget build(BuildContext context) {
    final emoji = Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: step == 0
            ? enlargedEmojiFontSize
            : enlargedEmojiFontSizeForStep(step),
        height: 1.15,
      ),
    );
    if (step == 0) {
      return emoji;
    }
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: emoji,
    );
  }
}

final class _PollViewerScope extends InheritedWidget {
  const _PollViewerScope({
    required this.account,
    required this.message,
    required super.child,
  });

  final StoredAccount account;
  final ChatMessage message;

  static _PollViewerScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PollViewerScope>();

  int? validatedPollId(
    ChatRichObjectParameter parameter,
    String? parameterKey,
  ) {
    if (message.deleted ||
        message.messageType != 'comment' ||
        (message.systemMessage.isNotEmpty &&
            message.systemMessage != 'object_shared') ||
        parameterKey == null ||
        message.message.trim() != '{$parameterKey}' ||
        parameter.type != 'talk-poll' ||
        !identical(message.messageParameters[parameterKey], parameter)) {
      return null;
    }
    final rawId = parameter.id;
    if (rawId == null || !RegExp(r'^[1-9]\d{0,18}$').hasMatch(rawId)) {
      return null;
    }
    return int.tryParse(rawId);
  }

  @override
  bool updateShouldNotify(_PollViewerScope oldWidget) =>
      oldWidget.account.id != account.id ||
      oldWidget.message.messageId != message.messageId ||
      oldWidget.message.deleted != message.deleted;
}

Widget _showAfterFirstImageFrame({
  required Widget image,
  required int? frame,
  required bool wasSynchronouslyLoaded,
  required Widget placeholder,
}) {
  return wasSynchronouslyLoaded || frame != null ? image : placeholder;
}
