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

  for (final quickAttach in [false, true]) {
    testWidgets(
      'placing a sticker by ${quickAttach ? "quick attach" : "dragging"} replies with a confirmed PNG',
      (tester) async {
        if (!Platform.isAndroid && !Platform.isIOS) {
          _galleryWindow(tester, const Size(410, 840));
        }
        final harness = (await tester.runAsync(_ComposerHarness.create))!;
        _addHarnessTearDown(tester, harness);
        await tester.runAsync(harness.seedReplyMessage);
        final library = StickerLibrary(directory: harness.attachmentRoot);
        addTearDown(library.dispose);
        final account = AccountId.parse(harness.account.id);
        final entry = (await tester.runAsync(
          () => library.save(account, tinyPng),
        ))!;
        final reads = <http.Request>[], writes = <http.Request>[];
        final room = harness.conversation.token;
        final api = HttpNextcloudApi(
          client: MockClient((request) async {
            final path = request.url.path;
            if (path.endsWith('/cloud/capabilities')) {
              final capabilities = _attachmentCapabilities(false);
              final ocs = capabilities['ocs']! as Map<String, Object?>;
              final data = ocs['data']! as Map<String, Object?>;
              (data['capabilities']!
                      as Map<String, Object?>)['owntalk_extensions'] =
                  ownTalkCapabilityJson(features: ['chat.stickerPlacements']);
              return http.Response(jsonEncode(capabilities), 200);
            }
            if (request.method == 'GET' &&
                path.endsWith('/room/$room/stickers')) {
              reads.add(request);
              return ocsResponse(200, {'items': <Object>[]});
            }
            if (request.method == 'PUT' &&
                path.contains('/owntalk_extensions/')) {
              writes.add(request);
              return ocsResponse(200, {});
            }
            if (request.method == 'GET' && path.endsWith('/chat/$room')) {
              return http.Response('', 304);
            }
            return http.Response('', 404);
          }),
        );
        addTearDown(api.close);
        final jobs = harness.database.attachmentJobs;
        String? referenceId;
        final subscription = harness.database.select(jobs).watch().listen((
          rows,
        ) {
          for (final row in rows) {
            if (row.phase == AttachmentJobPhase.awaitingConfirmation.name) {
              referenceId = row.referenceId;
            }
          }
        });
        addTearDown(subscription.cancel);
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
        if (quickAttach) {
          await tester.longPress(bubble);
          final attach = find.byKey(const Key('place-sticker-on-message'));
          await _pumpUntil(
            tester,
            () => attach.hitTestable().evaluate().isNotEmpty,
          );
          await tester.tap(attach);
        } else {
          await _selectCompactTestReply(tester);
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
          await drag.moveTo(
            tester.getCenter(find.byKey(const Key('sticker-drop-109'))),
          );
          await tester.pump();
          expect(harness.attachmentUploadStarted, isEmpty);
          await drag.up();
        }
        await _pumpUntil(tester, () => referenceId != null);
        expect(harness.uploadedAttachments.single, orderedEquals(tinyPng));
        expect(harness.finalizedMetadata.single, {'replyTo': 109});
        expect(
          find.byKey(const Key('chat-reply-banner')),
          quickAttach ? findsNothing : findsOneWidget,
        );
        expect(writes, isEmpty);

        final token = ConversationToken.parse(room, path: r'$.room');
        final confirmation = AttachmentMessageConfirmation(
          accountId: account,
          server: ServerBase.parse(harness.account.serverUrl),
          messageId: 321,
          roomToken: token,
          referenceId: referenceId!,
          systemMessage: '',
          messageType: 'comment',
          hasFileRichObject: true,
          parentMessageId: 109,
          parentRoomToken: token,
          parentThreadId: 109,
          threadId: 109,
        );
        var reconciled = false;
        final reconciliation = harness.attachmentService.reconcileConfirmations(
          accountId: account,
          confirmations: [confirmation],
        );
        unawaited(
          reconciliation.then((_) {
            reconciled = true;
          }),
        );
        await _pumpUntil(tester, () => reconciled && writes.isNotEmpty);
        expect(
          writes.single.url.path,
          '/ocs/v2.php/apps/owntalk_extensions/api/v1/room/$room/sticker/321',
        );
        final values = jsonDecode(writes.single.body) as Map<String, dynamic>;
        expect(values['targetId'], 109);
        expect(values['x'], closeTo(quickAttach ? .86 : .5, .001));
        expect(values['y'], closeTo(quickAttach ? .14 : .5, .001));
        expect(values['rotation'], 0);
        expect(tester.takeException(), isNull);
        await _unmountComposer(tester);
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
