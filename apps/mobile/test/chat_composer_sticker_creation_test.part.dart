part of 'chat_composer_integration_test.dart';

void _registerStickerCreationTests() {
  for (final source in [StickerInputSource.camera, StickerInputSource.file]) {
    testWidgets(
      'composer adds an own sticker from ${source.name}',
      (tester) async {
        if (!Platform.isAndroid && !Platform.isIOS) {
          _galleryWindow(tester, const Size(410, 840));
        }
        final harness = (await tester.runAsync(_ComposerHarness.create))!;
        _addHarnessTearDown(tester, harness);
        final library = StickerLibrary(directory: harness.attachmentRoot);
        addTearDown(library.dispose);
        final requests = <StickerInputSource>[];
        await tester.pumpWidget(
          harness.app(
            wrapInScaffold: true,
            overrides: [
              stickerLibraryProvider.overrideWithValue(library),
              stickerInputPickerProvider.overrideWithValue((picked) async {
                requests.add(picked);
                final photo = source == StickerInputSource.camera
                    ? base64Decode(
                        'iVBORw0KGgoAAAANSUhEUgAAAB4AAAAYCAIAAABiC9roAAAAQUlEQVR4nGOU8whnoA1gopG5DKNGYwAWTCEGBoaHO1YyEA3kcSSE0WhEA6MBggZGAwQNjAbIsAgQxtG6ERXQMKwBFVoEqw47+EAAAAAASUVORK5CYII=',
                      )
                    : tinyPng;
                return (photo: photo, motion: null);
              }),
            ],
          ),
        );
        await _openStickerTestDrawer(tester);
        final add = find.byKey(const Key('sticker-create'));
        await _pumpUntil(tester, () => add.hitTestable().evaluate().isNotEmpty);
        await tester.tap(add);
        final action = find.byKey(ValueKey('sticker-source-${source.name}'));
        await _pumpUntil(
          tester,
          () => action.hitTestable().evaluate().isNotEmpty,
        );
        await tester.tap(action);
        final canvas = find.byKey(const Key('sticker-canvas'));
        if (source == StickerInputSource.camera) {
          await _pumpUntil(
            tester,
            () => canvas.hitTestable().evaluate().isNotEmpty,
          );
          expect(requests, [source]);
          final next = find.byKey(const Key('sticker-editor-primary'));
          await _pumpUntil(
            tester,
            () => tester.widget<FilledButton>(next).onPressed != null,
          );
          await tester.tap(next);
          await _pumpTransition(tester);
          await _pumpUntil(
            tester,
            () => tester.widget<FilledButton>(next).onPressed != null,
          );
          await tester.tap(next);
          await _pumpUntil(tester, () => canvas.evaluate().isEmpty);
        }
        final preview = find.byKey(const Key('composer-sticker-preview'));
        final more = find.byIcon(Icons.more_horiz);
        await _pumpUntil(
          tester,
          () => more.hitTestable().evaluate().isNotEmpty,
        );
        List<LibrarySticker>? entries;
        unawaited(
          library.list(AccountId.parse(harness.account.id)).then((items) {
            entries = items;
          }),
        );
        await _pumpUntil(tester, () => entries != null);
        final entry = entries!.single;
        Uint8List? stored;
        unawaited(
          entry.readBytes().then((data) {
            stored = data;
          }),
        );
        await _pumpUntil(tester, () => stored != null);
        if (source == StickerInputSource.file) {
          expect(stored, orderedEquals(tinyPng));
        }
        expect(canvas, findsNothing);
        expect(preview, findsNothing);
        await tester.tap(find.byKey(ValueKey(entry.id)));
        await _pumpUntil(tester, () => preview.evaluate().isNotEmpty);
        expect(requests, [source]);
        expect(harness.attachmentUploadStarted, isEmpty);
        await _unmountComposer(tester);
      },
      variant: const TargetPlatformVariant({TargetPlatform.android}),
    );
  }
}
