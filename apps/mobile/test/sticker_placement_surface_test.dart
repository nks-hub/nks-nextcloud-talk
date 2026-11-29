import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_surface.dart';
import 'package:nextcloudtalk/features/owntalk_extensions/owntalk_extensions_service.dart';

void main() {
  testWidgets(
    'confirmed layers survive a stale read and an outage, and clear on revoked access',
    (tester) async {
      const uuid = 'edd9260d-0ed5-41d0-8a57-872fcaba5d5c';
      final rows = [
        {
          'messageId': 21,
          'targetId': 1,
          'fileId': 42,
          'filePath': 'Talk/sticker.png',
          'x': .3,
          'y': .3,
          'scale': .2,
          'rotation': 0,
        },
        {
          'id': uuid,
          'targetId': 1,
          'digest': 'a' * 64,
          'authorId': 'one',
          'createdAt': 10,
          'x': .4,
          'y': .5,
          'scale': .25,
          'rotation': 12,
          'canEdit': true,
        },
      ];
      final stale = Completer<Map<String, dynamic>>();
      var attempt = 0;
      final room = RoomStickerPlacements(
        (ids) async => switch (++attempt) {
          1 => {'items': rows},
          2 => await stale.future,
          3 => throw const OwnTalkExtensionsException(
            OwnTalkExtensionsError.network,
          ),
          _ => throw const OwnTalkExtensionsException(
            OwnTalkExtensionsError.invalidResponse,
            statusCode: 403,
          ),
        },
        interval: const Duration(seconds: 4),
      );
      addTearDown(room.dispose);
      room.add(1);
      await tester.pump(const Duration(milliseconds: 200));
      expect(room.forTarget(1).map((s) => s.id), [21, uuid]);
      final item = room.forTarget(1).last;
      await tester.pump(const Duration(seconds: 4));
      room.moved(item, item.position.change(x: .6));
      stale.complete({'items': []});
      await tester.pump();
      expect(room.forTarget(1).last.position.x, .6);
      await tester.pump(const Duration(milliseconds: 200));
      expect(room.forTarget(1).last.position.x, .6);
      await tester.pump(const Duration(seconds: 4));
      expect(room.forTarget(1), isEmpty);
      room.remove(1);
    },
  );
  testWidgets(
    'room batches targets, drops unrelated placements and stops polling when hidden',
    (tester) async {
      final batches = <List<int>>[];
      final row = <String, dynamic>{
        'fileId': 41,
        'filePath': 'Talk/file.png',
        'targetId': 1,
        'messageId': 102,
        'x': 0.8,
        'y': 0.3,
        'scale': 0.25,
        'rotation': 45,
      };
      var available = true;
      final room = RoomStickerPlacements((ids) async {
        batches.add(ids);
        return {
          'items': [
            if (available) row,
            {...row, 'targetId': 640000},
            {...row, 'scale': 5},
          ],
        };
      });
      addTearDown(room.dispose);
      for (var id = 1; id <= 30; id++) {
        room.add(id);
      }
      await tester.pump(const Duration(milliseconds: 190));
      expect(batches.map((items) => items.length), [25, 5]);
      expect(room.forTarget(640000), isEmpty);
      final item = room.forTarget(1).single;
      expect(item.filePath, 'Talk/file.png');
      var changes = 0;
      room.addListener(() => changes++);
      await tester.pump(const Duration(seconds: 20));
      expect(changes, 0);
      available = false;
      room.refresh();
      await tester.pump(const Duration(milliseconds: 190));
      expect(room.forTarget(1), isEmpty);
      for (var id = 1; id <= 30; id++) {
        room.remove(id);
      }
      final reads = batches.length;
      await tester.pump(const Duration(minutes: 2));
      expect(batches, hasLength(reads));
    },
  );

  test(
    'a short text bubble leaves room to move the default sticker vertically',
    () {
      const size = Size(160, 36);
      final initial = StickerPosition.forTarget(size);
      expect(
        initial.change(y: .1).bounds(size).top,
        lessThan(initial.change(y: .9).bounds(size).top),
      );
    },
  );

  test('rotated stickers remain within the message on mobile and desktop', () {
    for (final box in [
      const Size(60, 185),
      const Size(180, 26),
      const Size(360, 450),
    ]) {
      for (final angle in [-135.0, 0.0, 90.0, 45.0]) {
        for (final left in [0.0, 0.5, 1.0]) {
          final position = StickerPosition(
            x: left,
            y: 0,
            scale: 1,
            rotation: angle,
          );
          final rect = position.bounds(box);
          final transform = Matrix4.rotationZ(angle * 3.141592653589793 / 180);
          final centered = Rect.fromCenter(
            center: Offset.zero,
            width: rect.width,
            height: rect.height,
          );
          final rotated = MatrixUtils.transformRect(
            transform,
            centered,
          ).shift(rect.center);
          expect(
            (Offset.zero & box).inflate(.00001).contains(rotated.topLeft),
            isTrue,
          );
          expect(
            (Offset.zero & box).inflate(.00001).contains(rotated.bottomRight),
            isTrue,
          );
        }
      }
    }
  });
}
