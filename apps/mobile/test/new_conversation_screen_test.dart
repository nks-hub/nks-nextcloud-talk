import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/app_providers.dart';
import 'package:nextcloudtalk/data/app_database.dart';
import 'package:nextcloudtalk/features/chat/chat_participant_avatar.dart';
import 'package:nextcloudtalk/features/newconversation/new_conversation_screen.dart';
import 'package:nextcloudtalk/features/newconversation/new_conversation_service.dart';
import 'package:talk_protocol/talk_protocol.dart';

import 'accessibility_probe.dart';
import 'test_support.dart';

void main() {
  late _FakeNewConversationService service;

  setUp(() {
    service = _FakeNewConversationService();
  });

  Widget app({
    required ValueChanged<ConversationToken> onCreated,
    List<ConversationAvatarProviderKey>? avatarRequests,
    double textScale = 1,
    Locale locale = const Locale('en'),
  }) {
    return ProviderScope(
      overrides: [
        newConversationServiceProvider.overrideWithValue(service),
        participantAvatarAccountProvider.overrideWith(
          (ref, id) async => StoredAccount(
            id: id,
            serverUrl: 'https://cloud.example.invalid',
            loginName: 'user',
            serverProductName: 'Nextcloud',
            talkFeaturesJson: '[]',
            selected: false,
            createdAtMillis: 0,
          ),
        ),
        conversationAvatarProvider.overrideWith((ref, key) async {
          avatarRequests?.add(key);
          return null;
        }),
      ],
      child: localizedTestApp(
        locale: locale,
        textScale: textScale,
        home: NewConversationScreen(
          accountId: 'account-a',
          onConversationCreated: onCreated,
        ),
      ),
    );
  }

  testWidgets('searches for recipients after a debounce and lists them', (
    tester,
  ) async {
    service.searchResult = [_syntheticUser(), _syntheticGroup()];

    final avatars = <ConversationAvatarProviderKey>[];
    await tester.pumpWidget(app(onCreated: (_) {}, avatarRequests: avatars));
    await tester.enterText(find.byType(TextField), 'ali');
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pump(const Duration(milliseconds: 350));

    expect(service.lastAccountId, 'account-a');
    expect(service.lastSearchTerm, 'ali');
    expect(find.text('Alice Example'), findsOneWidget);
    expect(find.text('alice@example.invalid'), findsOneWidget);
    expect(find.text('Engineering'), findsOneWidget);
    await tester.pump();
    expect(avatars.single.account.id, 'account-a');
    expect(avatars.single.uri.pathSegments, contains('alice'));
    expect(find.byIcon(Icons.group_rounded), findsOneWidget);
  });

  testWidgets('submitting an active search reuses it and can retry', (
    tester,
  ) async {
    final searchGate = Completer<void>();
    service
      ..searchGate = searchGate
      ..searchError = const NewConversationException(
        NewConversationError.network,
      );
    addTearDown(() {
      if (!searchGate.isCompleted) {
        searchGate.complete();
      }
    });
    await tester.pumpWidget(app(onCreated: (_) {}));

    await tester.enterText(find.byType(TextField), 'ali');
    await tester.pump(const Duration(milliseconds: 350));
    expect(service.searchCalls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(service.searchCalls, 1);

    searchGate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Could not reach the server.'), findsOneWidget);

    service
      ..searchError = null
      ..searchResult = [_syntheticUser()];
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(service.searchCalls, 2);
    expect(find.text('Alice Example'), findsOneWidget);
  });

  testWidgets('shows an empty state when nothing matches', (tester) async {
    service.searchResult = const [];

    await tester.pumpWidget(app(onCreated: (_) {}));
    await tester.enterText(find.byType(TextField), 'nobody');
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('No people or groups found.'), findsOneWidget);
  });

  testWidgets('shows an error message when the search fails', (tester) async {
    service.searchError = const NewConversationException(
      NewConversationError.network,
    );

    await tester.pumpWidget(app(onCreated: (_) {}));
    await tester.enterText(find.byType(TextField), 'ali');
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Could not reach the server.'), findsOneWidget);
  });

  testWidgets('creates a one-to-one conversation and reports its token', (
    tester,
  ) async {
    service.searchResult = [_syntheticUser()];
    service.createResult = ConversationToken.parse(
      'newroom1',
      path: r'$.token',
    );
    ConversationToken? created;

    await tester.pumpWidget(app(onCreated: (token) => created = token));
    await tester.enterText(find.byType(TextField), 'ali');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('Alice Example'));
    await tester.pump();
    await tester.pump();

    expect(service.lastCreateAccountId, 'account-a');
    expect(service.lastCreateRecipient?.id, 'alice');
    expect(created?.value, 'newroom1');
  });

  testWidgets('creating a group conversation prompts for a room name', (
    tester,
  ) async {
    service.searchResult = [_syntheticGroup()];
    service.createResult = ConversationToken.parse(
      'newroom2',
      path: r'$.token',
    );
    ConversationToken? created;

    await tester.pumpWidget(app(onCreated: (token) => created = token));
    await tester.enterText(find.byType(TextField), 'eng');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.text('Engineering'));
    await tester.pumpAndSettle();

    expect(find.text('Name this group conversation'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Eng Room');
    await tester.tap(find.text('Create'));
    await tester.pump();
    await tester.pump();

    expect(service.lastCreateRecipient?.id, 'engineering');
    expect(service.lastCreateRoomName, 'Eng Room');
    expect(created?.value, 'newroom2');
  });

  testWidgets('creates an empty group without selecting a recipient', (
    tester,
  ) async {
    service.createResult = ConversationToken.parse(
      'newroom3',
      path: r'$.token',
    );
    ConversationToken? created;

    await tester.pumpWidget(app(onCreated: (token) => created = token));
    await tester.tap(find.byKey(const Key('create-empty-group-conversation')));
    await tester.pumpAndSettle();
    expect(find.text('Name this group conversation'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Project room');
    await tester.tap(find.text('Create'));
    await tester.pump();
    await tester.pump();

    expect(service.lastStandaloneType, StandaloneConversationType.group);
    expect(service.lastCreateRoomName, 'Project room');
    expect(service.lastCreateRecipient, isNull);
    expect(created?.value, 'newroom3');
  });

  testWidgets('creates a public room without selecting a recipient', (
    tester,
  ) async {
    service.createResult = ConversationToken.parse(
      'newroom4',
      path: r'$.token',
    );
    ConversationToken? created;

    await tester.pumpWidget(app(onCreated: (token) => created = token));
    await tester.tap(find.byKey(const Key('create-public-conversation')));
    await tester.pumpAndSettle();
    expect(find.text('Name this public conversation'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Town hall');
    await tester.tap(find.text('Create'));
    await tester.pump();
    await tester.pump();

    expect(service.lastStandaloneType, StandaloneConversationType.public);
    expect(service.lastCreateRoomName, 'Town hall');
    expect(service.lastCreateRecipient, isNull);
    expect(created?.value, 'newroom4');
  });

  testWidgets('standalone room actions wrap on a narrow Czech screen', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [newConversationServiceProvider.overrideWithValue(service)],
        child: localizedTestApp(
          locale: const Locale('cs'),
          home: NewConversationScreen(
            accountId: 'account-a',
            onConversationCreated: (_) {},
          ),
        ),
      ),
    );

    for (final key in const <String>[
      'create-empty-group-conversation',
      'create-public-conversation',
    ]) {
      final action = find.byKey(Key(key));
      expect(action, findsOneWidget);
      expect(tester.getSize(action).height, greaterThanOrEqualTo(48));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('standalone room name stays open when empty and caps input', (
    tester,
  ) async {
    await tester.pumpWidget(app(onCreated: (_) {}));
    await tester.tap(find.byKey(const Key('create-empty-group-conversation')));
    await tester.pumpAndSettle();

    final field = find.byType(TextFormField);
    final textField = tester.widget<TextField>(
      find.descendant(of: field, matching: find.byType(TextField)),
    );
    expect(textField.maxLength, 200);
    await tester.tap(find.text('Create'));
    await tester.pump();

    expect(find.text('The conversation needs a name.'), findsOneWidget);
    expect(find.text('Name this group conversation'), findsOneWidget);
    expect(service.lastStandaloneType, isNull);
  });

  testWidgets('joining an open conversation opens it like a new one', (
    tester,
  ) async {
    service.openRooms = [
      ListedRoom(
        token: ConversationToken.parse('open1234', path: r'$.token'),
        displayName: 'Open room',
        description: '',
        lastActivity: null,
        hasPassword: true,
      ),
    ];
    ConversationToken? opened;
    await tester.pumpWidget(app(onCreated: (token) => opened = token));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('browse-open-conversations')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('open-conversations-list')), findsOneWidget);

    await tester.tap(find.byKey(const Key('open-conversation-open1234')));
    await tester.pumpAndSettle();

    // A password protected room asks first; nothing is joined before that.
    expect(
      find.byKey(const Key('open-conversation-password-dialog')),
      findsOneWidget,
    );
    expect(service.lastJoinToken, isNull);
    expect(service.joinCalls, 0);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('open-conversations-list')), findsOneWidget);

    await tester.tap(find.byKey(const Key('open-conversation-open1234')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'open sesame');
    await tester.tap(
      find.byKey(const Key('open-conversation-password-submit')),
    );
    await tester.pumpAndSettle();

    expect(service.lastJoinPassword, 'open sesame');
    expect(service.joinCalls, 1);
    expect(opened?.value, 'open1234');
  });

  testWidgets('double tapping an open conversation joins it once', (
    tester,
  ) async {
    service.openRooms = [
      ListedRoom(
        token: ConversationToken.parse('open5678', path: r'$.token'),
        displayName: 'Open room',
        description: '',
        lastActivity: null,
        hasPassword: false,
      ),
    ];
    final joinGate = Completer<void>();
    service.joinGate = joinGate;
    addTearDown(() {
      if (!joinGate.isCompleted) {
        joinGate.complete();
      }
    });
    ConversationToken? opened;
    await tester.pumpWidget(app(onCreated: (token) => opened = token));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('browse-open-conversations')));
    await tester.pumpAndSettle();

    final room = find.byKey(const Key('open-conversation-open5678'));
    await tester.tap(room);
    await tester.tap(room);
    await tester.pump();

    expect(service.joinCalls, 1);
    expect(find.byKey(const Key('open-conversations-loading')), findsOneWidget);

    joinGate.complete();
    await tester.pumpAndSettle();
    expect(service.joinCalls, 1);
    expect(opened?.value, 'open5678');
  });

  testWidgets('a failed open-room join reloads before another join', (
    tester,
  ) async {
    service.openRooms = [
      ListedRoom(
        token: ConversationToken.parse('open9012', path: r'$.token'),
        displayName: 'Open room',
        description: '',
        lastActivity: null,
        hasPassword: false,
      ),
    ];
    service.joinError = const NewConversationException(
      NewConversationError.network,
    );
    ConversationToken? opened;
    await tester.pumpWidget(app(onCreated: (token) => opened = token));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('browse-open-conversations')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open-conversation-open9012')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('open-conversations-error')), findsOneWidget);
    expect(service.openRoomsCalls, 1);
    expect(service.joinCalls, 1);
    expect(opened, isNull);

    service
      ..joinError = null
      ..openRooms = [
        ListedRoom(
          token: ConversationToken.parse('open3457', path: r'$.token'),
          displayName: 'New open room',
          description: '',
          lastActivity: null,
          hasPassword: false,
        ),
      ];
    final retry = find.descendant(
      of: find.byKey(const Key('open-conversations-error')),
      matching: find.text('Try again'),
    );
    await tester.tap(retry);
    await tester.pumpAndSettle();

    expect(service.openRoomsCalls, 2);
    expect(find.byKey(const Key('open-conversation-open9012')), findsNothing);
    expect(find.byKey(const Key('open-conversation-open3457')), findsOneWidget);

    await tester.tap(find.byKey(const Key('open-conversation-open3457')));
    await tester.pumpAndSettle();

    expect(service.joinCalls, 2);
    expect(opened?.value, 'open3457');
  });

  testWidgets('a server without open conversations says so', (tester) async {
    service.openRoomsError = const NewConversationException(
      NewConversationError.unavailable,
    );
    await tester.pumpWidget(app(onCreated: (_) {}));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('browse-open-conversations')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('open-conversations-error')), findsOneWidget);
    expect(find.byKey(const Key('open-conversations-list')), findsNothing);
  });

  testWidgets('double tapping open-room retry loads once', (tester) async {
    service.openRoomsError = const NewConversationException(
      NewConversationError.network,
    );
    await tester.pumpWidget(app(onCreated: (_) {}));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('browse-open-conversations')));
    await tester.pumpAndSettle();

    expect(service.openRoomsCalls, 1);
    final loadGate = Completer<void>();
    service
      ..openRoomsError = null
      ..openRoomsGate = loadGate
      ..openRooms = [
        ListedRoom(
          token: ConversationToken.parse('open3456', path: r'$.token'),
          displayName: 'Open room',
          description: '',
          lastActivity: null,
          hasPassword: false,
        ),
      ];
    addTearDown(() {
      if (!loadGate.isCompleted) {
        loadGate.complete();
      }
    });

    final retry = find.descendant(
      of: find.byKey(const Key('open-conversations-error')),
      matching: find.text('Try again'),
    );
    await tester.tap(retry);
    await tester.tap(retry);
    await tester.pump();

    expect(service.openRoomsCalls, 2);
    expect(find.byKey(const Key('open-conversations-loading')), findsOneWidget);

    loadGate.complete();
    await tester.pumpAndSettle();
    expect(service.openRoomsCalls, 2);
    expect(find.byKey(const Key('open-conversation-open3456')), findsOneWidget);
  });

  for (final locale in const [Locale('cs'), Locale('en')]) {
    testWidgets(
      'the new conversation screen fits at 200 % text — ${locale.languageCode}',
      (tester) async {
        useTightPhoneViewport(tester);
        service.searchResult = [_syntheticUser(), _syntheticGroup()];

        // The room-type chips and the search field sit in fixed rows above the
        // result list, so a bigger text size has nowhere to scroll to here.
        final overflows = await overflowsWhile(() async {
          await tester.pumpWidget(
            app(onCreated: (_) {}, textScale: 2, locale: locale),
          );
          await tester.enterText(find.byType(TextField), 'ali');
          await tester.pump(const Duration(milliseconds: 350));
        });

        expect(
          overflows,
          isEmpty,
          reason: '${locale.languageCode}: ${overflows.join(' | ')}',
        );
      },
    );
  }

  testWidgets('the new conversation screen names every control', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(app(onCreated: (_) {}));
    await tester.pump();

    expectEveryButtonNamed(tester, screen: 'new conversation');
    expectReadingOrderFollowsLayout(tester, screen: 'new conversation');
    semantics.dispose();
  });
}

