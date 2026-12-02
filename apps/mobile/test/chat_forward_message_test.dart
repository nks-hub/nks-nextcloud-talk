import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nextcloudtalk/app_providers.dart';
import 'package:nextcloudtalk/data/account_repository.dart';
import 'package:nextcloudtalk/data/app_database.dart';
import 'package:nextcloudtalk/data/chat_media_repository.dart';
import 'package:nextcloudtalk/features/chat/composer/message_collections.dart';
import 'package:nextcloudtalk/features/conversations/conversation_presence.dart';
import 'package:nextcloudtalk/network/nextcloud_api.dart';
import 'package:talk_protocol/talk_protocol.dart';

import 'owntalk_extensions_test_support.dart';
import 'test_support.dart';

/// Talk features that allow sending text. Dropping `chat-reference-id` is the
/// documented way to make the send path refuse the operation up front.
const _sendableFeatures = <String>[
  'conversation-v4',
  'chat-v2',
  'chat-reference-id',
];

/// Bounded replacement for `pumpAndSettle`.
///
/// The chat pane keeps an indeterminate sync progress bar on screen while its
/// foreground loop is running, so `pumpAndSettle` can never return here. A
/// fixed number of pumps is enough for the sheet and snack bar transitions and
/// cannot hang the suite.
Future<void> settle(WidgetTester tester) async {
  for (var index = 0; index < 12; index++) {
    await tester.pump(const Duration(milliseconds: 120));
  }
}

/// Lets the real Drift and HTTP work behind a send finish before pumping.
///
/// `testWidgets` runs on a fake clock, so the durable outbox round trip needs
/// `runAsync` to make progress at all.
Future<void> flush(WidgetTester tester) async {
  for (var index = 0; index < 6; index++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 120));
  }
  await settle(tester);
}

