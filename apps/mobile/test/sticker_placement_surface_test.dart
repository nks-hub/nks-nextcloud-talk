import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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

  test('a sticker keeps its centre on the message and may hang over it', () {
    const line = Size(180, 26);
    const corner = StickerPosition(x: 1, y: 0, scale: .5);
    expect(corner.bounds(line), const Rect.fromLTWH(135, -45, 90, 90));
    expect(corner.overhangs(line), isTrue);
    const photo = Size(360, 450);
    const inside = StickerPosition(x: .5, y: .5, scale: .25);
    expect(inside.overhangs(photo), isFalse);
    // Turned by 45°, the same sticker at the edge reaches past it.
    expect(inside.change(x: .13, rotation: 0).overhangs(photo), isFalse);
    expect(inside.change(x: .13, rotation: 45).overhangs(photo), isTrue);
  });

  testWidgets('the part past the message paints above the next rows', (
    tester,
  ) async {
    final link = LayerLink();
    const size = Size(180, 26);
    const position = StickerPosition(x: .5, y: .5, scale: .5);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(100),
            child: RepaintBoundary(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  CompositedTransformTarget(
                    link: link,
                    child: SizedBox.fromSize(
                      size: size,
                      child: const ColoredBox(color: Color(0xFF0000FF)),
                    ),
                  ),
                  CompositedTransformFollower(
                    link: link,
                    child: SizedBox.fromSize(
                      size: size,
                      child: ClipPath(
                        clipper: const StickerOverhangClip(),
                        clipBehavior: Clip.hardEdge,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            StickerOnSurface(
                              position: position,
                              size: size,
                              child: const ColoredBox(color: Color(0xFFFF0000)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byType(RepaintBoundary).first,
    );
    late ByteData pixels;
    await tester.runAsync(() async {
      // The layer spans the painted bounds: 45 px of sticker above the row.
      final image = await (boundary.debugLayer! as OffsetLayer).toImage(
        const Rect.fromLTWH(0, -32, 180, 90),
      );
      pixels = (await image.toByteData())!;
      image.dispose();
    });
    int at(int x, int y) => pixels.getUint32((y * 180 + x) * 4);
    expect(at(90, 10), 0xFF0000FF, reason: 'sticker above the message');
    expect(at(90, 45), 0x0000FFFF, reason: 'message, not painted twice');
    expect(at(90, 80), 0xFF0000FF, reason: 'sticker below the message');
    expect(at(10, 10), 0, reason: 'nothing beside the sticker');
  });
}