ConversationRecipient _syntheticUser() => _decodeRecipient({
  'id': 'alice',
  'label': 'Alice Example',
  'source': 'users',
  'subline': 'alice@example.invalid',
});

ConversationRecipient _syntheticGroup() => _decodeRecipient({
  'id': 'engineering',
  'label': 'Engineering',
  'source': 'groups',
});

/// Builds a [ConversationRecipient] through the real decoder so the fixture
/// stays in lockstep with the wire contract instead of hand-rolling one.
ConversationRecipient _decodeRecipient(Map<String, Object?> item) {
  final response = decodeRecipientSearchResponse(
    request: RecipientSearchRequest(
      accountId: AccountId.parse('account-a'),
      server: ServerBase.parse('https://cloud.example.invalid'),
      searchTerm: 'fixture',
    ),
    statusCode: 200,
    json: {
      'ocs': {
        'meta': {'status': 'ok', 'statuscode': 200},
        'data': [item],
      },
    },
  );
  return (response as RecipientSearchSuccess).recipients.single;
}

final class _FakeNewConversationService implements NewConversationService {
  @override
  Future<ConversationCreationOptions> prepareCreation({
    required String accountId,
    Future<void>? abortTrigger,
    bool Function()? isCurrent,
  }) async => ConversationCreationOptions(
    accountId: accountId,
    supportsPassword: false,
    forcePasswords: false,
    supportsExtendedFields: false,
  );

