part of 'chat_composer_integration_test.dart';

void _registerReplyStickerTests() {
  for (final mode in [
    'cancel',
    'place',
    'photo',
    'retry',
    'permission denied',
    'legacy',
  ]) {
    testWidgets(
      'selecting a saved sticker while replying: $mode',
      (tester) async {
        // A real keyboard reports insets at the phone's actual pixel ratio.
        if (!Platform.isAndroid && !Platform.isIOS) {
          _galleryWindow(tester, const Size(410, 840));
        }
        final harness = (await tester.runAsync(_ComposerHarness.create))!;
        _addHarnessTearDown(tester, harness);
        await tester.runAsync(harness.seedReplyMessage);
        final library = StickerLibrary(directory: harness.attachmentRoot);
        addTearDown(library.dispose);
        final entry = (await tester.runAsync(
          () => library.save(AccountId.parse(harness.account.id), tinyPng),
        ))!;
        final room = harness.conversation.token;
        final puts = <http.Request>[];
        final api = HttpNextcloudApi(
          client: MockClient((request) async {
            final path = request.url.path;
            if (path.endsWith('/cloud/capabilities')) {
              final capabilities = _attachmentCapabilities(false);
              final data = (capabilities['ocs'] as Map)['data'] as Map;
              if (mode != 'legacy' && mode != 'photo' && mode != 'retry') {
                final spreed = (data['capabilities'] as Map)['spreed'] as Map;
                (spreed['config'] as Map)['attachments'] = {'allowed': false};
              }
              (data['capabilities']
                  as Map)['owntalk_extensions'] = ownTalkCapabilityJson(
                features: [if (mode != 'legacy') 'chat.stickerLayers'],
              );
              return http.Response(jsonEncode(capabilities), 200);
            }
            if (path.endsWith('/room/$room/sticker-layers')) {
              return ocsResponse(200, {'items': []});
            }
            if (path.contains('/room/$room/sticker-layers/109/')) {
              if (request.method == 'PUT') {
                puts.add(request);
                if (mode == 'retry' && puts.length == 1) {
                  return ocsResponse(503, {});
                }
                if (mode == 'permission denied') return ocsResponse(403, {});
                final obj = jsonDecode(request.body) as Map<String, dynamic>;
                return ocsResponse(200, {
                  'id': request.url.pathSegments.last,
                  'targetId': 109,
                  'authorId': 'alice',
                  'createdAt': 1600000000,
                  'canEdit': true,
                  for (final k in ['digest', 'x', 'y', 'scale', 'rotation'])
                    k: obj[k],
                });
              }
              if (request.method == 'GET' && puts.isNotEmpty) {
                return ocsResponse(200, {
                  'digest': (jsonDecode(puts.last.body) as Map)['digest'],
                  'png': base64Encode(tinyPng),
                });
              }
            }
            if (path.endsWith('/chat/$room')) return http.Response('', 304);
            return http.Response('', 404);
          }),
        );
        addTearDown(api.close);
        try {
          await tester.pumpWidget(
            harness.app(
              wrapInScaffold: true,
              overrides: [
                nextcloudApiProvider.overrideWithValue(api),
                stickerLibraryProvider.overrideWithValue(library),
              ],
            ),
          );
          if (mode != 'retry') await _selectCompactTestReply(tester);
          final composer = find.byKey(const Key('chat-composer'));
          final draft = mode == 'photo' || mode == 'retry'
              ? ''
              : 'Keep typing this reply';
          await tester.enterText(composer, draft);
          await tester.pump();
          final media = tester
              .widget<ChatMediaComposer>(find.byType(ChatMediaComposer))
              .controller!;
          if (mode == 'photo') {
            final prepared = await tester.runAsync(
              () => media.attachImageBytes(
                tinyPng,
                mimeType: 'image/png',
                displayName: 'sample.png',
              ),
            );
            expect(prepared, isTrue);
            await _pumpUntil(tester, () => media.hasPreparedAttachment);
          }
          await _openStickerTestDrawer(tester);
          final tile = find.byKey(ValueKey(entry.id));
          await _pumpUntil(
            tester,
            () => tile.hitTestable().evaluate().isNotEmpty,
          );
          final ink = find.descendant(of: tile, matching: find.byType(InkWell));
          await _pumpUntil(
            tester,
            () =>
                ink.evaluate().isNotEmpty &&
                tester.widget<InkWell>(ink.first).onTap != null,
          );
          await tester.tap(tile);
          await _pumpUntil(tester, () => tile.evaluate().isEmpty);
          final pending = find.byKey(const Key('composer-sticker-preview'));
          if (mode == 'retry') {
            expect(pending, findsOneWidget);
            await _selectCompactTestReply(tester);
            await tester.tap(find.byKey(const Key('send-message-gesture')));
          }
          if (mode == 'legacy') {
            expect(pending, findsOneWidget);
            await tester.tap(find.byKey(const Key('send-message-gesture')));
            await _pumpTransition(tester);
            final separate = find.byKey(
              const Key('confirm-separate-sticker-reply'),
            );
            await _pumpUntil(
              tester,
              () => separate.hitTestable().evaluate().isNotEmpty,
            );
            await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
            await _pumpTransition(tester);
            expect(pending, findsOneWidget);
          } else {
            final confirm = find.byKey(const Key('confirm-sticker-placement'));
            await _pumpUntil(
              tester,
              () => confirm.hitTestable().evaluate().isNotEmpty,
            );
            expect(pending, mode == 'retry' ? findsOneWidget : findsNothing);
            expect(puts, isEmpty);
            if (mode == 'cancel') {
              Navigator.of(tester.element(confirm)).pop();
            } else {
              await tester.tap(confirm);
              await _pumpUntil(tester, () => puts.isNotEmpty);
              if (mode == 'retry') {
                final retry = find.byType(SnackBarAction);
                await _pumpUntil(
                  tester,
                  () => retry.hitTestable().evaluate().isNotEmpty,
                );
                expect(pending, findsOneWidget);
                await tester.tap(retry);
                await _pumpUntil(tester, () => pending.evaluate().isEmpty);
                expect(puts.first.url, puts.last.url);
                expect(puts.last.body, puts.first.body);
              }
              if (mode == 'permission denied') {
                await _pumpUntil(
                  tester,
                  () => find
                      .text('Could not place the sticker.')
                      .evaluate()
                      .isNotEmpty,
                );
              }
            }
            await _pumpTransition(tester);
            expect(
              puts,
              hasLength(switch (mode) {
                'retry' => 2,
                'cancel' => 0,
                _ => 1,
              }),
            );
          }
          expect(_composer(tester).text, draft);
          expect(
            find.byKey(const Key('chat-reply-banner')),
            mode == 'retry' ? findsNothing : findsOneWidget,
          );
          if (mode == 'photo') expect(media.hasPreparedAttachment, isTrue);
          expect(harness.attachmentUploadStarted, isEmpty);
          expect(harness.finalizedMetadata, isEmpty);
          expect(harness.sentMessages, isEmpty);
          expect(tester.takeException(), isNull);
        } finally {
          await _unmountComposer(tester);
        }
      },
      variant: const TargetPlatformVariant({TargetPlatform.android}),
    );
  }
}
