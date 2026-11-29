part of 'chat_room_pane_test.dart';

void _registerStickerActionTests() {
  testWidgets('only a visible legacy layer replaces its own empty reply', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    final parent = _layoutImageWire(300);
    final key = (accountId: account.id, roomToken: conversation.token);
    Widget reply(int id, String body) {
      final wire = _layoutImageWire(id)
        ..['parent'] = parent
        ..['message'] = body;
      (wire['messageParameters'] as Map)['file'] = {
        'type': 'file',
        'id': '$id',
        'name': 'owntalk-sticker-test.png',
        'path': 'Talk/owntalk-sticker-test.png',
      };
      return LegacyStickerReply(
        room: key,
        message: ChatMessage.fromJson(wire),
        child: Text('Standalone $id'),
      );
    }

    final room = RoomStickerPlacements(
      (_) async => {
        'items': [
          for (final id in [301, 302])
            {
              'messageId': id,
              'targetId': 300,
              'fileId': id,
              'filePath': 'Talk/$id.png',
              'x': .5,
              'y': .5,
              'scale': .24,
              'rotation': 0,
            },
        ],
      },
    );
    addTearDown(room.dispose);
    await tester.pumpWidget(
      app(
        home: Scaffold(
          body: SingleChildScrollView(
            controller: scroll,
            child: Flex(
              direction: Axis.vertical,
              children: [
                StickerBubbleSurface(
                  account: account,
                  room: conversation.token,
                  target: 300,
                  child: const SizedBox(width: 240, height: 90),
                ),
                const SizedBox(height: 600),
                reply(301, '{file}'),
                reply(302, 'Keep my words {file}'),
                reply(303, '{file}'),
                const SizedBox(height: 600),
              ],
            ),
          ),
        ),
        overrides: [
          stickerPlacementSupportProvider.overrideWith((_, _) async => true),
          stickerLayerSupportProvider.overrideWith((_, _) async => false),
          stickerPlacementsProvider.overrideWith((_, _) => room),
          stickerFileProvider.overrideWith((_, _) async => tinyPng),
        ],
      ),
    );
    await _pumpUntil(
      tester,
      () => find.text('Standalone 301').evaluate().isEmpty,
    );
    expect(find.text('Standalone 302'), findsOneWidget);
    expect(find.text('Standalone 303'), findsOneWidget);
    scroll.jumpTo(550);
    await _pumpUntil(
      tester,
      () => find.text('Standalone 301').hitTestable().evaluate().isNotEmpty,
    );
    expect(find.text('Standalone 302'), findsOneWidget);
    scroll.jumpTo(0);
    await _pumpUntil(
      tester,
      () => find.text('Standalone 301').evaluate().isEmpty,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
  testWidgets(
    'mixed attachments open the tapped sticker and keep ordinary photos in the viewer',
    (tester) async {
      final wire = _layoutImageWire(301)
        ..['message'] = 'Weekend {file} {sticker}';
      final parameters = wire['messageParameters']! as Map;
      parameters['sticker'] = {
        'type': 'file',
        'id': '302',
        'name': 'Shared copy',
        'path': 'Talk/OwnTalk-Sticker-Hello (2).PNG',
        'mimeType': 'application/octet-stream',
      };
      final quoted = _layoutImageWire(300);
      (quoted['messageParameters'] as Map)['file'] = {
        'type': 'file',
        'id': '300',
        'name': 'owntalk-sticker-quoted.png',
        'path': 'Talk/owntalk-sticker-quoted.png',
      };
      wire['parent'] = quoted;
      List<int>? reused;
      await tester.pumpWidget(
        app(
          home: Scaffold(
            body: SingleChildScrollView(
              child: StickerConversationActions(
                onUse: (bytes) => reused = bytes,
                child: ChatMessageContent(
                  account: account,
                  message: ChatMessage.fromJson(wire),
                  fallbackText: '',
                  foregroundColor: Colors.black,
                ),
              ),
            ),
          ),
          overrides: [
            stickerFileProvider.overrideWith((_, key) async {
              expect(
                key.uri.pathSegments.last,
                'OwnTalk-Sticker-Hello (2).PNG',
              );
              return tinyPng;
            }),
            chatMediaProvider.overrideWith(
              (_, _) async =>
                  ChatMediaImage(body: tinyPng, contentType: 'image/png'),
            ),
          ],
        ),
      );
      final sticker = find.byKey(const Key('open-sticker-detail'));
      await _pumpUntil(
        tester,
        () => sticker.hitTestable().evaluate().isNotEmpty,
      );
      expect(find.text('Shared copy'), findsNothing);
      expect(find.text('Sticker'), findsOneWidget);
      expect(find.text('owntalk-sticker-quoted.png'), findsNothing);
      expect(find.textContaining('Weekend', findRichText: true), findsWidgets);
      final gallery = find.byKey(const Key('authenticated-image-viewer'));
      await tester.tap(sticker);
      await _pumpUntil(
        tester,
        () => find
            .byKey(const Key('use-sticker-in-message'))
            .hitTestable()
            .evaluate()
            .isNotEmpty,
      );
      expect(gallery, findsNothing);
      await tester.tap(find.byKey(const Key('use-sticker-in-message')));
      await _pumpUntil(tester, () => reused != null);
      expect(reused, orderedEquals(tinyPng));
      await tester.pump(const Duration(milliseconds: 400));
      final photo = find.byKey(const Key('chat-attachment-301-0'));
      await tester.tap(photo);
      await _pumpUntil(tester, () => gallery.evaluate().isNotEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    },
  );
  testWidgets(
    'placed sticker details save, hide and restore the selected layer on this device',
    (tester) async {
      final directory = (await tester.runAsync(
        () => Directory.systemTemp.createTemp('sticker-details-'),
      ))!;
      final library = StickerLibrary(directory: directory);
      addTearDown(() async {
        library.dispose();
        await directory.delete(recursive: true);
      });
      final wire = _layoutImageWire(745)
        ..['actorDisplayName'] = 'Sticker author';
      await _insertCachedMessage(database, wire, displayText: 'Sticker');
      final entries = [
        for (final id in [744, 745])
          {
            'messageId': id,
            'targetId': 10,
            'fileId': id,
            'filePath': 'Talk/$id.png',
            'x': .5,
            'y': .5,
            'scale': .3,
            'rotation': 0,
            'canEdit': false,
          },
      ];
      final placements = RoomStickerPlacements((_) async => {'items': entries});
      addTearDown(placements.dispose);
      await tester.pumpWidget(
        app(
          home: roomScreen(),
          overrides: [
            stickerPlacementSupportProvider.overrideWith((_, _) async => true),
            stickerPlacementsProvider.overrideWith((_, _) => placements),
            stickerFileProvider.overrideWith((_, _) async => tinyPng),
            stickerLibraryProvider.overrideWithValue(library),
          ],
        ),
      );
      final overlay = find.byKey(const ValueKey('sticker-overlay-10-745'));
      await _pumpUntil(
        tester,
        () => overlay.hitTestable().evaluate().isNotEmpty,
      );
      await tester.tap(overlay);
      await _pumpUntil(
        tester,
        () => find
            .descendant(
              of: find.byType(AlertDialog),
              matching: find.text('Sticker author'),
            )
            .hitTestable()
            .evaluate()
            .isNotEmpty,
      );
      expect(find.byKey(const Key('edit-overlay-sticker')), findsNothing);
      expect(find.byTooltip('Sticker 2'), findsOneWidget);
      await tester.tap(find.byKey(const Key('save-overlay-sticker')));
      await _pumpUntil(
        tester,
        () => find.text('Saved to your stickers').evaluate().isNotEmpty,
      );
      await tester.tap(find.byKey(const Key('hide-overlay-sticker')));
      await _pumpUntil(
        tester,
        () => find.text('Show hidden stickers').evaluate().isNotEmpty,
      );
      await tester.tap(find.widgetWithText(TextButton, 'Close'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(overlay, findsNothing);
      expect(
        find.byKey(const ValueKey('sticker-overlay-10-744')),
        findsOneWidget,
      );
      final bubblePoint =
          tester.getTopLeft(find.text('Cached hello')) + const Offset(2, 2);
      await tester.longPressAt(bubblePoint);
      await _pumpUntil(
        tester,
        () => find
            .byKey(const Key('placed-sticker-details'))
            .hitTestable()
            .evaluate()
            .isNotEmpty,
      );
      await tester.tap(find.byKey(const Key('placed-sticker-details')));
      await _pumpUntil(
        tester,
        () => find.text('Show hidden stickers').evaluate().isNotEmpty,
      );
      await tester.tap(find.byKey(const Key('hide-overlay-sticker')));
      await _pumpUntil(
        tester,
        () => find.text('Hide on this device').evaluate().isNotEmpty,
      );
      await tester.tap(find.widgetWithText(TextButton, 'Close'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(overlay, findsOneWidget);
      await tester.tapAt(bubblePoint);
      await tester.pump(const Duration(milliseconds: 70));
      await tester.tapAt(bubblePoint);
      await tester.pump();
      expect(find.text('Show stickers again'), findsOneWidget);
      await tester.tap(find.text('Show stickers again'));
      await tester.pump();
      await tester.tap(overlay);
      await _pumpUntil(
        tester,
        () => find
            .descendant(
              of: find.byType(AlertDialog),
              matching: find.text('Sticker author'),
            )
            .hitTestable()
            .evaluate()
            .isNotEmpty,
      );
      await tester.pump(const Duration(milliseconds: 350));
      entries.removeWhere((row) => row['messageId'] == 745);
      placements.removed(
        placements.forTarget(10).singleWhere((item) => item.messageId == 745),
      );
      await _pumpUntil(
        tester,
        () => find
            .text('This sticker has been removed from the message.')
            .evaluate()
            .isNotEmpty,
      );
      expect(find.byKey(const Key('hide-overlay-sticker')), findsNothing);
      final choose = find
          .ancestor(
            of: find.byTooltip('Sticker 1'),
            matching: find.byType(IconButton),
          )
          .first;
      await tester.ensureVisible(choose);
      await _pumpUntil(
        tester,
        () => choose.hitTestable().evaluate().isNotEmpty,
      );
      await tester.tap(choose);
      await tester.pump();
      expect(find.byKey(const Key('hide-overlay-sticker')), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets(
    'hold and twist an owned overlay changes its placement in a single PUT',
    (tester) async {
      final row = <String, dynamic>{
        'messageId': 745,
        'targetId': 723,
        'fileId': 7,
        'filePath': 'Talk/sticker.png',
        'x': .5,
        'y': .5,
        'scale': .2,
        'rotation': 0,
        'canEdit': true,
      };
      final data = RoomStickerPlacements(
        (_) async => {
          'items': [row],
        },
      );
      addTearDown(data.dispose);
      final writes = <Map<String, dynamic>>[];
      final server = FakeOwnTalkServer(
        capability: ownTalkCapabilityJson(features: [stickerPlacementFeature]),
      );
      vault.values[account.id] = 'test-password';
      final api = HttpNextcloudApi(
        client: MockClient((request) async {
          if (request.method == 'PUT' &&
              request.url.path.endsWith(
                '/room/${conversation.token}/sticker/745',
              )) {
            final position = jsonDecode(request.body) as Map<String, dynamic>;
            writes.add(position);
            row.addAll(position);
            return ocsResponse(200, {});
          }
          return server.handle(request);
        }),
      );
      addTearDown(api.close);
      await tester.pumpWidget(
        app(
          home: Scaffold(
            body: Center(
              child: StickerBubbleSurface(
                account: account,
                room: conversation.token,
                target: 723,
                child: const SizedBox(width: 300, height: 180),
              ),
            ),
          ),
          overrides: [
            nextcloudApiProvider.overrideWithValue(api),
            stickerPlacementSupportProvider.overrideWith((_, _) async => true),
            stickerPlacementsProvider.overrideWith((_, _) => data),
            stickerFileProvider.overrideWith((_, _) async => tinyPng),
          ],
        ),
      );
      final overlay = find.byKey(const ValueKey('sticker-overlay-723-745'));
      await _pumpUntil(
        tester,
        () => overlay.hitTestable().evaluate().isNotEmpty,
      );
      final center = tester.getCenter(overlay);
      final first = await tester.startGesture(center);
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await first.moveBy(const Offset(32, 0));
      final second = await tester.startGesture(center + const Offset(84, 0));
      await second.moveTo(center + const Offset(32, 88));
      await second.up();
      await first.up();
      await _pumpUntil(tester, () => writes.isNotEmpty);
      expect(writes, hasLength(1));
      expect(writes.single['targetId'], 723);
      expect(writes.single['x'], closeTo(.5 + 32 / 300, .001));
      expect(writes.single['rotation'], closeTo(90, .01));
      expect(writes.single['scale'], closeTo(.2 * 88 / 52, .001));
      expect(find.byType(AlertDialog), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
    },
  );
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
      final tap = find.byKey(const Key('open-sticker-detail'));
      await _pumpUntil(tester, () => tap.hitTestable().evaluate().isNotEmpty);
      await tester.tap(tap);
      final saveDetail = find.byKey(const Key('save-sticker-from-detail'));
      await _pumpUntil(
        tester,
        () => saveDetail.hitTestable().evaluate().isNotEmpty,
      );
      expect(find.byKey(const Key('authenticated-image-viewer')), findsNothing);
      await tester.tap(saveDetail);
      await _pumpUntil(
        tester,
        () =>
            writes == 1 &&
            find.text('Saved to your stickers').evaluate().isNotEmpty,
      );
      await tester.pump(const Duration(milliseconds: 400));
      Future<void> openActions() async {
        await tester.longPress(sticker);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.byKey(const Key('place-sticker-on-message')), findsNothing);
      }

      await openActions();
      final variant = find.byKey(const Key('remix-received-sticker'));
      expect(variant, findsOneWidget);
      expect(find.byKey(const Key('save-received-sticker')), findsOneWidget);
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
      await tester.pump(const Duration(milliseconds: 70));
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