  @override
  Future<ConversationCreationResult> createPreparedConversation({
    required ConversationCreationOptions options,
    required String roomName,
    String? presetIdentifier,
    Map<String, int> userParameters = const {},
    String password = '',
    ConversationRecipient? groupRecipient,
    Future<void>? abortTrigger,
    bool Function()? isCurrent,
  }) async {
    final token = groupRecipient == null
        ? await createStandaloneConversation(
            accountId: options.accountId,
            type: userParameters['roomType'] == 3
                ? StandaloneConversationType.public
                : StandaloneConversationType.group,
            roomName: roomName,
          )
        : await createConversation(
            accountId: options.accountId,
            recipient: groupRecipient,
            roomName: roomName,
          );
    return ConversationCreationResult(roomToken: token);
  }

  List<ConversationRecipient> searchResult = const [];
  NewConversationException? searchError;
  int searchCalls = 0;
  Completer<void>? searchGate;
  String? lastAccountId;
  String? lastSearchTerm;

  ConversationToken? createResult;
  NewConversationException? createError;
  String? lastCreateAccountId;
  ConversationRecipient? lastCreateRecipient;
  String? lastCreateRoomName;
  StandaloneConversationType? lastStandaloneType;

  List<ListedRoom> openRooms = const [];
  NewConversationException? openRoomsError;
  int openRoomsCalls = 0;
  Completer<void>? openRoomsGate;
  ConversationToken? joinResult;
  NewConversationException? joinError;
  int joinCalls = 0;
  Completer<void>? joinGate;
  ConversationToken? lastJoinToken;
  String? lastJoinPassword;

