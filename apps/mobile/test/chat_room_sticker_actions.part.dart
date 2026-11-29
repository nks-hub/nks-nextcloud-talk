part of 'chat_room_pane_test.dart';

void _registerStickerActionTests() {
  testWidgets(
    'a received sticker can be saved and remixed without server extensions',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(410, 840);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final directory = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('owntalk-stickers-test-'),
      ))!;
      final library = StickerLibrary(directory: directory);
      addTearDown(() async {
        library.dispose();
        await directory.delete(recursive: true);
      });
      final id = AccountId.parse(account.id);
      var writes = 0;
      library.addListener(() => writes++);
      const name = 'owntalk-sticker-fixture.png';
      final wire = _layoutImageWire(101);
      final file = (wire['messageParameters'] as Map)['file'] as Map;
      file.addAll(<String, Object>{
        'name': name,
        'path': 'Talk/$name',
        'preview-available': 'no',
      });
      await _insertCachedMessage(database, wire, displayText: name);
      vault.values[account.id] = 'test-password';
      final repository = ChatMediaRepository(
        vault,
        client: MockClient((request) async {
          expect(request.url.path, endsWith('/Talk/$name'));
          return http.Response.bytes(
            tinyPng,
            200,
            headers: {'content-type': 'image/png'},
          );
        }),
      );
      addTearDown(repository.close);
      await tester.pumpWidget(
        app(
          home: roomScreen(),
          overrides: [
            chatMediaRepositoryProvider.overrideWithValue(repository),
            stickerLibraryProvider.overrideWithValue(library),
            stickerPlacementSupportProvider.overrideWith((_, _) async => false),
          ],
        ),
      );
      final sticker = find.byType(ChatStickerAttachment);
      await _pumpUntil(
        tester,
        () => sticker.hitTestable().evaluate().isNotEmpty,
      );
      expect(find.text(name), findsNothing);
      Future<void> openActions() async {
        await tester.longPress(sticker);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.byKey(const Key('place-sticker-on-message')), findsNothing);
      }

      await openActions();
      final variant = find.byKey(const Key('remix-received-sticker'));
      expect(variant, findsOneWidget);
      await tester.tap(find.byKey(const Key('save-received-sticker')));
      await _pumpUntil(
        tester,
        () =>
            writes == 1 &&
            find.text('Saved to your stickers').evaluate().isNotEmpty,
      );
      await tester.pump(const Duration(milliseconds: 400));
      Future<List<LibrarySticker>> readLibrary() async {
        List<LibrarySticker>? result;
        unawaited(
          library.list(id).then((items) {
            result = items;
          }),
        );
        await _pumpUntil(tester, () => result != null);
        return result!;
      }

      final original = (await readLibrary()).single;
      await openActions();
      await tester.tap(variant);
      final confirm = find.widgetWithText(FilledButton, 'Use sticker');
      await _pumpUntil(
        tester,
        () =>
            confirm.evaluate().isNotEmpty &&
            tester.widget<FilledButton>(confirm).onPressed != null,
      );
      await tester.pump(const Duration(milliseconds: 400));
      final caption = find.byType(TextField).last;
      await tester.ensureVisible(caption);
      await tester.enterText(caption, 'Hello');
      await tester.tap(confirm);
      await _pumpUntil(tester, () => writes == 2);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump();
      final entries = await readLibrary();
      expect(entries.map((item) => item.id), contains(original.id));
      expect(entries, hasLength(2));
      expect(await tester.runAsync(original.readBytes), orderedEquals(tinyPng));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets(
    'a placed sticker uses the recipient DAV path and can reveal the message',
    (tester) async {
      const target = 723;
      final urls = <Uri>[];
      vault.values[account.id] = 'fixture-password';
      final repo = ChatMediaRepository(
        vault,
        client: MockClient((request) async {
          urls.add(request.url);
          return http.Response.bytes(
            tinyPng,
            200,
            headers: {'content-type': 'image/png'},
          );
        }),
      );
      addTearDown(repo.close);
      final room = RoomStickerPlacements(
        (_) async => {
          'items': [
            <String, dynamic>{
              'messageId': 745,
              'targetId': target,
              'fileId': 44,
              'filePath': 'Shared/received cat.png',
              'x': .5,
              'y': .5,
              'scale': .3,
              'rotation': 0,
            },
          ],
        },
      );
      addTearDown(room.dispose);
      await tester.pumpWidget(
        app(
          home: Scaffold(
            body: Center(
              child: StickerBubbleSurface(
                account: account,
                room: conversation.token,
                target: target,
                child: const SizedBox(
                  width: 200,
                  height: 100,
                  child: Text('Original message'),
                ),
              ),
            ),
          ),
          overrides: [
            stickerPlacementSupportProvider.overrideWith((_, _) async => true),
            stickerPlacementsProvider.overrideWith((_, _) => room),
            chatMediaRepositoryProvider.overrideWithValue(repo),
          ],
        ),
      );
      final overlay = find.byKey(const ValueKey('sticker-overlay-723-745'));
      await _pumpUntil(
        tester,
        () => urls.isNotEmpty && overlay.hitTestable().evaluate().isNotEmpty,
      );
      expect(urls.single.pathSegments.last, 'received cat.png');
      expect(
        urls.single.pathSegments,
        containsAllInOrder(['dav', 'files', account.loginName, 'Shared']),
      );
      await tester.tap(overlay);
      await tester.pump();
      expect(overlay, findsNothing);
      expect(find.text('Original message'), findsOneWidget);
      await tester.tap(find.text('Show stickers again'));
      await tester.pump();
      expect(overlay, findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets(
    'a received photo without a server preview offers sticker creation',
    (tester) async {
      final wire = _layoutImageWire(102);
      ((wire['messageParameters'] as Map)['file'] as Map)['preview-available'] =
          'no';
      await _insertCachedMessage(database, wire, displayText: 'image.png');
      await tester.pumpWidget(
        app(
          home: roomScreen(),
          overrides: [
            stickerPlacementSupportProvider.overrideWith((_, _) async => false),
          ],
        ),
      );
      final bubble = find.byKey(const Key('chat-message-target-102'));
      await _pumpUntil(
        tester,
        () => bubble.hitTestable().evaluate().isNotEmpty,
      );
      await tester.longPress(bubble);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('create-sticker-from-message')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('save-received-sticker')), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
    },
  );
}
