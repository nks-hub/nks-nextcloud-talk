import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_surface.dart';

void main() {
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
