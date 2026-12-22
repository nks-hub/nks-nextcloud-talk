part of 'chat_composer_integration_test.dart';

void _registerClipboardOfferComposerTests() {
  Future<({_ComposerHarness harness, FakeClipboardImageSource clipboard})>
  pumpWithClipboardImage(
    WidgetTester tester, {
    FakeOwnTalkServer? ownTalk,
    bool seedReply = false,
    int maximumSourceBytes = durableAttachmentDefaultMaximumBytes,
  }) async {
    ClipboardImageOffer.debugForgetHandledClip();
    final clipboard = FakeClipboardImageSource()
      ..copyImage('clip-1', _animatedGif);
    final harness = (await tester.runAsync(
      () => _ComposerHarness.create(
        ownTalk: ownTalk,
        maximumSourceBytes: maximumSourceBytes,
      ),
    ))!;
    _addHarnessTearDown(tester, harness);
    if (seedReply) {
      await tester.runAsync(harness.seedReplyMessage);
    }
    await tester.pumpWidget(
      harness.app(
        overrides: [
          clipboardImageSourceProvider.overrideWithValue(clipboard),
          clipboardOfferMemoryProvider.overrideWithValue(
            ClipboardOfferMemory(directory: harness.attachmentRoot),
          ),
          if (ownTalk != null) ...[
            ownTalkSettingsStoreProvider.overrideWith(
              (ref) =>
                  Future<OwnTalkSettingsStore>.error(StateError('no store')),
            ),
            appLifecycleResumeEventsProvider.overrideWithValue(
              const Stream<void>.empty(),
            ),
          ],
        ],
      ),
    );
    await _pumpUntil(
      tester,
      () => find.byType(ChatMediaComposer).evaluate().isNotEmpty,
    );
    await _pumpUntil(
      tester,
      () =>
          find.byKey(const Key('clipboard-image-offer')).evaluate().isNotEmpty,
    );
    await _pumpTransition(tester);
    return (harness: harness, clipboard: clipboard);
  }

  testWidgets(
    'Escape in the draft dismisses the clipboard offer before the reply',
    (tester) async {
      final (:harness, :clipboard) = await pumpWithClipboardImage(
        tester,
        seedReply: true,
      );
      final bubble = find.byKey(const Key('chat-message-target-109'));
      final field = find.byKey(const Key('chat-composer'));
      final tile = find.byKey(const Key('clipboard-image-offer'));
      final reply = find.byKey(const Key('chat-reply-banner'));
      final picker = find.byKey(const Key('inline-emoji-panel'));
      await _pumpUntil(tester, () => bubble.evaluate().isNotEmpty);
      await tester.longPress(bubble);
      await _pumpTransition(tester);
      await tester.tap(find.byKey(const Key('message-action-reply')));
      await _pumpTransition(tester);
      await tester.enterText(field, 'unfinished');
      await _openEmojiPanel(tester);
      expect(picker, findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _pumpTransition(tester);
      expect(picker, findsNothing);
      expect(reply, findsOneWidget);
      expect(tile, findsOneWidget);

      unawaited(
        showDialog<void>(
          context: tester.element(field),
          builder: (_) => const AlertDialog(content: Text('Dialog')),
        ),
      );
      await _pumpTransition(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _pumpTransition(tester);
      expect(find.byType(AlertDialog), findsNothing);
      expect(tile, findsOneWidget);
      expect(reply, findsOneWidget);

      await tester.tap(field);
      await tester.pump();
      final focus = tester.widget<TextField>(field).focusNode!;
      expect(focus.hasPrimaryFocus, isTrue);
      final menu = find.byType(AdaptiveTextSelectionToolbar);
      await tester.tapAt(
        tester.getTopLeft(find.text('unfinished')) + const Offset(20, 8),
        buttons: kSecondaryButton,
        kind: PointerDeviceKind.mouse,
      );
      await _pumpTransition(tester);
      expect(menu, findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _pumpTransition(tester);
      expect(menu, findsNothing);
      expect(tile, findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _pumpTransition(tester);
      expect(tile, findsNothing);
      expect(reply, findsOneWidget);
      expect(focus.hasPrimaryFocus, isTrue);
      expect(_composer(tester).text, 'unfinished');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _pumpTransition(tester);
      expect(reply, findsNothing);
      expect(_composer(tester).text, 'unfinished');

      clipboard.copyImage('clip-2', _animatedGif);
      await _pumpUntil(tester, () => tile.evaluate().isNotEmpty);
      await _pumpTransition(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _pumpTransition(tester);
      expect(tile, findsNothing);
      expect(_composer(tester).text, 'unfinished');
      expect(harness.sentMessages, isEmpty);
      expect(harness.attachmentUploadStarted, isEmpty);
      await _unmountComposer(tester);
    },
    timeout: const Timeout(Duration(seconds: 30)),
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets(
    'the clipboard thumbnail puts the image into the composer to wait for '
    'a caption',
    (tester) async {
      final (:harness, :clipboard) = await pumpWithClipboardImage(tester);
      final controller = tester
          .widget<ChatMediaComposer>(find.byType(ChatMediaComposer))
          .controller!;

      await tester.tap(find.byKey(const Key('clipboard-image-offer-attach')));
      await _pumpUntil(tester, () => controller.hasPreparedAttachment);
      await _pumpTransition(tester);
      expect(find.byKey(const Key('clipboard-image-offer')), findsNothing);
      expect(harness.attachmentUploadStarted, isEmpty);

      // A newer clip stays unread while a file already waits here.
      clipboard.copyImage('clip-2', _animatedGif);
      await _pumpTransition(tester);
      expect(find.byKey(const Key('clipboard-image-offer')), findsNothing);
      expect(clipboard.reads, 1);
      await tester.enterText(find.byKey(const Key('chat-composer')), 'caption');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await _pumpTransition(tester);
      expect(controller.hasPreparedAttachment, isTrue);
      expect(_composer(tester).text, 'caption');
      expect(tester.takeException(), isNull);
      await _unmountComposer(tester);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  testWidgets(
    'the floating tile moves neither the field nor a message, and a message '
    'beside it still takes its tap',
    (tester) async {
      ClipboardImageOffer.debugForgetHandledClip();
      final clipboard = FakeClipboardImageSource();
      final harness = (await tester.runAsync(_ComposerHarness.create))!;
      _addHarnessTearDown(tester, harness);
      await tester.runAsync(harness.seedReplyMessage);
      await tester.pumpWidget(
        harness.app(
          overrides: [
            clipboardImageSourceProvider.overrideWithValue(clipboard),
            clipboardOfferMemoryProvider.overrideWithValue(
              ClipboardOfferMemory(directory: harness.attachmentRoot),
            ),
          ],
        ),
      );
      final bubble = find.byKey(const Key('chat-message-target-109'));
      final field = find.byKey(const Key('chat-composer'));
      await _pumpUntil(
        tester,
        () =>
            bubble.evaluate().isNotEmpty &&
            find.byType(ChatMediaComposer).evaluate().isNotEmpty,
      );
      await tester.tap(field);
      await _pumpTransition(tester);
      final fieldRect = tester.getRect(field);
      final bubbleRect = tester.getRect(bubble);

      clipboard.copyImage('clip-1', _animatedGif);
      final tile = find.byKey(const Key('clipboard-image-offer'));
      await _pumpUntil(tester, () => tile.evaluate().isNotEmpty);
      await _pumpTransition(tester);
      expect(tester.getRect(field), fieldRect);
      expect(tester.getRect(bubble), bubbleRect);
      expect(
        tester.getRect(tile).bottom,
        lessThanOrEqualTo(fieldRect.top - 8),
        reason: 'the tile stays clear of the composer',
      );

      await tester.longPress(bubble);
      await _pumpTransition(tester);
      expect(find.byKey(const Key('message-action-reply')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _unmountComposer(tester);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  testWidgets(
    'the card leaves the quick emoji slot as it is',
    (tester) async {
      await pumpWithClipboardImage(
        tester,
        ownTalk: FakeOwnTalkServer()
          ..setExternally({'composer.quickEmoji': '\u{1F44D}'}),
      );
      await _pumpUntil(
        tester,
        () => find.byKey(const Key('send-quick-emoji')).evaluate().isNotEmpty,
      );
      // The card's send is the only primary action while the field is empty.
      expect(find.byKey(const Key('clipboard-image-offer')), findsOneWidget);
      expect(find.byKey(const Key('send-message')), findsNothing);
      expect(tester.takeException(), isNull);
      await _unmountComposer(tester);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  testWidgets(
    'send on the clipboard card uploads the image once',
    (tester) async {
      final (:harness, :clipboard) = await pumpWithClipboardImage(tester);

      await tester.tap(find.byKey(const Key('clipboard-image-offer-send')));
      await _pumpUntil(tester, () => harness.finalizedFileNames.isNotEmpty);
      await _pumpTransition(tester);

      expect(harness.uploadedAttachments.single, _animatedGif);
      expect(harness.finalizedFileNames.single, startsWith('screenshot-'));
      expect(find.byKey(const Key('clipboard-image-offer')), findsNothing);
      expect(clipboard.reads, 1);
      expect(tester.takeException(), isNull);
      await _unmountComposer(tester);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  testWidgets(
    'send on the clipboard card sends nothing when the image cannot be '
    'prepared, and the typed text stays',
    (tester) async {
      final (:harness, :clipboard) = await pumpWithClipboardImage(
        tester,
        maximumSourceBytes: 16,
      );
      final field = find.byKey(const Key('chat-composer'));
      await tester.enterText(field, 'caption');
      await _pumpTransition(tester);

      await tester.tap(find.byKey(const Key('clipboard-image-offer-send')));
      for (var round = 0; round < 10; round++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(clipboard.reads, 1);
      expect(harness.chatSendStarted, isEmpty);
      expect(harness.attachmentUploadStarted, isEmpty);
      expect(tester.widget<TextField>(field).controller!.text, 'caption');
      await _unmountComposer(tester);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );

  testWidgets(
    'an image pasted with Ctrl+V is not offered again once it went out',
    (tester) async {
      staleModifierRepair.attach();
      final (:harness, :clipboard) = await pumpWithClipboardImage(tester);
      // The plugin hands the image over as bytes, except on Windows, where
      // it passes a file it deletes after reading.
      final pasted = File('${harness.attachmentRoot.path}/pasted.gif');
      const pasteboard = MethodChannel('pasteboard');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        pasteboard,
        (call) async {
          if (call.method != 'image') {
            return null;
          }
          if (!Platform.isWindows) {
            return _animatedGif;
          }
          pasted.writeAsBytesSync(_animatedGif);
          return pasted.path;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          pasteboard,
          null,
        ),
      );
      final controller = tester
          .widget<ChatMediaComposer>(find.byType(ChatMediaComposer))
          .controller!;

      await tester.tap(find.byKey(const Key('chat-composer')));
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await _pumpUntil(tester, () => controller.hasPreparedAttachment);
      await _pumpTransition(tester);
      expect(find.byKey(const Key('clipboard-image-offer')), findsNothing);

      await _pumpUntil(tester, () => _sendButtonEnabled(tester));
      await tester.tap(find.byKey(const Key('send-message-gesture')));
      await _pumpUntil(tester, () => harness.finalizedFileNames.isNotEmpty);
      await _pumpTransition(tester);
      await _pumpTransition(tester);
      expect(harness.uploadedAttachments.single, _animatedGif);
      expect(
        find.byKey(const Key('clipboard-image-offer')),
        findsNothing,
        reason: 'the clip went out with Ctrl+V',
      );
      expect(clipboard.reads, 1);
      expect(tester.takeException(), isNull);
      await _unmountComposer(tester);
    },
    timeout: const Timeout(Duration(seconds: 30)),
  );
}
