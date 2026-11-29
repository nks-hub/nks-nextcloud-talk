import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_library_panel.dart';
import 'package:nextcloudtalk/l10n/generated/app_localizations.dart';
import 'package:talk_protocol/talk_protocol.dart';

Future<Uint8List> _png(Color color) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawColor(color, BlendMode.src);
  final picture = recorder.endRecording();
  final image = await picture.toImage(16, 16);
  try {
    final data = (await image.toByteData(format: ui.ImageByteFormat.png))!;
    return Uint8List.sublistView(data);
  } finally {
    image.dispose();
    picture.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final owner = AccountId.parse('account-one');
  final other = AccountId.parse('account-two');
  late Directory directory;
  late StickerLibrary library;
  late Uint8List original, variant;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('owntalk-stickers-');
    library = StickerLibrary(directory: directory);
    original = await _png(Colors.red);
    variant = await _png(Colors.blue);
  });

  tearDown(() async {
    library.dispose();
    await directory.delete(recursive: true);
  });

  test('hidden layers coexist with older message IDs after reopening', () async {
    const layer = 'f17b4fb4-5cb4-46d9-92ee-04ae600866c6';
    await library.hidePlacement(owner, 'room', 42, hide: true);
    await library.hidePlacement(owner, 'room', layer, hide: true);
    final reopened = StickerLibrary(directory: directory);
    addTearDown(reopened.dispose);
    expect(await reopened.hiddenPlacements(owner, 'room'), {42, layer});
    expect(await reopened.hiddenPlacements(other, 'room'), isEmpty);
    await reopened.hidePlacement(owner, 'room', layer, hide: false);
    expect(await reopened.hiddenPlacements(owner, 'room'), {42});
  });

  test('concurrent saves deduplicate and variants keep their source', () async {
    final entries = await Future.wait([
      library.save(owner, original),
      library.save(owner, original),
      library.save(owner, variant),
      library.save(other, original),
    ]);
    expect(entries[0].id, entries[1].id);
    expect(entries[2].id, isNot(entries[0].id));
    expect(entries[3].file.path, isNot(entries[0].file.path));
    final reopened = StickerLibrary(directory: directory);
    addTearDown(reopened.dispose);
    expect(await reopened.list(owner), hasLength(2));
    expect(await entries[0].readBytes(), orderedEquals(original));
    expect(await entries[2].readBytes(), orderedEquals(variant));
    await reopened.remove(owner, entries[2].id);
    expect((await reopened.list(owner)).single.id, entries[0].id);
    await reopened.delete(owner);
    expect(await reopened.list(owner), isEmpty);
    expect(
      await (await reopened.list(other)).single.readBytes(),
      orderedEquals(original),
    );
  });

  test(
    'invalid and oversized images leave the previous collection usable',
    () async {
      final saved = await library.save(owner, original);
      final invalidDimensions = Uint8List.fromList(original);
      ByteData.sublistView(
        invalidDimensions,
      ).setUint32(16, StickerLibrary.maxDimension + 1);
      for (final bytes in [
        Uint8List(512),
        invalidDimensions,
        Uint8List(StickerLibrary.maxItemBytes + 1),
      ]) {
        await expectLater(library.save(owner, bytes), throwsFormatException);
      }
      expect(await saved.readBytes(), orderedEquals(original));
      await expectLater(
        library.remove(owner, '../outside'),
        throwsFormatException,
      );
      expect(await library.list(owner), hasLength(1));
    },
  );

  test(
    'a full library still accepts a duplicate and keeps its oldest sticker',
    () async {
      final first = await library.save(owner, original);
      for (var i = 1; i < StickerLibrary.maxItems; i++) {
        await library.save(owner, await _png(Color(0xff000000 + i)));
      }
      await expectLater(
        library.save(owner, variant),
        throwsA(isA<StickerLibraryFull>()),
      );
      expect((await library.save(owner, original)).id, first.id);
      expect(await first.readBytes(), orderedEquals(original));
      await library.remove(owner, first.id);
      await library.save(owner, variant);
      expect(await library.list(owner), hasLength(StickerLibrary.maxItems));
    },
  );

  testWidgets('selects without editing and asks before removing', (
    tester,
  ) async {
    final entry = (await tester.runAsync(() => library.save(owner, original)))!;
    var creates = 0;
    Uint8List? selected;
    Uint8List? edited;
    Widget panel({required bool actions}) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SizedBox(
          width: 320,
          height: 180,
          child: StickerLibraryPanel(
            account: owner,
            library: library,
            onCreate: actions
                ? () {
                    creates++;
                  }
                : null,
            onVariant: actions
                ? (bytes) {
                    edited = bytes;
                  }
                : null,
            onSelected: (bytes) {
              selected = bytes;
            },
          ),
        ),
      ),
    );
    Future<void> waitFor(bool Function() ready) async {
      for (var i = 0; i < 200; i++) {
        await tester.pump(const Duration(milliseconds: 10));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 3)),
        );
        if (ready()) return;
      }
      fail('Sticker panel did not update');
    }

    final tile = find.byKey(ValueKey(entry.id));
    await tester.pumpWidget(panel(actions: false));
    await waitFor(() => tile.evaluate().isNotEmpty);
    expect(find.byIcon(Icons.more_horiz), findsNothing);
    await tester.tap(tile);
    await waitFor(() => selected != null);
    expect(selected, orderedEquals(original));
    selected = null;

    await tester.pumpWidget(panel(actions: true));
    await tester.tap(find.byKey(const Key('sticker-create')));
    await tester.pump();
    expect(creates, 1);
    await tester.longPress(tile);
    await tester.pumpAndSettle();
    final strings = AppLocalizations.of(tester.element(tile));
    await tester.tap(find.text(strings.stickerMakeVariant));
    await waitFor(() => edited != null);
    expect(edited, orderedEquals(original));
    expect(selected, isNull);

    Future<void> askRemove() async {
      await tester.tap(find.byIcon(Icons.more_horiz));
      await tester.pumpAndSettle();
      await tester.tap(find.text(strings.remove));
      await tester.pumpAndSettle();
      expect(find.text(strings.stickerRemoveConfirm), findsOneWidget);
    }

    await askRemove();
    await tester.tap(find.text(strings.cancel));
    await tester.pumpAndSettle();
    expect(tile, findsOneWidget);
    await askRemove();
    await tester.tap(find.widgetWithText(FilledButton, strings.remove));
    await waitFor(
      () => find.text(strings.stickerLibraryEmpty).evaluate().isNotEmpty,
    );
    expect(selected, isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