void main() {
  late AppDatabase database;
  late AccountRepository accounts;
  late MemoryCredentialVault vault;
  late StoredAccount account;
  late CachedConversation source;
  late List<String> postedRooms;
  late List<String> sharedFiles;
  late List<String> postedMessages;

  Future<void> cacheSourceScope(int newest) async {
    await database
        .into(database.chatScopes)
        .insertOnConflictUpdate(
          ChatScopesCompanion.insert(
            accountId: account.id,
            roomToken: source.token,
            scopeKey: 'root',
            historyCursor: '10',
            futureCursor: '$newest',
            lastCommonRead: '0',
            lastReadMessage: 0,
            unreadMessages: 0,
            hasHistory: false,
            futureConverged: true,
            blocksJson: '[["10","$newest"]]',
            lastSyncedAtMillis: const Value(1724300000000),
          ),
        );
  }

  setUp(() async {
    postedRooms = <String>[];
    sharedFiles = <String>[];
    postedMessages = <String>[];
    database = openTestDatabase();
    accounts = AccountRepository(database);
    vault = MemoryCredentialVault()..values['account-a'] = 'fixture-password';
    account = await accounts.upsertAccount(
      accountId: 'account-a',
      serverUrl: 'https://cloud.example.invalid',
      loginName: 'fixture-user',
      serverProductName: 'Nextcloud',
      talkFeatures: const {},
      createdAt: DateTime.utc(2026, 1, 1),
    );
    await _insertConversation(
      database,
      accountId: account.id,
      token: 'rooma123',
      displayName: 'Source room',
      lastActivity: 1724300300,
    );
    await _insertConversation(
      database,
      accountId: account.id,
      token: 'roomb456',
      displayName: 'Target room',
      lastActivity: 1724300200,
    );
    await _insertConversation(
      database,
      accountId: account.id,
      token: 'roomc789',
      displayName: 'Announcement room',
      lastActivity: 1724300100,
      readOnly: 1,
    );
    source = await (database.select(
      database.cachedConversations,
    )..where((row) => row.token.equals('rooma123'))).getSingle();
    await database
        .into(database.cachedChatMessages)
        .insert(
          CachedChatMessagesCompanion.insert(
            accountId: account.id,
            roomToken: source.token,
            messageId: 10,
            actorType: 'users',
            actorId: 'someone-else',
            actorDisplayName: 'Other person',
            timestamp: 1724300000,
            systemMessage: '',
            messageType: 'comment',
            referenceId: 'fixture-reference',
            displayText: 'Cached hello',
            deleted: false,
            rawJson: '{}',
          ),
        );
    await cacheSourceScope(10);
  });

  tearDown(() => database.close());

  HttpNextcloudApi buildApi({List<String> talkFeatures = _sendableFeatures}) {
    final api = HttpNextcloudApi(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/cloud/capabilities')) {
          return http.Response(
            jsonEncode(capabilitiesJson(talkFeatures: talkFeatures)),
            200,
          );
        }
        if (request.method == 'POST' &&
            request.url.path.endsWith('/files_sharing/api/v1/shares')) {
          sharedFiles.add(
            '${request.bodyFields['shareWith']}:${request.bodyFields['path']}',
          );
          return http.Response(
            jsonEncode({
              'ocs': {
                'meta': {'status': 'ok', 'statuscode': 200, 'message': 'OK'},
                'data': {'id': '1'},
              },
            }),
            200,
          );
        }
        if (request.method == 'POST') {
          postedRooms.add(request.url.pathSegments.last);
          postedMessages.add(request.bodyFields['message']!);
          return http.Response(
            jsonEncode(
              _sendResponse(
                referenceId: request.bodyFields['referenceId']!,
                message: request.bodyFields['message']!,
              ),
            ),
            201,
            headers: const <String, String>{'X-Chat-Last-Common-Read': '110'},
          );
        }
        // The room's own live sync is refused with a status the chat service
        // maps to a terminal error, so the foreground sync loop parks itself.
        // A loop that kept succeeding would re-render every second and
        // `pumpAndSettle` would never settle.
        return http.Response('', 403);
      }),
    );
    addTearDown(api.close);
    return api;
  }

  Widget app({
    required HttpNextcloudApi api,
    List<Override> overrides = const [],
  }) {
    return ProviderScope(
      overrides: [
        ...overrides,
        appDatabaseProvider.overrideWithValue(database),
        credentialVaultProvider.overrideWithValue(vault),
        nextcloudApiProvider.overrideWithValue(api),
        // Forwarding never touches attachment transport; resolving the
        // dependency as unavailable keeps the media buttons settled instead of
        // spinning forever.
        chatAttachmentDependenciesProvider.overrideWith(
          (ref, key) => Future<ChatAttachmentDependencies>.error(
            StateError('attachment dependencies are not wired in this suite'),
            StackTrace.empty,
          ),
        ),
      ],
      child: localizedTestApp(
        home: PresenceChatRoomScreen(account: account, conversation: source),
      ),
    );
  }

  Future<void> openForwardPicker(WidgetTester tester) async {
    await tester.longPress(find.byKey(const Key('chat-message-target-10')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('message-action-forward')));
    await settle(tester);
  }

  testWidgets('saving from a real message menu keeps the source room and id', (
    tester,
  ) async {
    final directory = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('owntalk-collection-entry-'),
    ))!;
    addTearDown(() => directory.delete(recursive: true));
    final store = MessageCollectionStore(directory: directory);
    final owner = AccountId.parse(account.id);
    await tester.runAsync(() => store.create(owner, 'Receipts'));
    await tester.pumpWidget(
      app(
        api: buildApi(),
        overrides: [messageCollectionStoreProvider.overrideWithValue(store)],
      ),
    );
    await settle(tester);
    await tester.longPress(find.byKey(const Key('chat-message-target-10')));
    await settle(tester);
    final action = find.byKey(const Key('message-save-collection'));
    await tester.ensureVisible(action);
    await tester.tap(action);
    await pumpUntilCondition(
      tester,
      () => find.text('Receipts').hitTestable().evaluate().isNotEmpty,
    );
    await tester.tap(find.text('Receipts'));
    await pumpUntilCondition(
      tester,
      () => tester
          .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
          .any((tile) => tile.value == true),
    );
    final saved = (await tester.runAsync(
      () => MessageCollectionStore(directory: directory).read(owner),
    ))!.single.messages.single;
    expect(saved.roomToken, source.token);
    expect(saved.messageId, 10);
    expect(saved.threadId, isNull);
    expect(postedMessages, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 50));
  });

  testWidgets(
    'a reply during reminder setup clears a regular direct message reminder',
    (tester) async {
      final raw = _sendResponse(
        referenceId: 'fixture-reference',
        message: 'Cached hello',
      );
      final message = (raw['ocs']! as Map)['data']! as Map<String, dynamic>;
      message.addAll({
        'token': source.token,
        'id': 10,
        'actorId': account.loginName,
        'threadId': 10,
        'isThread': false,
      });
      await (database.update(
        database.cachedChatMessages,
      )..where((row) => row.messageId.equals(10))).write(
        CachedChatMessagesCompanion(
          actorId: Value(account.loginName),
          rawJson: Value(jsonEncode(message)),
        ),
      );
      source = source.copyWith(
        roomType: 1,
        rawJson: jsonEncode({...jsonDecode(source.rawJson) as Map, 'type': 1}),
      );
      await database.update(database.cachedConversations).replace(source);
      final server = FakeOwnTalkServer(
        capability: ownTalkCapabilityJson(
          features: ['chat.unansweredReminders'],
        ),
      )..talkFeatures = _sendableFeatures;
      Map<String, dynamic>? saved;
      final api = HttpNextcloudApi(
        client: MockClient((request) async {
          if (request.url.path.endsWith('/followup/10')) {
            if (request.method == 'PUT') {
              saved = jsonDecode(request.body) as Map<String, dynamic>;
            }
            return ocsResponse(200, {'dueAt': null});
          }
          return server.handle(request);
        }),
      );
      addTearDown(api.close);
      await tester.pumpWidget(app(api: api));
      await flush(tester);
      await tester.longPress(find.byKey(const Key('chat-message-target-10')));
      await settle(tester);
      final action = find.byKey(const Key('message-unanswered-reminder'));
      await tester.ensureVisible(action);
      await tester.tap(action);
      final tomorrow = find.byKey(const Key('reminder-preset-tomorrow'));
      await pumpUntilCondition(
        tester,
        () => tomorrow.hitTestable().evaluate().isNotEmpty,
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(tomorrow);
      final notice = find.byKey(const Key('conditional-reminder-answered'));
      await pumpUntilCondition(tester, () => notice.evaluate().isNotEmpty);
      expect(saved?['threadId'], 0);
      expect(saved?['dueAt'], isA<int>());
      expect(
        find.byKey(const Key('conditional-reminder-updated')),
        findsNothing,
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 50));
    },
  );

  testWidgets('forwards the message text into the picked conversation', (
    tester,
  ) async {
    await tester.pumpWidget(app(api: buildApi()));
    await settle(tester);

    await openForwardPicker(tester);

    expect(find.byKey(const Key('chat-forward-sheet')), findsOneWidget);
    expect(find.byKey(const Key('chat-forward-empty')), findsNothing);
    // Neither the room the message already lives in nor a read-only room is
    // ever offered as a forward target.
    expect(
      find.byKey(const Key('chat-forward-conversation-rooma123')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('chat-forward-conversation-roomc789')),
      findsNothing,
    );
    final target = find.byKey(const Key('chat-forward-conversation-roomb456'));
    expect(target, findsOneWidget);

    await tester.tap(target);
    await tester.pump();
    expect(postedRooms, isEmpty);
    await tester.tap(find.byKey(const Key('chat-forward-send')));
    await flush(tester);

    expect(postedRooms, ['roomb456']);
    expect(postedMessages, ['Cached hello']);
    expect(find.byKey(const Key('chat-forward-success')), findsOneWidget);
    expect(find.text('Message forwarded to Target room'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('forwards a file message by sharing the file again', (
    tester,
  ) async {
    // A received attachment: the text is only the `{file}` placeholder and
    // the `file` parameter names the viewer's own copy under Talk/.
    await (database.update(
      database.cachedChatMessages,
    )..where((row) => row.messageId.equals(10))).write(
      CachedChatMessagesCompanion(
        displayText: const Value('{file}'),
        rawJson: Value(
          jsonEncode({
            'id': 10,
            'token': 'rooma123',
            'actorType': 'users',
            'actorId': 'someone-else',
            'actorDisplayName': 'Other person',
            'timestamp': 1724300000,
            'message': '{file}',
            'messageType': 'comment',
            'systemMessage': '',
            'referenceId': 'fixture-reference',
            'isReplyable': true,
            'markdown': false,
            'reactions': <String, Object?>{},
            'expirationTimestamp': 0,
            'messageParameters': {
              'file': {
                'type': 'file',
                'id': '77',
                'name': 'plan.pdf',
                'path': 'Talk/plan.pdf',
                'link': 'https://cloud.example.invalid/f/77',
                'mimetype': 'application/pdf',
                'preview-available': 'no',
              },
            },
          }),
        ),
      ),
    );
    await tester.pumpWidget(app(api: buildApi()));
    await settle(tester);

    await openForwardPicker(tester);
    await tester.tap(
      find.byKey(const Key('chat-forward-conversation-roomb456')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('chat-forward-send')));
    await flush(tester);

    expect(sharedFiles, ['roomb456:/Talk/plan.pdf']);
    // No text message with a literal `{file}` went anywhere.
    expect(postedMessages, isEmpty);
    expect(find.byKey(const Key('chat-forward-success')), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('a right click on an album picture on desktop forwards that '
      'picture', (tester) async {
    for (var index = 0; index < 4; index++) {
      final referenceId = ChatPhotoAlbumReference(
        albumId: 'a' * 32,
        index: index,
        count: 4,
      ).referenceId;
      await database
          .into(database.cachedChatMessages)
          .insert(
            CachedChatMessagesCompanion.insert(
              accountId: account.id,
              roomToken: source.token,
              messageId: 100 + index,
              actorType: 'users',
              actorId: 'someone-else',
              actorDisplayName: 'Other person',
              timestamp: 1724300100 + index,
              systemMessage: '',
              messageType: 'comment',
              referenceId: referenceId,
              displayText: 'Photo',
              deleted: false,
              threadId: Value(100 + index),
              rawJson: jsonEncode({
                'id': 100 + index,
                'token': 'rooma123',
                'actorType': 'users',
                'actorId': 'someone-else',
                'actorDisplayName': 'Other person',
                'timestamp': 1724300100 + index,
                'message': '{file}',
                'messageType': 'comment',
                'systemMessage': '',
                'referenceId': referenceId,
                'isReplyable': true,
                'markdown': false,
                'threadId': 100 + index,
                'reactions': <String, Object?>{},
                'messageParameters': {
                  'file': {
                    'type': 'file',
                    'id': '${100 + index}',
                    'name': 'photo-$index.png',
                    'path': 'Talk/photo-$index.png',
                    'link': '/index.php/f/${100 + index}',
                    'mimetype': 'image/png',
                    'preview-available': 'yes',
                    'width': 800,
                    'height': 600,
                  },
                },
              }),
            ),
          );
    }
    await cacheSourceScope(103);
    await tester.pumpWidget(
      app(
        api: buildApi(),
        overrides: [
          // Previews are out of scope: a failed one still is the picture.
          chatMediaProvider.overrideWith(
            (ref, key) async => throw const ChatMediaRepositoryException(
              ChatMediaRepositoryError.unavailable,
            ),
          ),
        ],
      ),
    );
    await settle(tester);

    final picture = find.byKey(const Key('chat-image-error-102-0'));
    expect(picture, findsOneWidget);
    final click = await tester.startGesture(
      tester.getTopLeft(picture) + const Offset(4, 4),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await tester.pump(const Duration(milliseconds: 150));
    await click.up();
    await settle(tester);
    expect(find.byType(BottomSheet), findsNothing);
    await tester.tap(find.byKey(const Key('message-action-forward')));
    await settle(tester);
    await tester.tap(
      find.byKey(const Key('chat-forward-conversation-roomb456')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('chat-forward-send')));
    await flush(tester);

    expect(sharedFiles, ['roomb456:/Talk/photo-2.png']);
    expect(postedMessages, isEmpty);
    expect(find.byKey(const Key('chat-forward-success')), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('sends the message text straight to Note to self', (
    tester,
  ) async {
    await tester.runAsync(
      () => _insertConversation(
        database,
        accountId: account.id,
        token: 'roomself1',
        displayName: 'Note to self',
        lastActivity: 1724300050,
        roomType: 6,
      ),
    );
    await tester.pumpWidget(app(api: buildApi()));
    await settle(tester);

    await tester.longPress(find.byKey(const Key('chat-message-target-10')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('message-action-note-to-self')));
    await flush(tester);

    expect(find.byKey(const Key('chat-forward-sheet')), findsNothing);
    expect(postedRooms, ['roomself1']);
    expect(postedMessages, ['Cached hello']);
    expect(find.text('Message forwarded to Note to self'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('without a Note to self room the action is not offered', (
    tester,
  ) async {
    await tester.pumpWidget(app(api: buildApi()));
    await settle(tester);

    await tester.longPress(find.byKey(const Key('chat-message-target-10')));
    // The sheet reads the cached conversation list, which is real Drift I/O.
    await flush(tester);
    expect(find.byKey(const Key('message-action-forward')), findsOneWidget);
    expect(find.byKey(const Key('message-action-note-to-self')), findsNothing);
    await tester.tap(find.byKey(const Key('message-action-forward')));
    await flush(tester);
    expect(find.byKey(const Key('chat-forward-sheet')), findsOneWidget);
    await tester.tap(
      find.byKey(const Key('chat-forward-conversation-roomb456')),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('chat-forward-send')));
    await flush(tester);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets(
    'a refused forward reports the error instead of a false success',
    (tester) async {
      await tester.pumpWidget(
        app(
          api: buildApi(
            talkFeatures: const <String>['conversation-v4', 'chat-v2'],
          ),
        ),
      );
      await settle(tester);

      await openForwardPicker(tester);
      await tester.tap(
        find.byKey(const Key('chat-forward-conversation-roomb456')),
      );
      await tester.pump();
      await tester.tap(find.byKey(const Key('chat-forward-send')));
      await flush(tester);

      expect(postedRooms, isEmpty);
      expect(find.byKey(const Key('chat-forward-failure')), findsOneWidget);
      expect(find.byKey(const Key('chat-forward-success')), findsNothing);
      expect(find.text('The message could not be forwarded.'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    },
  );
}

Future<void> _insertConversation(
  AppDatabase database, {
  required String accountId,
  required String token,
  required String displayName,
  required int lastActivity,
  int readOnly = 0,
  int roomType = 2,
}) async {
  final room = _roomJson(
    token: token,
    displayName: displayName,
    lastActivity: lastActivity,
    readOnly: readOnly,
    roomType: roomType,
  );
  final parsed = ConversationRoom.fromJson(room);
  await database
      .into(database.cachedConversations)
      .insert(
        CachedConversationsCompanion.insert(
          accountId: accountId,
          token: parsed.token.value,
          displayName: parsed.displayName,
          description: parsed.description,
          lastActivity: parsed.lastActivity,
          unreadMessages: parsed.unreadMessages,
          favorite: parsed.isFavorite,
          readOnly: Value(parsed.readOnly),
          roomType: Value(parsed.type),
          roomName: Value(parsed.name),
          objectType: Value(parsed.objectType),
          // Avatar loading is out of scope here and would otherwise issue real
          // network requests from the list rows.
          avatarVersion: const Value(''),
          isCustomAvatar: const Value(false),
          rawJson: jsonEncode(room),
        ),
      );
}

Map<String, Object?> _roomJson({
  required String token,
  required String displayName,
  required int lastActivity,
  required int readOnly,
  int roomType = 2,
}) {
  final root =
      readFixtureJson(
            'conversation-list/fixtures/conversations-full.response.json',
          )!
          as Map<String, Object?>;
  final ocs = root['ocs']! as Map<String, Object?>;
  final rooms = ocs['data']! as List<Object?>;
  final room = Map<String, Object?>.from(rooms.first! as Map<String, Object?>);
  room['token'] = token;
  room['displayName'] = displayName;
  room['name'] = token;
  room['lastActivity'] = lastActivity;
  room['readOnly'] = readOnly;
  room['type'] = roomType;
  final lastMessage = room['lastMessage'];
  if (lastMessage is Map<String, Object?>) {
    room['lastMessage'] = Map<String, Object?>.from(lastMessage)
      ..['token'] = token;
  }
  return room;
}

Map<String, Object?> _sendResponse({
  required String referenceId,
  required String message,
}) {
  final response =
      readFixtureJson('chat-messages/fixtures/send-success.response.json')!
          as Map<String, Object?>;
  final ocs = response['ocs']! as Map<String, Object?>;
  final data = ocs['data']! as Map<String, Object?>;
  data['referenceId'] = referenceId;
  data['message'] = message;
  return response;
}
