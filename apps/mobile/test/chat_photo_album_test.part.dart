part of 'chat_room_pane_test.dart';

Map<String, Object?> _albumWire(
  int index, {
  String albumId = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
  int count = 4,
}) => _layoutImageWire(100 + index)
  ..['threadId'] = 100 + index
  ..['referenceId'] = ChatPhotoAlbumReference(
    albumId: albumId,
    index: index,
    count: count,
  ).referenceId;

void _registerPhotoAlbumTests() {
  testWidgets('album stickers follow each photo into the gallery', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final image = await _solidPreview(tester, 320, 180);
    for (var index = 0; index < 5; index++) {
      final wire = _albumWire(index, count: 5);
      ((wire['messageParameters'] as Map)['file'] as Map)['path'] =
          'Talk/photo-$index.png';
      await _insertCachedMessage(database, wire, displayText: 'Photo');
    }
    final room = RoomStickerPlacements(
      (ids) async => {
        'items': [
          for (final id in ids.where((id) => [100, 101, 104].contains(id)))
            <String, dynamic>{
              'messageId': 200 + id,
              'targetId': id,
              'fileId': 912,
              'filePath': 'Talk/decoration.png',
              'x': .36,
              'y': .61,
              'scale': .3,
              'rotation': 0,
            },
        ],
      },
    );
    addTearDown(room.dispose);
    final fakes = _PictureMenuFakes(image.body);
    await tester.pumpWidget(
      app(
        home: roomScreen(),
        overrides: [
          ...fakes.overrides,
          chatMediaProvider.overrideWith((_, _) async => image),
          stickerPlacementSupportProvider.overrideWith((_, _) async => true),
          stickerPlacementsProvider.overrideWith((_, _) => room),
        ],
      ),
    );
    Finder overlay(int id) =>
        find.byKey(ValueKey('sticker-overlay-$id-${id + 200}'));
    Finder tile(int id) => find.byKey(Key('chat-image-$id-0'));
    void expectPosition(int id, Finder photo) {
      final bounds = tester.getRect(photo);
      final sticker = tester.getRect(overlay(id));
      expect(sticker.center.dx, closeTo(bounds.left + bounds.width * .36, .01));
      expect(sticker.center.dy, closeTo(bounds.top + bounds.height * .61, .01));
      expect(sticker.width, closeTo(bounds.width * .3, .01));
    }

    await _pumpUntil(
      tester,
      () => overlay(101).hitTestable().evaluate().isNotEmpty,
    );
    expect(overlay(100), findsOneWidget);
    expectPosition(100, tile(100));
    expectPosition(101, tile(101));
    expect(overlay(104), findsNothing);
    await tester.tap(overlay(101));
    await tester.pump(const Duration(milliseconds: 70));
    await tester.tap(overlay(101));
    await tester.pump();
    final restore = find.byTooltip('Show stickers again');
    expect(
      tester.getRect(tile(101)).contains(tester.getCenter(restore)),
      isTrue,
    );
    expect(overlay(101), findsNothing);
    expect(overlay(100), findsOneWidget);
    await tester.tap(restore);
    await tester.pump();
    expect(overlay(101), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('+1'));
    final next = find.byKey(const Key('chat-gallery-next'));
    await _pumpUntil(tester, () => next.hitTestable().evaluate().isNotEmpty);
    await tester.tap(next);
    await _pumpUntil(
      tester,
      () => overlay(104).hitTestable().evaluate().isNotEmpty,
    );
    await tester.pump(const Duration(milliseconds: 300));
    final current = find.ancestor(
      of: overlay(104),
      matching: find.byKey(const Key('authenticated-image-viewer')),
    );
    final photo = find.descendant(
      of: current,
      matching: find.byKey(const Key('authenticated-image-fullscreen')),
    );
    final bounds = tester.getRect(photo);
    expect(bounds.size.aspectRatio, closeTo(320 / 180, .01));
    expectPosition(104, photo);
    await tester.tap(overlay(104));
    await tester.pump(const Duration(milliseconds: 70));
    await tester.tap(overlay(104));
    await tester.pump();
    expect(bounds.contains(tester.getCenter(restore)), isTrue);
    await tester.tap(restore);
    await tester.pump();
    expect(overlay(104), findsOneWidget);

    await tester.tap(find.byKey(const Key('chat-gallery-actions')));
    await _pumpUntil(
      tester,
      () => find.byType(AuthenticatedImageGallery).evaluate().isEmpty,
    );
    StickerTargetPreview? preview;
    var received = false;
    unawaited(
      room.preview(104).then((value) {
        preview = value;
        received = true;
      }),
    );
    await _pumpUntil(tester, () => received);
    expect(preview?.size, bounds.size);
    expect(preview?.bytes, isNotEmpty);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('a right click on an album picture on desktop acts on that '
      'picture', (tester) async {
    final preview = await _solidPreview(tester, 120, 80);
    for (var index = 0; index < 4; index++) {
      final wire = _albumWire(index);
      ((wire['messageParameters']! as Map)['file']! as Map)
        ..['name'] = 'photo-$index.png'
        ..['path'] = 'Talk/photo-$index.png';
      await _insertCachedMessage(database, wire, displayText: 'Photo');
    }
    final fakes = _PictureMenuFakes(preview.body);
    await tester.pumpWidget(
      app(
        home: roomScreen(),
        overrides: [
          chatMediaProvider.overrideWith((ref, key) async => preview),
          ...fakes.overrides,
        ],
      ),
    );
    final image = find.byKey(const Key('chat-image-102-0'));
    await _pumpUntil(
      tester,
      () =>
          image.hitTestable().evaluate().isNotEmpty &&
          find.byKey(const Key('chat-image-loading-102-0')).evaluate().isEmpty,
    );
    Finder action(String name) => find.byKey(Key('message-action-$name'));

    await _rightClick(tester, tester.getCenter(image));
    expect(find.byType(BottomSheet), findsNothing);
    for (final name in [
      'copy-image',
      'save-image',
      'open-image',
      'open-file',
      'forward',
    ]) {
      expect(action(name), findsOneWidget, reason: name);
    }
    await tester.tap(action('copy-image'));
    await _pumpUntil(tester, () => fakes.clipboard.copied.isNotEmpty);
    expect(fakes.requested.single.path, endsWith('/Talk/photo-2.png'));
    await tester.pumpAndSettle();

    await _rightClick(tester, tester.getCenter(image));
    await tester.tap(action('save-image'));
    await tester.pumpAndSettle();
    expect(fakes.files.saved, ['photo-2.png']);

    await _rightClick(tester, tester.getCenter(image));
    await tester.tap(action('open-file'));
    await tester.pumpAndSettle();
    expect(fakes.opener.uris.single.path, endsWith('/Talk/photo-2.png'));

    await _rightClick(tester, tester.getCenter(image));
    await tester.tap(action('open-image'));
    await _pumpUntil(
      tester,
      () => find.byType(AuthenticatedImageGallery).evaluate().isNotEmpty,
    );
    expect(
      tester
          .widget<AuthenticatedImageGallery>(
            find.byType(AuthenticatedImageGallery),
          )
          .initialIndex,
      2,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets(
    'partial album keeps sent photos accessible inside the sending bubble',
    (tester) async {
      final jobs = StreamController<List<StoredAttachmentJob>>();
      addTearDown(jobs.close);
      for (var index = 0; index < 2; index++) {
        await _insertCachedMessage(
          database,
          _albumWire(index),
          displayText: 'Photo',
        );
      }
      await database
          .into(database.chatScopes)
          .insert(
            ChatScopesCompanion.insert(
              accountId: account.id,
              roomToken: conversation.token,
              scopeKey: 'root',
              historyCursor: '10',
              futureCursor: '103',
              lastCommonRead: '10',
              lastReadMessage: 0,
              unreadMessages: 0,
              hasHistory: false,
              futureConverged: true,
              blocksJson: '[["10","103"]]',
            ),
          );
      await tester.pumpWidget(
        app(
          home: roomScreen(),
          overrides: [
            attachmentRoomJobsProvider.overrideWith((ref, key) => jobs.stream),
            chatMediaProvider.overrideWith((ref, key) async => null),
          ],
        ),
      );
      await tester.pumpAndSettle();
      jobs.add([
        pendingAttachmentFixture(0, phase: 'completed'),
        pendingAttachmentFixture(1, phase: 'completed'),
        pendingAttachmentFixture(2, phase: 'failed'),
        pendingAttachmentFixture(3, phase: 'failed'),
      ]);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(PendingAttachmentBubble), findsOneWidget);
      expect(find.text('2 of 4 sent'), findsOneWidget);
      expect(find.byType(ChatPhotoAlbumContent), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(PendingAttachmentBubble),
          matching: find.byType(ChatPhotoAlbumContent),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('chat-message-target-100')), findsNothing);
      final gallery = tester.widget<ChatPhotoAlbumContent>(
        find.byType(ChatPhotoAlbumContent),
      );
      expect(gallery.messages.map((message) => message.messageId), [100, 101]);
      gallery.onOpenParent!(100);
      for (var frame = 0; frame < 10; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.byKey(const Key('chat-jump-not-found')), findsNothing);
      expect(
        tester
            .widget<PendingAttachmentBubble>(
              find.byType(PendingAttachmentBubble),
            )
            .highlighted,
        isTrue,
      );
      for (var index = 2; index < 4; index++) {
        await _insertCachedMessage(
          database,
          _albumWire(index),
          displayText: 'Photo',
        );
      }
      jobs.add(
        List.generate(
          4,
          (index) => pendingAttachmentFixture(index, phase: 'completed'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PendingAttachmentBubble), findsNothing);
      expect(find.byKey(const Key('chat-photo-album-100')), findsOneWidget);
      expect(
        tester
            .widget<ChatPhotoAlbumContent>(find.byType(ChatPhotoAlbumContent))
            .messages,
        hasLength(4),
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    },
  );

  test('album grouping respects sender, scope, gaps and separate sends', () {
    List<List<int>> groups(List<Map<String, Object?>> wire, {int? boundary}) =>
        groupPhotoAlbums(
          wire.map(ChatMessage.fromJson).toList(),
          canGroup: (_) => true,
          boundaryBefore: (index) => index == boundary,
        );
    expect(groups(List.generate(4, _albumWire)), [
      [0, 1, 2, 3],
    ]);
    expect(
      groups([_albumWire(1), _albumWire(2), _albumWire(3), _albumWire(0)]),
      [
        [0, 1, 2, 3],
      ],
    );
    expect(groups(List.generate(4, _albumWire), boundary: 2), [
      [0, 1],
      [2, 3],
    ]);
    expect(
      groups([
        _albumWire(0),
        _albumWire(1),
        _albumWire(2, albumId: 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb'),
        _albumWire(3, albumId: 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb'),
      ]),
      [
        [0, 1],
        [2, 3],
      ],
    );
    for (final field in ['actorId', 'actorType', 'token', 'threadId']) {
      final wire = List.generate(4, _albumWire);
      wire[2][field] = field == 'threadId' ? 50 : 'other';
      expect(groups(wire), [
        [0, 1],
      ], reason: field);
    }
    expect(
      ChatPhotoAlbumReference.tryParse('otg1.${'a' * 32}.0004.0004'),
      isNull,
    );
    expect(
      () => ChatReferenceId.parse('otg1.${'a' * 32}.0004.0004'),
      throwsA(isA<TalkProtocolException>()),
    );
    expect(
      ChatReferenceId.parse(_albumWire(0)['referenceId']).value,
      _albumWire(0)['referenceId'],
    );
  });

  for (final width in [390.0, 1100.0]) {
    testWidgets('four received photos form one album at width $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (var index = 0; index < 4; index++) {
        await _insertCachedMessage(
          database,
          index == 1
              ? (_albumWire(index)..['message'] = '{file}\nSecond caption')
              : _albumWire(index),
          displayText: 'Photo',
        );
      }
      await tester.pumpWidget(
        app(
          home: roomScreen(),
          overrides: [
            chatMediaProvider.overrideWith(
              (ref, key) async => throw const ChatMediaRepositoryException(
                ChatMediaRepositoryError.unavailable,
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('chat-photo-album-100')), findsOneWidget);
      expect(find.textContaining('Second caption'), findsOneWidget);
      expect(find.byKey(const Key('chat-message-target-100')), findsOneWidget);
      expect(find.byKey(const Key('chat-message-target-101')), findsNothing);
      expect(find.byKey(const Key('chat-message-target-103')), findsNothing);
      expect(find.byKey(const Key('chat-image-error-103-0')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    });
  }
}
