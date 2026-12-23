part of 'room_details_screen_test.dart';

void _registerParticipantListTests() {
  for (final section in ['participants', 'sip-dial-in']) {
    testWidgets('a failed load below the fold is not an unhandled error: '
        '$section', (tester) async {
      final capable = await withCapabilities({'sip-support'});
      final room = await _insertConversation(
        database,
        account,
        overrides: {'participantType': 2, 'sipEnabled': 1},
      );
      final failing = section == 'participants'
          ? '/participants'
          : '/signaling/settings';
      var failures = 0;
      await openDetails(
        tester,
        forAccount: capable,
        forConversation: room,
        client: MockClient((request) async {
          if (request.url.path.endsWith(failing)) {
            failures++;
            throw http.ClientException('offline');
          }
          if (request.url.path.endsWith('/participants')) {
            return _ocsSuccess();
          }
          return _signalingSettingsSuccess('');
        }),
        height: 500,
      );
      final key = Key('room-details-$section');
      final target = find.byKey(key);
      expect(find.byKey(key, skipOffstage: false), findsNothing);

      await _pumpUntil(tester, () => failures > 0);
      await tester.runAsync(() => accounts.getAccount(account.id));
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.scrollUntilVisible(
        target,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await _pumpUntil(
        tester,
        () => find
            .byKey(
              Key(
                section == 'participants'
                    ? 'room-details-retry'
                    : 'room-details-sip-instructions-error',
              ),
            )
            .evaluate()
            .isNotEmpty,
      );
      expect(failures, 1);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    });
  }

  for (final attributes in [8, 8 | 16]) {
    testWidgets(
      'channel members skip the restricted list, attributes=$attributes',
      (tester) async {
        final channel = await _insertConversation(
          database,
          account,
          overrides: {
            'attributes': attributes,
            'participantType': 3,
            'canLeaveConversation': attributes == 8,
          },
        );
        var requests = 0;
        await openDetails(
          tester,
          forAccount: account,
          forConversation: channel,
          client: MockClient((request) async {
            if (request.url.path.endsWith('/participants')) requests++;
            return _ocsFailure(403);
          }),
        );
        await tester.runAsync(() => accounts.getAccount(account.id));
        await tester.pump();
        expect(requests, 0);
        expect(
          find.byKey(const Key('room-details-participants')),
          findsNothing,
        );
        expect(find.byKey(const Key('room-details-retry')), findsNothing);
        expect(
          find.byKey(const Key('room-details-leave')),
          attributes == 8 ? findsOneWidget : findsNothing,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets('a channel moderator still sees the participant list', (
    tester,
  ) async {
    final channel = await _insertConversation(
      database,
      account,
      overrides: {'attributes': 8 | 16, 'participantType': 2},
    );
    await openDetails(
      tester,
      forAccount: account,
      forConversation: channel,
      client: participantsClient(_moderationParticipants()),
    );
    await _pumpUntil(
      tester,
      () => find.byKey(const Key('room-participant-3')).evaluate().isNotEmpty,
    );
    expect(find.byKey(const Key('room-participant-menu-3')), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('classified rooms offer local invitations only', (tester) async {
    final owner = await withCapabilities({
      'email-csv-import',
      'breakout-rooms-v1',
      'listable-rooms',
      'clear-history',
      'conversation-permissions',
      'mention-permissions',
    });
    final room = await _insertConversation(
      database,
      owner,
      overrides: {'attributes': 4, 'isSensitive': true},
    );
    await openDetails(
      tester,
      forAccount: owner,
      forConversation: room,
      client: MockClient((request) async {
        if (request.url.path.endsWith('/autocomplete/get')) {
          return _ocsSuccess([
            for (final source in [
              'emails',
              'phones',
              'federated_users',
              'users',
            ])
              {'source': source, 'id': source, 'label': source},
          ]);
        }
        return _ocsSuccess();
      }),
    );
    for (final key in [
      'guests-toggle',
      'listable',
      'breakout',
      'email-invitations',
      'default-permissions',
      'mention-permissions',
    ]) {
      expect(find.byKey(Key('room-details-$key')), findsNothing);
    }
    expect(find.byKey(const Key('room-details-clear-history')), findsOneWidget);
    await tester.tap(find.byKey(const Key('room-details-add-participant')));
    await _pumpUntil(
      tester,
      () =>
          find.byKey(const Key('add-participant-users')).evaluate().isNotEmpty,
    );
    for (final source in ['emails', 'phones', 'federated_users']) {
      expect(find.byKey(Key('add-participant-$source')), findsNothing);
    }
    await tester.tap(find.text('Cancel'));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'large participant list builds lazily and moderates the last row',
    (tester) async {
      var promoted = false;
      var listRequests = 0;
      List<Map<String, Object?>> participants() => [
        for (var id = 1; id <= 80; id++)
          _participantJson(
            attendeeId: id,
            actorId: 'synthetic-$id',
            displayName: 'Participant $id',
            participantType: id == 80 && promoted ? 2 : 3,
          ),
      ];
      final client = MockClient((request) async {
        if (request.url.path.endsWith('/participants')) {
          listRequests++;
          return _ocsSuccess(participants());
        }
        if (request.method == 'POST' &&
            request.url.path.endsWith('/moderators')) {
          expect(request.url.queryParameters['attendeeId'], '80');
          promoted = true;
          return _ocsSuccess();
        }
        return http.Response('', 404);
      });

      await openDetails(
        tester,
        forAccount: account,
        forConversation: conversation,
        client: client,
      );
      final listFinder = find.byKey(const Key('room-details-participant-list'));
      await _pumpUntil(tester, () => listFinder.evaluate().isNotEmpty);

      final list = tester.widget<ListView>(listFinder);
      expect(list.childrenDelegate, isA<SliverChildBuilderDelegate>());
      expect(
        find.byKey(const Key('room-participant-80')),
        findsNothing,
        reason: 'off-screen participants must not be built up front',
      );

      await _scrollToParticipant(tester, listFinder, 80);
      await tester.tap(find.byKey(const Key('room-participant-menu-80')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('room-participant-80-promote')));
      await _pumpUntil(tester, () => promoted && listRequests == 2);
      await _pumpUntil(
        tester,
        () =>
            listFinder.evaluate().isNotEmpty &&
            find.byKey(const Key('room-participant-1')).evaluate().isNotEmpty,
      );

      await _scrollToParticipant(tester, listFinder, 80);
      await tester.tap(find.byKey(const Key('room-participant-menu-80')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('room-participant-80-demote')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('room-participant-80-promote')),
        findsNothing,
      );
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}

Future<void> _scrollToParticipant(
  WidgetTester tester,
  Finder listFinder,
  int attendeeId,
) async {
  await tester.scrollUntilVisible(
    find.byKey(Key('room-participant-$attendeeId')),
    600,
    scrollable: find.descendant(
      of: listFinder,
      matching: find.byType(Scrollable),
    ),
  );
}