  @override
  Future<List<ListedRoom>> listOpenConversations({
    required String accountId,
    String searchTerm = '',
  }) async {
    openRoomsCalls++;
    await openRoomsGate?.future;
    final error = openRoomsError;
    if (error != null) {
      throw error;
    }
    return openRooms;
  }

  @override
  Future<ConversationToken> joinOpenConversation({
    required String accountId,
    required ConversationToken roomToken,
    String password = '',
  }) async {
    joinCalls++;
    lastJoinToken = roomToken;
    lastJoinPassword = password;
    await joinGate?.future;
    final error = joinError;
    if (error != null) {
      throw error;
    }
    return joinResult ?? roomToken;
  }

  @override
  Future<List<ConversationRecipient>> searchRecipients({
    required String accountId,
    required String searchTerm,
  }) async {
    searchCalls++;
    lastAccountId = accountId;
    lastSearchTerm = searchTerm;
    await searchGate?.future;
    final error = searchError;
    if (error != null) {
      throw error;
    }
    return searchResult;
  }

  String? lastOneToOneUserId;

  @override
  Future<ConversationToken> createOneToOneWithUser({
    required String accountId,
    required String userId,
  }) async {
    lastCreateAccountId = accountId;
    lastOneToOneUserId = userId;
    final error = createError;
    if (error != null) {
      throw error;
    }
    return createResult!;
  }

  @override
  Future<ConversationToken> createConversation({
    required String accountId,
    required ConversationRecipient recipient,
    String? roomName,
  }) async {
    lastCreateAccountId = accountId;
    lastCreateRecipient = recipient;
    lastCreateRoomName = roomName;
    final error = createError;
    if (error != null) {
      throw error;
    }
    return createResult!;
  }

  @override
  Future<ConversationToken> createStandaloneConversation({
    required String accountId,
    required StandaloneConversationType type,
    required String roomName,
  }) async {
    lastCreateAccountId = accountId;
    lastCreateRecipient = null;
    lastCreateRoomName = roomName;
    lastStandaloneType = type;
    final error = createError;
    if (error != null) {
      throw error;
    }
    return createResult!;
  }
}
