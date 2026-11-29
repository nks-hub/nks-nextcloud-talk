import 'dart:convert';
import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_editor.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_editor_image.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_image.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_png.dart';
import 'package:nextcloudtalk/l10n/generated/app_localizations.dart';

final _photo = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAB4AAAAYCAIAAABiC9roAAAAQUlEQVR4nGOU8whnoA1gopG5DKNGYwAWTCEGBoaHO1YyEA3kcSSE0WhEA6MBggZGAwQNjAbIsAgQxtG6ERXQMKwBFVoEqw47+EAAAAAASUVORK5CYII=',
);
final _motion = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAQAAAADCAYAAAC09K7GAAAACGFjVEwAAAACAAAAAPONk3AAAAAaZmNUTAAAAAAAAAAEAAAAAwAAAAAAAAAAAAQAGQAAGvOeogAAABRJREFUeJxjYMAG7si5/ccqARIEAD2vAkAg4+5EAAAAGmZjVEwAAAABAAAAAgAAAAEAAAABAAAAAQAEABkAANMjGoAAAAAVZmRBVAAAAAJ4nGNgYGBg+ODG8B8ABZoCNoOV/UEAAAAASUVORK5CYII=',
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
  Future<Uint8List?>? motion,
  Uint8List? source,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async => result(
              await editSticker(
                context,
                source ?? _photo,
                isSticker: variant,
                motion: motion,
              ),
            ),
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
    () =>
        find.byKey(const Key('sticker-canvas')).evaluate().isNotEmpty ||
        find.text('Live').evaluate().isNotEmpty,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const tilt = MethodChannel('com.nkshub.nextcloudtalk/sticker_tilt');
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(tilt, (_) async => null);
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(tilt, null);
  });
  testWidgets('the still preview and saved sticker share the puffy finish', (
    tester,
  ) async {
    Uint8List? result;
    await _open(tester, (png) => result = png);
    final use = find.widgetWithText(FilledButton, 'Use sticker');
    bool ready() => tester.widget<FilledButton>(use).onPressed != null;
    await _awaitState(tester, ready);
    await tester.ensureVisible(find.text('Puffy'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('Puffy'));
    await tester.pump();
    await _awaitState(tester, ready);
    expect(
      tester.widget<StickerFinishView>(find.byType(StickerFinishView)).finish,
      StickerFinish.puffy,
    );
    await tester.tap(use);
    await _awaitState(tester, () => result != null);
    expect(StickerPng.finishOf(result!), StickerFinish.puffy);
    expect(StickerPng.inspect(result!).frames, 1);
  });
  testWidgets('remix adds an effect and caption to every animation frame', (
    tester,
  ) async {
    Uint8List? result;
    await _open(
      tester,
      (bytes) => result = bytes,
      source: _motion,
      variant: true,
    );
    await tester.ensureVisible(find.text('Shiny'));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('Shiny'));
    await tester.enterText(find.byType(TextField), 'Woof');
    await tester.pump(const Duration(milliseconds: 350));
    final use = find.widgetWithText(FilledButton, 'Use sticker');
    await _awaitState(
      tester,
      () => tester.widget<FilledButton>(use).onPressed != null,
    );
    final preview = tester
        .widget<StickerImage>(find.byType(StickerImage))
        .bytes;
    await tester.tap(use);
    await _awaitState(tester, () => result != null);
    expect(result, orderedEquals(preview));
    expect(StickerPng.finishOf(result!), StickerFinish.shiny);
    expect(result, isNot(orderedEquals(_motion)));
    await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(result!);
      try {
        expect(codec.frameCount, 2);
        final signatures = <String>{};
        for (var i = 0; i < 2; i++) {
          final frame = await codec.getNextFrame();
          expect(frame.duration, const Duration(milliseconds: 160));
          final w = frame.image.width, h = frame.image.height;
          final pixels = Uint8List.sublistView(
            (await frame.image.toByteData())!,
          );
          frame.image.dispose();
          final caption = pixels.sublist(w * (h * .83).round() * 4);
          expect(caption.any((p) => p > 0), isTrue);
          signatures.add(base64Encode(pixels));
        }
        expect(signatures, hasLength(2));
      } finally {
        codec.dispose();
      }
    });
  });
  testWidgets(
    'a Live Photo keeps the real animation or lets the user choose the still photo',
    (tester) async {
      final processed = Completer<Uint8List?>();
      Uint8List? result;
      await _open(tester, (bytes) => result = bytes, motion: processed.future);
      final use = find.widgetWithText(FilledButton, 'Use sticker');
      expect(tester.widget<FilledButton>(use).onPressed, isNull);
      await tester.tap(find.text('Still photo'));
      await tester.pump();
      processed.complete(_motion);
      await _awaitState(
        tester,
        () => tester.widget<FilledButton>(use).onPressed != null,
      );
      expect(find.byType(StickerImage), findsNothing);
      await tester.tap(find.text('Live'));
      await tester.pump();
      expect(find.byType(StickerImage), findsOneWidget);
      await tester.tap(use);
      await _awaitState(tester, () => result != null);
      expect(result, orderedEquals(_motion));
    },
  );

  testWidgets(
    'a missing moving subject reports that the still photo is editable',
    (tester) async {
      final processed = Completer<Uint8List?>();
      await _open(tester, (_) {}, motion: processed.future);
      processed.complete(null);
      await _awaitState(
        tester,
        () => find.byKey(const Key('sticker-canvas')).evaluate().isNotEmpty,
      );
      expect(find.textContaining('Motion is unavailable'), findsOneWidget);
      final use = find.widgetWithText(FilledButton, 'Use sticker');
      await _awaitState(
        tester,
        () => tester.widget<FilledButton>(use).onPressed != null,
      );
    },
  );
  testWidgets(
    'suggest the subject in a photo, preview its outline and caption, and save',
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
      await _awaitState(tester, enabled);
      await tester.tap(find.text('White outline'));
      await tester.enterText(find.byType(TextField), 'My sticker');
      await _awaitState(tester, enabled);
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
    'dragging a box from the background selects the enclosed object; cancelling a drag keeps the mask',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 780);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Uint8List? result;
      await _open(tester, (png) => result = png);
      final use = find.widgetWithText(FilledButton, 'Use sticker');
      bool enabled() => tester.widget<FilledButton>(use).onPressed != null;
      await _awaitState(tester, enabled);
      await tester.tap(find.text('Select object'));
      await tester.pump();
      final area = tester
          .getRect(find.byKey(const Key('sticker-canvas')))
          .deflate(6);
      final frame = Alignment.center.inscribe(
        applyBoxFit(BoxFit.contain, const Size(30, 24), area.size).destination,
        area,
      );
      Offset point(double x, double y) => Offset(
        frame.left + x / 30 * frame.width,
        frame.top + y / 24 * frame.height,
      );
      final cancel = await tester.startGesture(point(5, 3));
      await cancel.moveTo(point(23, 21));
      await tester.pump();
      await cancel.cancel();
      await tester.pump();
      expect(
        tester
            .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.undo))
            .onPressed,
        isNull,
      );

      final drag = await tester.startGesture(point(23, 21));
      await drag.moveTo(point(5, 3));
      await tester.pump();
      await drag.up();
      await _awaitState(tester, enabled);
      await tester.tap(use);
      await _awaitState(tester, () => result != null);
      final rendered = (await tester.runAsync(
        () => StickerSource.decode(result!, isSticker: true),
      ))!;
      addTearDown(rendered.image.dispose);
      var red = 0, background = 0;
      final pixels = rendered.mask.pixels;
      for (var i = 0; i < pixels.length; i += 4) {
        if (pixels[i + 3] < 200) continue;
        if (pixels[i] > pixels[i + 1]) {
          red++;
        } else {
          background++;
        }
      }
      expect(red, greaterThan(10000));
      expect(background, lessThan(red * .02));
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
