part of 'chat_composer_integration_test.dart';

void _registerStickerPlacementTests() {
  for (final outcome in ['queued', 'reply changed', 'failed']) {
    testWidgets(
      'a quoted sticker keeps the correct composer reply when $outcome',
      (tester) async {
        _galleryWindow(tester, const Size(410, 840));
        final harness = (await tester.runAsync(_ComposerHarness.create))!;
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
          await tester.tap(find.byKey(const Key('open-emoji-picker')));
          await _pumpTransition(tester);
          await tester.tap(find.byKey(const Key('composer-sticker-tab')));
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
            harness.admissionRefused = false;
          } else {
            await _pumpUntil(
              tester,
              () => harness.finalizedMetadata.isNotEmpty,
            );
            expect(harness.finalizedMetadata.single['replyTo'], 109);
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

  testWidgets(
    'placing a sticker replies with a PNG and waits for its confirmed message ID',
    (tester) async {
      _galleryWindow(tester, const Size(410, 840));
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
      final subscription = harness.database.select(jobs).watch().listen((rows) {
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
      await _selectCompactTestReply(tester);
      await tester.longPress(bubble);
      await _pumpTransition(tester);
      final place = find.byKey(const Key('place-sticker-on-message'));
      await tester.tap(place);
      final tile = find.byKey(ValueKey(entry.id));
      await _pumpUntil(tester, () => tile.hitTestable().evaluate().isNotEmpty);
      await tester.tap(tile);
      final canvas = find.byKey(const Key('sticker-placement-canvas'));
      await _pumpUntil(
        tester,
        () => canvas.hitTestable().evaluate().isNotEmpty,
      );
      await _pumpTransition(tester);
      final rect = tester.getRect(canvas);
      await tester.tapAt(
        rect.topLeft + Offset(rect.width * .29, rect.height * .68),
      );
      final sliders = find.byType(Slider);
      final size = tester.getRect(sliders.first),
          rotation = tester.getRect(sliders.last);
      await tester.tapAt(size.centerRight - Offset(size.width * .25, 0));
      await tester.tapAt(rotation.centerLeft + Offset(rotation.width * .25, 0));
      await tester.pump();
      final scale = tester.widget<Slider>(sliders.first).value;
      final angle = tester.widget<Slider>(sliders.last).value;
      expect(scale, greaterThan(.5));
      expect(angle, lessThan(-10));
      expect(harness.attachmentUploadStarted, isEmpty);
      await tester.tap(find.byKey(const Key('confirm-sticker-placement')));
      await _pumpUntil(tester, () => referenceId != null);
      expect(harness.uploadedAttachments.single, orderedEquals(tinyPng));
      expect(harness.finalizedMetadata.single, {'replyTo': 109});
      expect(find.byKey(const Key('chat-reply-banner')), findsOneWidget);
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
      expect(values['x'], closeTo(.29, .001));
      expect(values['y'], closeTo(.68, .001));
      expect(values['scale'], closeTo(scale, .001));
      expect(values['rotation'], closeTo(angle, .001));
      expect(tester.takeException(), isNull);
      await _unmountComposer(tester);
    },
    variant: const TargetPlatformVariant({TargetPlatform.android}),
  );
}
