import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/features/chat/media/photo_note_message.dart';
import 'package:talk_protocol/talk_protocol.dart';

const _pin = '10000000-0000-4000-8000-000000000001';

ChatMessage _message(
  String text, {
  String reference = 'owntalk-pin-$_pin',
  bool quotes = true,
  Map<String, Object?> parameters = const {},
}) {
  Map<String, Object?> wire(int id) => {
    'id': id,
    'token': 'rooma123',
    'actorType': 'users',
    'actorId': 'bob',
    'actorDisplayName': 'Bob',
    'timestamp': 1770000000,
    'systemMessage': '',
    'messageType': 'comment',
    'isReplyable': true,
    'referenceId': '',
    'message': 'Photo',
    'messageParameters': <String, Object?>{},
  };
  return ChatMessage.fromJson({
    ...wire(20),
    'message': text,
    'messageParameters': parameters,
    'referenceId': reference,
    if (quotes) 'parent': wire(10),
  });
}

void main() {
  test('reads the pin, the quoted photo and every line', () {
    final note = PhotoNoteMessage.tryParse(
      _message('📍 1: Too narrow\n💬 12: Ratio 4: 3'),
    )!;
    expect(note.pin, _pin);
    expect(note.photo.messageId, 10);
    expect(note.lines, [
      (reply: false, number: 1, text: 'Too narrow'),
      (reply: true, number: 12, text: 'Ratio 4: 3'),
    ]);
  });

  test('a mentioned person is written out', () {
    final note = PhotoNoteMessage.tryParse(
      _message(
        '📍 1: Ask {mention-user1}',
        parameters: {
          'mention-user1': {'type': 'user', 'id': 'eva', 'name': 'Eva'},
        },
      ),
    )!;
    expect(note.lines.single.text, contains('Eva'));
  });

  test('anything without the agreed shape stays an ordinary message', () {
    expect(PhotoNoteMessage.tryParse(_message('Too narrow')), isNull);
    expect(PhotoNoteMessage.tryParse(_message('📍 1: A\nand B')), isNull);
    expect(
      PhotoNoteMessage.tryParse(
        _message('📍 1: A', reference: 'owntalk-pin-1'),
      ),
      isNull,
    );
    expect(
      PhotoNoteMessage.tryParse(_message('📍 1: A', quotes: false)),
      isNull,
    );
  });
}
