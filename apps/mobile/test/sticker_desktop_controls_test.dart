import 'dart:convert';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_placement.dart';
import 'package:nextcloudtalk/l10n/generated/app_localizations.dart';

final _image = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAB4AAAAYCAIAAABiC9roAAAAQUlEQVR4nGOU8whnoA1gopG5DKNGYwAWTCEGBoaHO1YyEA3kcSSE0WhEA6MBggZGAwQNjAbIsAgQxtG6ERXQMKwBFVoEqw47+EAAAAAASUVORK5CYII=',
);
const _canvas = Key('sticker-placement-canvas');
const _confirm = Key('confirm-sticker-placement');

Future<void> _openEditor(
  WidgetTester tester,
  ValueChanged<StickerPosition?> onFinished,
) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: FilledButton(
              onPressed: () async {
                onFinished(
                  await chooseStickerPosition(
                    context,
                    target: 'Message to decorate',
                    bytes: _image,
                    preview: (bytes: _image, size: const Size(240, 106)),
                  ),
                );
              },
              child: const Text('Open placement editor'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(
    find.text('Open placement editor'),
    kind: PointerDeviceKind.mouse,
  );
  await tester.pumpAndSettle();
  expect(find.byKey(_canvas), findsOneWidget);
}

StickerPosition _preview(WidgetTester tester) =>
    tester.widget<StickerOnSurface>(find.byType(StickerOnSurface)).position;

void main() {
  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
    testWidgets('the $kind handle rotates and enlarges before confirming', (
      tester,
    ) async {
      StickerPosition? submitted;
      await _openEditor(tester, (result) => submitted = result);
      final before = _preview(tester);
      final canvas = tester.getRect(find.byKey(_canvas));
      final center = canvas.topLeft + before.bounds(canvas.size).center;
      final grip = tester.getCenter(
        find.byKey(const Key('sticker-transform-handle')),
      );
      final vector = grip - center;
      final pointer = await tester.startGesture(grip, kind: kind);
      await pointer.moveTo(grip + const Offset(0, 25));
      await tester.pump();
      await pointer.moveTo(center + Offset(-vector.dy, vector.dx) * 1.5);
      await pointer.up();
      await tester.pumpAndSettle();
      final edited = _preview(tester);
      expect(edited.rotation, closeTo(90, 1));
      expect(edited.scale, closeTo(before.scale * 1.5, .02));
      expect(edited.x, before.x);
      expect(edited.y, before.y);
      expect(submitted, isNull);
      await tester.tap(find.byKey(_confirm));
      await tester.pumpAndSettle();
      expect(submitted, edited);
    });
  }

  const windows = TargetPlatformVariant({TargetPlatform.windows});

  testWidgets(
    'Windows mouse positions and drags a sticker before confirmation',
    (tester) async {
      StickerPosition? submitted;
      await _openEditor(tester, (result) => submitted = result);

      final canvas = tester.getRect(find.byKey(_canvas));
      final point =
          canvas.topLeft + Offset(canvas.width * .30, canvas.height * .65);
      await tester.tapAt(point, kind: PointerDeviceKind.mouse);
      await tester.pump();
      final picked = _preview(tester);
      expect(picked.x, closeTo(.30, .01));
      expect(picked.y, closeTo(.65, .01));

      final pointer = await tester.startGesture(
        point,
        kind: PointerDeviceKind.mouse,
      );
      await pointer.moveBy(const Offset(20, -12));
      await pointer.moveBy(const Offset(28, -18));
      await pointer.up();
      await tester.pump();
      final dragged = _preview(tester);
      expect(dragged.x, greaterThan(picked.x));
      expect(dragged.y, lessThan(picked.y));

      await tester.tap(find.byKey(_confirm), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(submitted?.toJson(), dragged.toJson());
    },
    variant: windows,
  );

  testWidgets(
    'Windows Tab and arrows adjust the sliders and Escape cancels',
    (tester) async {
      var finished = false;
      StickerPosition? submitted;
      await _openEditor(tester, (result) {
        finished = true;
        submitted = result;
      });
      final before = _preview(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(_preview(tester).scale, greaterThan(before.scale));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(_preview(tester).rotation, lessThan(before.rotation));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(_canvas), findsNothing);
      expect(finished, isTrue);
      expect(submitted, isNull);
    },
    variant: windows,
  );
}
