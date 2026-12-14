import 'package:talk_protocol/talk_protocol.dart';

typedef PhotoNoteLine = ({bool reply, int number, String text});

/// A Talk message the server sent for new posts on a photo.
///
/// OwnTalk Extensions quotes the photo and marks the message with the pin's
/// ID. Text that no longer has the agreed shape, for example after somebody
/// edited it, stays an ordinary message.
final class PhotoNoteMessage {
  const PhotoNoteMessage._(this.pin, this.photo, this.lines);

  /// The pin the first line is about.
  final String pin;
  final ChatMessage photo;
  final List<PhotoNoteLine> lines;

  static const referencePrefix = 'owntalk-pin-';

  static final _reference = RegExp(
    '^$referencePrefix'
    r'([a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12})$',
  );
  static final _line = RegExp(r'^(📍|💬) ([1-9]\d{0,2}): (.+)$');

  static PhotoNoteMessage? tryParse(ChatMessage message) {
    final pin = _reference.firstMatch(message.referenceId)?[1];
    final parent = message.parent;
    if (pin == null ||
        message.deleted ||
        message.messageType != 'comment' ||
        message.systemMessage.isNotEmpty ||
        parent is! ChatFullParent) {
      return null;
    }
    final lines = <PhotoNoteLine>[];
    final text = resolveChatMessagePlaceholders(
      message.message,
      message.messageParameters,
    ).trim();
    for (final line in text.split('\n')) {
      final match = _line.firstMatch(line.trim());
      if (match == null) return null;
      lines.add((
        reply: match[1] == '💬',
        number: int.parse(match[2]!),
        text: match[3]!,
      ));
    }
    return PhotoNoteMessage._(pin, parent.message, lines);
  }
}
