import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_drag.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_placement.dart';

void main() {
  for (final mouse in [false, true]) {
    testWidgets(
      'drops onto the selected photo with ${mouse ? 'a mouse' : 'two fingers'}',
      (tester) async {
        var selected = 0, loads = 0;
        final placements = <(int, StickerPosition)>[];
        const sticker = Key('source');
        const preview = Icon(Icons.favorite);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  Row(
                    children: [
                      for (final id in [1, 2])
                        StickerDropTarget(
                          target: id,
                          child: const SizedBox(width: 200, height: 180),
                        ),
                    ],
                  ),
                  StickerDragBackdrop(
                    child: StickerDragSource(
                      handler: (
                        accepts: (_) => true,
                        place: (load, id, position) async {
                          expect(await load(), orderedEquals([1, 2]));
                          placements.add((id, position));
                        },
                      ),
                      preview: preview,
                      loadBytes: () async {
                        loads++;
                        return Uint8List.fromList([1, 2]);
                      },
                      child: GestureDetector(
                        key: sticker,
                        onTap: () => selected++,
                        child: const SizedBox.square(
                          dimension: 80,
                          child: preview,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        final source = find.byKey(sticker);
        final origin = tester.getCenter(source);
        final destination =
            tester
                .getRect(find.byKey(const ValueKey('sticker-drop-2')))
                .topLeft +
            const Offset(60, 90);
        final gesture = await tester.startGesture(
          origin,
          kind: mouse ? PointerDeviceKind.mouse : PointerDeviceKind.touch,
        );
        if (!mouse) {
          await tester.pump(
            kLongPressTimeout + const Duration(milliseconds: 10),
          );
        }
        await gesture.moveTo(origin - const Offset(0, 28));
        await tester.pump();
        expect(source.hitTestable(), findsNothing);
        await gesture.moveTo(destination);
        await tester.pump();
        if (mouse) {
          Future<void> scroll(double delta) async {
            await tester.sendEventToBinding(
              PointerScrollEvent(
                kind: PointerDeviceKind.mouse,
                position: destination,
                scrollDelta: Offset(0, delta),
              ),
            );
            await tester.pump();
          }

          await scroll(-120);
          await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await scroll(-120);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        } else {
          final adjust = await tester.startGesture(
            destination + const Offset(40, 0),
          );
          await adjust.moveTo(destination + const Offset(0, 60));
          await tester.pump();
          await adjust.up();
        }
        expect(placements, isEmpty);
        expect(loads, 0);
        await gesture.up();
        await tester.pump();
        expect(placements, hasLength(1));
        final (target, position) = placements.single;
        expect(target, 2);
        expect(position.x, closeTo(.3, .001));
        expect(position.y, closeTo(.5, .001));
        expect(position.scale, closeTo(mouse ? .407 : .48, .001));
        expect(position.rotation, closeTo(mouse ? 30 : 90, .001));
        expect(source.hitTestable(), findsOneWidget);
        expect(selected, 0);
        expect(loads, 1);
      },
    );
  }

  testWidgets(
    'cancel, dropping outside and stale destinations do not place a sticker',
    (tester) async {
      var enabled = true, submissions = 0;
      const sourceKey = Key('source');
      await tester.pumpWidget(
        MaterialApp(
          home: Column(
            children: [
              const StickerDropTarget(
                target: 8,
                child: SizedBox(width: 100, height: 80),
              ),
              StickerDragSource(
                handler: (
                  accepts: (_) => enabled,
                  place: (_, _, _) async {
                    submissions++;
                  },
                ),
                loadBytes: () async => Uint8List(0),
                preview: const Icon(Icons.circle),
                child: const ColoredBox(
                  color: Colors.blue,
                  child: SizedBox.square(key: sourceKey, dimension: 80),
                ),
              ),
            ],
          ),
        ),
      );
      final target = tester.getCenter(
        find.byKey(const ValueKey('sticker-drop-8')),
      );
      for (final outcome in ['canceled', 'outside', 'disabled']) {
        final pointer = await tester.startGesture(
          tester.getCenter(find.byKey(sourceKey)),
        );
        await tester.pump(kLongPressTimeout + const Duration(milliseconds: 10));
        await pointer.moveTo(target);
        await tester.pump();
        expect(find.byType(StickerOnSurface), findsOneWidget);
        if (outcome == 'canceled') {
          await pointer.cancel();
        } else {
          if (outcome == 'outside') await pointer.moveTo(const Offset(5, 500));
          if (outcome == 'disabled') enabled = false;
          await pointer.up();
        }
        await tester.pump();
        expect(submissions, 0);
      }
    },
  );
}
