import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/app_providers.dart';
import 'package:nextcloudtalk/data/app_database.dart';
import 'package:nextcloudtalk/features/chat/media/photo_note_signals.dart';
import 'package:nextcloudtalk/features/chat/media/photo_notes.dart';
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

  testWidgets(
    'a merged announcement wakes the room even if its row is off screen',
    (t) async {
      const room = (accountId: 'account-a', roomToken: 'rooma123');
      final key = (
        accountId: room.accountId,
        roomToken: room.roomToken,
        threadId: null,
      );
      final stream = StreamController<List<CachedChatMessage>>();
      addTearDown(stream.close);
      var changes = 0;
      final listener = PhotoNoteSignals()..addListener(() => changes++);
      addTearDown(listener.dispose);
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            chatMessagesProvider(key).overrideWith((_) => stream.stream),
            photoNoteSignalsProvider(room).overrideWithValue(listener),
          ],
          child: Consumer(
            builder: (_, ref, _) {
              ref.watch(photoNoteSignalsProvider(room));
              watchMessagesWithPhotoNotes(
                ref,
                key,
                (row) => _message(row.displayText),
              );
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      CachedChatMessage marker(int id, String text) => CachedChatMessage(
        accountId: room.accountId,
        roomToken: room.roomToken,
        messageId: id,
        actorType: 'users',
        actorId: 'bob',
        actorDisplayName: 'Bob',
        timestamp: 1770000000,
        systemMessage: '',
        messageType: 'comment',
        referenceId: 'owntalk-pin-$_pin',
        displayText: text,
        deleted: false,
        rawJson: text,
      );
      Future<void> update(List<CachedChatMessage> messages) async {
        stream.add(messages);
        await t.pump();
        await t.pump();
      }

      final first = marker(20, '📍 1: A');
      final newer = marker(21, '📍 2: B');
      final older = marker(19, '📍 3: C');
      await update([first, newer]);
      await update([older, first, newer]);
      expect(changes, 0);
      final edited = marker(20, '📍 1: A\n💬 1: New reply');
      await update([older, edited, newer]);
      expect(changes, 1);
      await update([edited, newer, marker(22, 'ordinary text')]);
      expect(changes, 1);
      await update([edited, newer, marker(23, '💬 2: More')]);
      expect(changes, 2);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
