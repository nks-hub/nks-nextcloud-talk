part of 'chat_composer_integration_test.dart';

void _registerStickerPlacementTests() {
  testWidgets('tapping an outgoing sticker reuses it in the active composer', (
    tester,
  ) async {
    final harness = (await tester.runAsync(_ComposerHarness.create))!;
    _addHarnessTearDown(tester, harness);
    await tester.runAsync(() async {
      await harness.seedReplyMessage();
      final table = harness.database.cachedChatMessages;
      final row = await harness.database.select(table).getSingle();
      final wire = jsonDecode(row.rawJson) as Map<String, dynamic>;
      wire.addAll({
        'actorId': harness.account.loginName,
        'message': 'One more! {file}',
        'messageParameters': {
          'file': {
            'type': 'file',
            'id': '43',
            'name': 'owntalk-sticker-greeting.png',
            'path': 'Talk/owntalk-sticker-greeting.png',
            'mimetype': 'image/png',
          },
        },
      });
      await (harness.database.update(
        table,
      )..where((m) => m.messageId.equals(row.messageId))).write(
        CachedChatMessagesCompanion(
          actorId: Value(harness.account.loginName),
          displayText: const Value('One more!'),
          rawJson: Value(jsonEncode(wire)),
        ),
      );
    });
    try {
      await tester.pumpWidget(
        harness.app(
          wrapInScaffold: true,
          overrides: [
            stickerFileProvider.overrideWith((_, _) async => tinyPng),
          ],
        ),
      );
      final sticker = find.byKey(const Key('open-sticker-detail'));
      await _pumpUntil(
        tester,
        () =>
            sticker.hitTestable().evaluate().isNotEmpty &&
            StickerConversationActions.maybeOf(
                  sticker.evaluate().single,
                )?.onUse !=
                null,
      );
      expect(
        find.textContaining('One more!', findRichText: true),
        findsWidgets,
      );
      expect(find.text('owntalk-sticker-greeting.png'), findsNothing);
      expect(find.byKey(const Key('chat-clock-109')), findsOneWidget);
      await tester.tap(sticker);
      final use = find.byKey(const Key('use-sticker-in-message'));
      await _pumpUntil(tester, () => use.hitTestable().evaluate().isNotEmpty);
      await tester.tap(use);
      await _pumpUntil(
        tester,
        () => find
            .byKey(const Key('composer-sticker-preview'))
            .evaluate()
            .isNotEmpty,
      );
      expect(harness.attachmentUploadStarted, isEmpty);
    } finally {
      await _unmountComposer(tester);
    }
  });
  for (final outcome in ['queued', 'reply changed', 'failed']) {
    testWidgets(
      'a quoted sticker keeps the correct composer reply when $outcome',
      (tester) async {
        if (!Platform.isAndroid && !Platform.isIOS) {
          _galleryWindow(tester, const Size(410, 840));
        }
        final supportsCaption = outcome != 'reply changed';
        final harness = (await tester.runAsync(
          () => _ComposerHarness.create(caption: supportsCaption),
        ))!;
        _addHarnessTearDown(tester, harness);
        await tester.runAsync(harness.seedReplyMessage);
        if (outcome == 'reply changed') {
          await tester.runAsync(() async {
            final table = harness.database.cachedChatMessages;
            final first = await (harness.database.select(
              table,
            )..where((message) => message.messageId.equals(109))).getSingle();
            final second = first.copyWith(
              messageId: 108,
              timestamp: first.timestamp - 15,
              referenceId: 'second',
              displayText: 'Second reply target',
              rawJson: jsonEncode({
                ...jsonDecode(first.rawJson) as Map<String, dynamic>,
                'id': 108,
                'timestamp': first.timestamp - 15,
                'referenceId': 'second',
                'message': 'Second reply target',
              }),
            );
            await harness.database.into(table).insert(second);
          });
          expect(tester.takeException(), isNull);
        }
        final library = StickerLibrary(directory: harness.attachmentRoot);
        addTearDown(library.dispose);
        final entry = (await tester.runAsync(
          () => library.save(AccountId.parse(harness.account.id), tinyPng),
        ))!;
        final hold = Completer<void>();
        try {
          await tester.pumpWidget(
            harness.app(
              wrapInScaffold: true,
              overrides: [stickerLibraryProvider.overrideWithValue(library)],
            ),
          );
          await _selectCompactTestReply(tester);
          await _openStickerTestDrawer(tester);
          final sticker = find.byKey(ValueKey(entry.id));
          final action = find.descendant(
            of: sticker,
            matching: find.byType(InkWell),
          );
          await _pumpUntil(
            tester,
            () =>
                action.evaluate().isNotEmpty &&
                tester.widgetList<InkWell>(action).first.onTap != null,
          );
          harness.admissionHold.add(hold);
          await tester.tap(sticker);
          await _pumpUntil(tester, () => sticker.evaluate().isEmpty);
          final preview = find.byKey(const Key('composer-sticker-preview'));
          expect(preview, findsOneWidget);
          expect(harness.attachmentUploadStarted, isEmpty);
          await tester.enterText(
            find.byKey(const Key('chat-composer')),
            'Sticker caption',
          );
          await tester.pump();
          if (!supportsCaption) {
            expect(find.textContaining('Your text will stay'), findsOneWidget);
          }
          await tester.tap(find.byKey(const Key('send-message-gesture')));
          final confirm = find.byKey(
            const Key('confirm-separate-sticker-reply'),
          );
          await _pumpUntil(
            tester,
            () => confirm.hitTestable().evaluate().isNotEmpty,
          );
          await tester.tap(confirm);
          await tester.pump();
          final banner = find.byKey(const Key('chat-reply-banner'));
          expect(banner, findsOneWidget);
          if (outcome == 'reply changed') {
            final second = find.byKey(const Key('chat-message-target-108'));
            await tester.runAsync(
              () =>
                  (harness.database.update(harness.database.chatScopes)..where(
                        (scope) =>
                            scope.roomToken.equals(harness.conversation.token),
                      ))
                      .write(
                        const ChatScopesCompanion(
                          historyCursor: Value('108'),
                          futureCursor: Value('109'),
                          blocksJson: Value('[["108","109"]]'),
                        ),
                      ),
            );
            await _pumpUntil(
              tester,
              () => second.hitTestable().evaluate().isNotEmpty,
            );
            await tester.longPress(second);
            await _pumpTransition(tester);
            await tester.tap(find.byKey(const Key('message-action-reply')));
            await _pumpTransition(tester);
          }
          harness.admissionRefused = outcome == 'failed';
          hold.complete();
          if (outcome == 'failed') {
            await _pumpUntil(
              tester,
              () => find.text('Could not send sticker').evaluate().isNotEmpty,
            );
            expect(harness.finalizedMetadata, isEmpty);
            expect(banner, findsOneWidget);
            expect(preview, findsOneWidget);
            expect(
              tester
                  .widget<TextField>(find.byKey(const Key('chat-composer')))
                  .controller!
                  .text,
              'Sticker caption',
            );
            await tester.tap(find.byKey(const Key('remove-composer-sticker')));
            await tester.pump();
            expect(preview, findsNothing);
            expect(harness.finalizedMetadata, isEmpty);
            harness.admissionRefused = false;
            await _pumpUntil(
              tester,
              () => find.byType(SnackBar).evaluate().isEmpty,
            );
          } else {
            await _pumpUntil(
              tester,
              () => harness.finalizedMetadata.isNotEmpty,
            );
            expect(harness.finalizedMetadata.single['replyTo'], 109);
            expect(
              harness.finalizedMetadata.single['caption'],
              supportsCaption ? 'Sticker caption' : isNull,
            );
            expect(preview, findsNothing);
            expect(
              tester
                  .widget<TextField>(find.byKey(const Key('chat-composer')))
                  .controller!
                  .text,
              supportsCaption ? isEmpty : 'Sticker caption',
            );
            expect(banner, outcome == 'queued' ? findsNothing : findsOneWidget);
          }
          await _typeAndSend(tester, 'Next text');
          await _pumpUntil(tester, () => harness.sentMessages.isNotEmpty);
          expect(harness.sentMessages, ['Next text']);
          expect(harness.chatSendFields.single['replyTo'], switch (outcome) {
            'queued' => null,
            'reply changed' => '108',
            _ => '109',
          });
        } finally {
          if (!hold.isCompleted) hold.complete();
          await _unmountComposer(tester);
        }
      },
      variant: const TargetPlatformVariant({TargetPlatform.android}),
    );
  }

  for (final mode in [
    'dragging',
    'cancel placement',
    'quick attach',
    'retry',
    'old server',
    'no file sharing',
    'permission denied',
  ]) {
    final quickAttach = [
      'quick attach',
      'retry',
      'permission denied',
    ].contains(mode);
    testWidgets(
      'placing a sticker with $mode keeps the message timeline intact',
      (tester) async {
        if (!Platform.isAndroid && !Platform.isIOS) {
          _galleryWindow(tester, const Size(410, 840));
        }
        final harness = (await tester.runAsync(_ComposerHarness.create))!;
        var senderClosed = false;
        addTearDown(() async {
          if (!senderClosed) await tester.runAsync(harness.close);
        });
        await tester.runAsync(harness.seedReplyMessage);
        final library = StickerLibrary(directory: harness.attachmentRoot);
        addTearDown(library.dispose);
        final account = AccountId.parse(harness.account.id);
        final entry = (await tester.runAsync(
          () => library.save(account, tinyPng),
        ))!;
        final reads = <http.Request>[], writes = <http.Request>[];
        const existingId = '57ea1656-baed-4435-a956-a37315423478';
        final existing = {
          'id': existingId,
          'targetId': 109,
          'digest': entry.id,
          'authorId': 'other',
          'createdAt': 15,
          'canEdit': false,
          'x': .5,
          'y': .5,
          'scale': .1,
          'rotation': 70,
        };
        final layers = <String, Map<String, dynamic>>{
          if (mode == 'dragging') existingId: Map.of(existing),
        };
        var imageReads = 0;
        final room = harness.conversation.token;
        final api = HttpNextcloudApi(
          client: MockClient((request) async {
            final path = request.url.path;
            if (path.endsWith('/cloud/capabilities')) {
              final capabilities = mode == 'no file sharing'
                  ? capabilitiesJson(attachments: {'allowed': false})
                  : _attachmentCapabilities(false);
              final ocs = capabilities['ocs']! as Map<String, Object?>;
              final data = ocs['data']! as Map<String, Object?>;
              (data['capabilities']!
                      as Map<String, Object?>)['owntalk_extensions'] =
                  ownTalkCapabilityJson(
                    features: [
                      mode == 'old server'
                          ? 'chat.stickerPlacements'
                          : 'chat.stickerLayers',
                    ],
                  );
              return http.Response(jsonEncode(capabilities), 200);
            }
            if (request.method == 'GET' &&
                (path.endsWith('/room/$room/sticker-layers') ||
                    path.endsWith('/room/$room/stickers'))) {
              reads.add(request);
              return ocsResponse(200, {'items': layers.values.toList()});
            }
            if (path.contains('/room/$room/sticker-layers/109/')) {
              final id = request.url.pathSegments.last;
              if (request.method == 'PUT') {
                writes.add(request);
                if (mode == 'permission denied') return ocsResponse(403, {});
                final body = jsonDecode(request.body) as Map<String, dynamic>;
                final item = layers.putIfAbsent(
                  id,
                  () => {
                    'id': id,
                    'targetId': 109,
                    'authorId': 'alice',
                    'createdAt': 1600000000,
                    'canEdit': true,
                    for (final key in ['digest', 'x', 'y', 'scale', 'rotation'])
                      key: body[key],
                  },
                );
                if (mode == 'retry' && writes.length == 1) {
                  throw http.ClientException('Response lost after the write');
                }
                return ocsResponse(200, item);
              }
              if (request.method == 'GET' && layers.containsKey(id)) {
                imageReads++;
                return ocsResponse(200, {
                  'digest': layers[id]!['digest'],
                  'png': base64Encode(tinyPng),
                });
              }
            }
            if (request.method == 'GET' && path.endsWith('/chat/$room')) {
              return http.Response('', 304);
            }
            return http.Response('', 404);
          }),
        );
        addTearDown(api.close);
        await tester.pumpWidget(
          harness.app(
            wrapInScaffold: true,
            overrides: [
              nextcloudApiProvider.overrideWithValue(api),
              stickerLibraryProvider.overrideWithValue(library),
            ],
          ),
        );
        final bubble = find.byKey(const Key('chat-message-target-109'));
        await _pumpUntil(
          tester,
          () => reads.isNotEmpty && bubble.hitTestable().evaluate().isNotEmpty,
        );
        if (mode == 'old server') {
          await tester.longPress(bubble);
          await _pumpTransition(tester);
          expect(
            find.byKey(const Key('place-sticker-on-message')),
            findsNothing,
          );
          expect(find.byKey(const Key('sticker-drop-109')), findsNothing);
          Navigator.of(tester.element(bubble)).pop();
          await _pumpTransition(tester);
          await _openStickerTestDrawer(tester);
          final tile = find.byKey(ValueKey(entry.id));
          await _pumpUntil(
            tester,
            () => tile.hitTestable().evaluate().isNotEmpty,
          );
          await tester.tap(tile);
          await _pumpUntil(
            tester,
            () => find
                .byKey(const Key('composer-sticker-preview'))
                .evaluate()
                .isNotEmpty,
          );
          expect(writes, isEmpty);
          expect(harness.attachmentUploadStarted, isEmpty);
          await _unmountComposer(tester);
          return;
        }
        final composer = find.byKey(const Key('chat-composer'));
        await tester.enterText(composer, 'My unfinished message');
        await tester.pump();
        if (quickAttach) {
          await tester.longPress(bubble);
          final attach = find.byKey(const Key('place-sticker-on-message'));
          await _pumpUntil(
            tester,
            () => attach.hitTestable().evaluate().isNotEmpty,
          );
          await tester.tap(attach);
        } else {
          if (mode == 'dragging') await _selectCompactTestReply(tester);
          await _openStickerTestDrawer(tester);
        }
        final tile = find.byKey(ValueKey(entry.id));
        await _pumpUntil(
          tester,
          () => tile.hitTestable().evaluate().isNotEmpty,
        );
        if (quickAttach) {
          await tester.tap(tile);
        } else {
          final drag = await tester.startGesture(tester.getCenter(tile));
          await tester.pump(
            kLongPressTimeout + const Duration(milliseconds: 20),
          );
          final target = find.byKey(const Key('sticker-drop-109'));
          await drag.moveTo(tester.getCenter(target));
          await tester.pump();
          expect(harness.attachmentUploadStarted, isEmpty);
          // The drawer can move the bubble between hovering and dropping.
          await drag.moveTo(tester.getCenter(target));
          await drag.up();
        }
        final confirm = find.byKey(const Key('confirm-sticker-placement'));
        await _pumpUntil(
          tester,
          () => confirm.hitTestable().evaluate().isNotEmpty,
        );
        expect(writes, isEmpty);
        if (mode == 'cancel placement') {
          await tester.tap(find.widgetWithText(TextButton, 'Cancel').last);
          await _pumpTransition(tester);
          expect(writes, isEmpty);
          expect(layers, isEmpty);
          expect(
            tester.widget<TextField>(composer).controller!.text,
            'My unfinished message',
          );
          await _unmountComposer(tester);
          return;
        }
        if (mode == 'dragging') {
          final slider = tester.widget<Slider>(find.byType(Slider).last);
          slider.onChanged!(35);
          await tester.pump();
        }
        await tester.tap(confirm);
        if (mode == 'retry') {
          final retry = find.widgetWithText(SnackBarAction, 'Try again');
          await _pumpUntil(
            tester,
            () => retry.hitTestable().evaluate().isNotEmpty,
          );
          await tester.tap(retry);
        }
        if (mode == 'permission denied') {
          await _pumpUntil(
            tester,
            () =>
                find.text('Could not place the sticker.').evaluate().isNotEmpty,
          );
          expect(find.byType(SnackBarAction), findsNothing);
          expect(layers, isEmpty);
          expect(harness.attachmentUploadStarted, isEmpty);
          expect(harness.sentMessages, isEmpty);
          expect(writes, hasLength(1));
          await _unmountComposer(tester);
          return;
        }
        await _pumpUntil(
          tester,
          () => writes.length == (mode == 'retry' ? 2 : 1) && imageReads > 0,
        );
        final id = layers.keys.where((id) => id != existingId).single;
        await _pumpUntil(
          tester,
          () => find
              .byKey(ValueKey('sticker-overlay-109-$id'))
              .evaluate()
              .isNotEmpty,
        );
        if (mode == 'dragging') {
          expect(layers[existingId], existing);
          expect(
            find.byKey(const ValueKey('sticker-overlay-109-$existingId')),
            findsOneWidget,
          );
        }
        expect(find.byKey(ValueKey('sticker-overlay-109-$id')), findsOneWidget);
        expect(
          find.byKey(const Key('chat-reply-banner')),
          mode == 'dragging' ? findsOneWidget : findsNothing,
        );
        expect(
          writes.map((r) => r.url.path).toSet().single,
          '/ocs/v2.php/apps/owntalk_extensions/api/v1/room/$room/sticker-layers/109/$id',
        );
        expect(writes.map((r) => r.body).toSet(), hasLength(1));
        final values = jsonDecode(writes.first.body) as Map<String, dynamic>;
        expect(base64Decode(values['png'] as String), orderedEquals(tinyPng));
        expect(
          tester.widget<TextField>(composer).controller!.text,
          'My unfinished message',
        );
        expect(harness.uploadedAttachments, isEmpty);
        expect(harness.attachmentUploadStarted, isEmpty);
        expect(harness.sentMessages, isEmpty);
        expect(
          (await tester.runAsync(
            () =>
                harness.database.select(harness.database.attachmentJobs).get(),
          ))!,
          isEmpty,
        );
        expect(
          (await tester.runAsync(
            () => harness.database
                .select(harness.database.cachedChatMessages)
                .get(),
          ))!,
          hasLength(1),
        );
        expect(values['x'], closeTo(quickAttach ? .86 : .5, .001));
        expect(values['y'], closeTo(quickAttach ? .14 : .5, .001));
        expect(values['rotation'], mode == 'dragging' ? 35 : 0);
        expect(tester.takeException(), isNull);
        await _unmountComposer(tester);
        if (mode == 'dragging') {
          await tester.runAsync(harness.close);
          senderClosed = true;
          final recipient = (await tester.runAsync(_ComposerHarness.create))!;
          _addHarnessTearDown(tester, recipient);
          await tester.runAsync(recipient.seedReplyMessage);
          final previousReads = imageReads;
          final previousLists = reads.length;
          final transferred = layers.remove(id)!;
          await tester.pumpWidget(
            recipient.app(
              wrapInScaffold: true,
              overrides: [nextcloudApiProvider.overrideWithValue(api)],
            ),
          );
          await _pumpUntil(tester, () => reads.length > previousLists);
          expect(find.byKey(ValueKey('sticker-overlay-109-$id')), findsNothing);
          layers[id] = transferred;
          await tester.pump(const Duration(seconds: 4));
          await _pumpUntil(
            tester,
            () =>
                imageReads > previousReads &&
                find
                    .byKey(ValueKey('sticker-overlay-109-$id'))
                    .evaluate()
                    .isNotEmpty,
          );
          expect(writes, hasLength(1));
          expect(
            (await tester.runAsync(
              () => recipient.database
                  .select(recipient.database.cachedChatMessages)
                  .get(),
            ))!,
            hasLength(1),
          );
          await _unmountComposer(tester);
        }
      },
      variant: const TargetPlatformVariant({TargetPlatform.android}),
    );
  }
}

Future<void> _openStickerTestDrawer(WidgetTester tester) async {
  final button = find.byKey(const Key('open-emoji-picker'));
  await _pumpUntil(
    tester,
    () =>
        button.hitTestable().evaluate().isNotEmpty &&
        tester.widget<IconButton>(button).onPressed != null,
  );
  await tester.tap(button);
  final tab = find.byKey(const Key('composer-sticker-tab'));
  await _pumpUntil(tester, () => tab.hitTestable().evaluate().isNotEmpty);
  await tester.tap(tab);
}
