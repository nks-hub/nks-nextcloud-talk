import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_editor.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_editor_image.dart';
import 'package:nextcloudtalk/l10n/generated/app_localizations.dart';

final _photo = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAB4AAAAYCAIAAABiC9roAAAAQUlEQVR4nGOU8whnoA1gopG5DKNGYwAWTCEGBoaHO1YyEA3kcSSE0WhEA6MBggZGAwQNjAbIsAgQxtG6ERXQMKwBFVoEqw47+EAAAAAASUVORK5CYII=',
);

Future<void> _awaitState(WidgetTester tester, bool Function() ready) async {
  final deadline = DateTime.now().add(const Duration(seconds: 8));
  while (!ready() && DateTime.now().isBefore(deadline)) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(ready(), isTrue);
}

Future<void> _open(
  WidgetTester tester,
  ValueChanged<Uint8List?> result, {
  bool variant = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async =>
                result(await editSticker(context, _photo, isSticker: variant)),
            child: const Text('New sticker'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('New sticker'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await _awaitState(
    tester,
    () => find.byKey(const Key('sticker-canvas')).evaluate().isNotEmpty,
  );
}

void main() {
  testWidgets(
    'select object in the photo, outline, caption and accept a new PNG',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 780);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Uint8List? result;
      final original = Uint8List.fromList(_photo);
      await _open(tester, (png) => result = png);
      final use = find.widgetWithText(FilledButton, 'Use sticker');
      bool enabled() => tester.widget<FilledButton>(use).onPressed != null;
      expect(enabled(), false);
      await tester.tap(find.byKey(const Key('sticker-canvas')));
      await _awaitState(tester, enabled);
      await tester.tap(find.byType(Switch));
      await tester.enterText(find.byType(TextField), 'My sticker');
      await tester.pump();
      await tester.tap(use);
      await _awaitState(tester, () => result != null);
      expect(result!.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
      expect(_photo, orderedEquals(original));
      final rendered = await tester.runAsync(
        () => StickerSource.decode(result!, isSticker: true),
      );
      expect(rendered!.mask.pixels[3], 0);
      expect(rendered.mask.width, stickerEdge);
      rendered.image.dispose();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'editing an existing sticker can be cancelled without changing its bytes',
    (tester) async {
      bool returned = false;
      Uint8List? result;
      final original = Uint8List.fromList(_photo);
      await _open(tester, (png) {
        returned = true;
        result = png;
      }, variant: true);
      final use = find.widgetWithText(FilledButton, 'Use sticker');
      await _awaitState(
        tester,
        () => tester.widget<FilledButton>(use).onPressed != null,
      );
      await tester.tap(find.text('Brush out'));
      await tester.tap(find.byKey(const Key('sticker-canvas')));
      await tester.pump();
      final undo = find.widgetWithIcon(IconButton, Icons.undo);
      expect(tester.widget<IconButton>(undo).onPressed, isNotNull);
      await tester.tap(undo);
      await tester.pump();
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(returned, true);
      expect(result, isNull);
      expect(_photo, orderedEquals(original));
    },
  );
}
