import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/app_providers.dart';
import 'package:nextcloudtalk/data/app_database.dart';
import 'package:nextcloudtalk/data/conversation_avatar_repository.dart';
import 'package:nextcloudtalk/features/share/incoming_share_bridge.dart';
import 'package:nextcloudtalk/features/share/incoming_share_coordinator.dart';
import 'package:nextcloudtalk/features/share/incoming_share_host.dart';
import 'package:nextcloudtalk/features/settings/app_lock/app_lock_authenticator.dart';
import 'package:nextcloudtalk/features/settings/app_lock/app_lock_controller.dart';
import 'package:nextcloudtalk/features/settings/app_lock/app_lock_gate.dart';
import 'package:nextcloudtalk/features/settings/app_lock/app_lock_store.dart';
import 'package:nextcloudtalk/l10n/generated/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(IncomingShareBridge.channelName);

  for (final shortcutId in ['account-b|room-a', 'removed|room-a', null]) {
    testWidgets('direct share selects only its current account: $shortcutId', (
      tester,
    ) async {
      IncomingShareTarget? sent;
      await tester.pumpWidget(
        _localizedApp(
          IncomingShareTargetDialog(
            share: parseIncomingShare({
              'id': 'direct-share',
              'text': 'https://example.invalid',
              'shortcutId': shortcutId,
            }),
            loadAccounts: () async => const [
              IncomingShareAccount(
                id: 'account-a',
                label: 'Account A',
                rooms: [IncomingShareRoom(token: 'room-a', label: 'Project A')],
              ),
              IncomingShareAccount(
                id: 'account-b',
                label: 'Account B',
                rooms: [IncomingShareRoom(token: 'room-a', label: 'Project B')],
              ),
            ],
            send: (target) async {
              sent = target;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final button = find.byKey(const Key('incoming-share-send'));
      expect(sent, isNull);
      if (shortcutId == 'account-b|room-a') {
        expect(
          tester
              .widget<ListTile>(
                find.byKey(const Key('incoming-share-room-account-b-room-a')),
              )
              .selected,
          isTrue,
        );
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(sent?.accountId, 'account-b');
        expect(sent?.roomToken, 'room-a');
      } else {
        expect(tester.widget<FilledButton>(button).onPressed, isNull);
      }
    });
  }

  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  testWidgets('host asks the native inbox for an iOS launch share', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    var launchCalls = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getLaunchShare') {
            launchCalls++;
            return null;
          }
          return true;
        });

    await tester.pumpWidget(
      ProviderScope(
        child: _localizedApp(const IncomingShareHost(child: SizedBox.shrink())),
      ),
    );
    await tester.pumpAndSettle();

    expect(launchCalls, 1);
    // Reset in the body: the invariant that catches a leaked debug variable
    // runs before tearDowns do.
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a share that arrives while the app is locked is not lost', (
    tester,
  ) async {
    // Reported shape: the lock gate replaced its child, the host went with
    // it, its channel handler was deregistered, and the native side offers a
    // launch share exactly once — so the share was gone for good. The host
    // now lives above the gate, keeps the share, and shows the picker only
    // once the app is open again.
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getLaunchShare') {
            return <String, Object?>{'id': 'share-locked', 'text': 'ahoj'};
          }
          return true;
        });
    final unlocked = Completer<bool>();
    final container = ProviderContainer(
      overrides: [
        appLockMobilePlatformProvider.overrideWithValue(true),
        appLockStoreProvider.overrideWithValue(_ShareLockStore()),
        appLockAuthenticatorProvider.overrideWithValue(
          _ShareLockAuthenticator(unlocked.future),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: _localizedApp(const AppLockGate(child: SizedBox.shrink())),
      ),
    );
    await tester.pump();
    // The host sits above the gate, exactly as `app.dart` nests them.
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: _localizedApp(
          const IncomingShareHost(child: AppLockGate(child: SizedBox.shrink())),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.byKey(const Key('incoming-share-target-dialog')),
      findsNothing,
      reason: 'the picker names conversations and must not sit over the lock',
    );

    unlocked.complete(true);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.byKey(const Key('incoming-share-target-dialog')),
      findsOneWidget,
      reason: 'the share survived the lock and is offered after the unlock',
    );
    debugDefaultTargetPlatformOverride = null;
  });

  test(
    'share targets load four accounts at once and keep account order',
    () async {
      final accounts = <StoredAccount>[
        for (var index = 0; index < 7; index++)
          StoredAccount(
            id: 'account-$index',
            serverUrl: 'https://server-$index.example.invalid',
            loginName: 'user-$index',
            serverProductName: 'Nextcloud',
            talkFeaturesJson: '[]',
            selected: index == 0,
            createdAtMillis: index,
          ),
      ];
      final gates = <String, Completer<void>>{};
      var inFlight = 0;
      var peak = 0;
      final started = <String>[];
      final acceptanceChecks = <String>[];

      final future = loadIncomingShareAccounts(
        accounts: accounts,
        forFile: true,
        conversations: (accountId) async {
          started.add(accountId);
          inFlight++;
          peak = peak > inFlight ? peak : inFlight;
          final gate = gates[accountId] = Completer<void>();
          await gate.future;
          inFlight--;
          return <CachedConversation>[_shareRoom(accountId)];
        },
        acceptsFiles: (accountId, _) async {
          acceptanceChecks.add(accountId);
          return true;
        },
      );
      addTearDown(() async {
        for (final gate in gates.values) {
          if (!gate.isCompleted) gate.complete();
        }
        await future;
      });

      for (var turn = 0; turn < 20 && inFlight < 4; turn++) {
        await pumpEventQueue();
      }
      expect(inFlight, 4);
      expect(started, <String>[
        'account-0',
        'account-1',
        'account-2',
        'account-3',
      ]);

      gates['account-3']!.complete();
      for (var turn = 0; turn < 20 && !started.contains('account-4'); turn++) {
        await pumpEventQueue();
      }
      for (final gate in gates.values) {
        if (!gate.isCompleted) gate.complete();
      }
      for (var turn = 0; turn < 50 && gates.length < accounts.length; turn++) {
        await pumpEventQueue();
        for (final gate in gates.values) {
          if (!gate.isCompleted) gate.complete();
        }
      }
      expect(gates, hasLength(accounts.length));
      final loaded = await future;

      expect(peak, 4);
      expect(
        loaded.map((account) => account.id),
        accounts.map((account) => account.id),
      );
      expect(
        acceptanceChecks.toSet(),
        accounts.map((account) => account.id).toSet(),
      );
    },
  );

  test(
    'share targets respect chat permissions, lobby, archive and file capabilities',
    () async {
      final accounts = <StoredAccount>[
        for (var index = 0; index < 6; index++)
          StoredAccount(
            id: 'account-$index',
            serverUrl: 'https://server-$index.example.invalid',
            loginName: 'user-$index',
            serverProductName: 'Nextcloud',
            talkFeaturesJson: '[]',
            selected: index == 0,
            createdAtMillis: index,
          ),
      ];
      final rooms = <String, CachedConversation>{
        'account-0': _shareRoom('account-0'),
        'account-1': _shareRoom('account-1').copyWith(readOnly: 1),
        'account-2': _shareRoom('account-2').copyWith(isArchived: true),
        'account-3': _shareRoom('account-3'),
        'account-4': _shareRoom(
          'account-4',
        ).copyWith(rawJson: '{"permissions":2}'),
        'account-5': _shareRoom(
          'account-5',
        ).copyWith(rawJson: '{"lobbyState":1,"participantType":3}'),
      };
      final acceptanceChecks = <String>[];

      final files = await loadIncomingShareAccounts(
        accounts: accounts,
        forFile: true,
        conversations: (accountId) async => [rooms[accountId]!],
        acceptsFiles: (accountId, _) async {
          acceptanceChecks.add(accountId);
          return accountId != 'account-3';
        },
      );

      expect(files.map((account) => account.id), <String>['account-0']);
      expect(acceptanceChecks, unorderedEquals(['account-0', 'account-3']));

      acceptanceChecks.clear();
      final text = await loadIncomingShareAccounts(
        accounts: accounts,
        forFile: false,
        conversations: (accountId) async => [rooms[accountId]!],
        acceptsFiles: (accountId, _) async {
          acceptanceChecks.add(accountId);
          return false;
        },
      );

      expect(text.map((account) => account.id), <String>[
        'account-0',
        'account-3',
      ]);
      expect(acceptanceChecks, isEmpty);
    },
  );

  test('bridge parses cold text and completes its exact native id', () async {
    MethodCall? completed;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getLaunchShare') {
            return <String, Object?>{'id': 'share-1', 'text': 'hello'};
          }
          completed = call;
          return true;
        });
    final bridge = IncomingShareBridge(channel: channel);
    addTearDown(bridge.dispose);

    final share = await bridge.getLaunchShare();
    await bridge.complete(share!.id);

    expect(share.text, 'hello');
    expect(share.file, isNull);
    expect(completed?.method, 'completeShare');
    expect(completed?.arguments, <String, Object?>{'id': 'share-1'});
  });

  test('file metadata rejects an overlong attachment caption', () {
    expect(
      () => parseIncomingShare(<String, Object?>{
        'id': 'share-2',
        'text': 'x' * 4001,
        'filePath': '/owned/file',
        'mimeType': 'image/jpeg',
        'displayName': 'photo.jpg',
        'byteLength': 2,
        'sha256': 'a' * 64,
      }),
      throwsFormatException,
    );
  });

  test('coordinator delivers cold and warm shares once per id', () async {
    final platform = _FakeIncomingSharePlatform(
      launch: const IncomingShare(id: 'cold', text: 'cold', file: null),
    );
    final coordinator = IncomingShareCoordinator(platform);
    addTearDown(coordinator.close);

    await coordinator.start();
    platform.open(const IncomingShare(id: 'warm', text: 'warm', file: null));
    platform.open(const IncomingShare(id: 'warm', text: 'warm', file: null));
    await Future<void>.delayed(Duration.zero);

    expect(coordinator.takeNext()?.id, 'cold');
    expect(coordinator.takeNext()?.id, 'warm');
    expect(coordinator.takeNext(), isNull);
  });

  test('completing one native share pulls the next durable item', () async {
    final platform = _QueuedIncomingSharePlatform([
      const IncomingShare(id: 'first', text: 'first', file: null),
      const IncomingShare(id: 'second', text: 'second', file: null),
    ]);
    final coordinator = IncomingShareCoordinator(platform);
    addTearDown(coordinator.close);

    await coordinator.start();
    final first = coordinator.takeNext()!;
    await coordinator.complete(first);

    expect(platform.completed, ['first']);
    expect(coordinator.takeNext()?.id, 'second');
    expect(coordinator.takeNext(), isNull);
  });

  testWidgets(
    'the picker lists every conversation and sends to the one tapped',
    (tester) async {
      IncomingShareTarget? sent;
      await tester.pumpWidget(
        _localizedApp(
          IncomingShareTargetDialog(
            share: const IncomingShare(
              id: 'share-3',
              text: 'hello',
              file: null,
            ),
            loadAccounts: () async => const [
              IncomingShareAccount(
                id: 'account-a',
                label: 'alice · cloud.example',
                rooms: [IncomingShareRoom(token: 'room-a', label: 'Project')],
              ),
              IncomingShareAccount(
                id: 'account-b',
                label: 'bob · other.example',
                rooms: [IncomingShareRoom(token: 'room-b', label: 'Team')],
              ),
            ],
            send: (target) async => sent = target,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Every conversation of every account is on screen at once, under its
      // account's heading - no picker has to be opened first.
      expect(find.text('alice · cloud.example'), findsOneWidget);
      expect(find.text('bob · other.example'), findsOneWidget);
      expect(find.text('Project'), findsOneWidget);
      expect(find.text('Team'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('incoming-share-send')))
            .onPressed,
        isNull,
      );

      await tester.tap(
        find.byKey(const Key('incoming-share-room-account-b-room-b')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('incoming-share-send')));
      await tester.pumpAndSettle();

      expect(sent?.accountId, 'account-b');
      expect(sent?.roomToken, 'room-b');
    },
  );

  testWidgets('the picker searches once there are enough conversations', (
    tester,
  ) async {
    IncomingShareTarget? sent;
    await tester.pumpWidget(
      _localizedApp(
        IncomingShareTargetDialog(
          share: const IncomingShare(id: 'share-5', text: 'hello', file: null),
          loadAccounts: () async => [
            IncomingShareAccount(
              id: 'account-a',
              label: 'alice',
              rooms: [
                for (var index = 0; index < 9; index++)
                  IncomingShareRoom(
                    token: 'room-$index',
                    label: index == 7 ? 'Roadmap' : 'Room $index',
                  ),
              ],
            ),
          ],
          send: (target) async => sent = target,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('incoming-share-search')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('incoming-share-search')),
      'road',
    );
    await tester.pumpAndSettle();
    expect(find.text('Roadmap'), findsOneWidget);
    expect(find.text('Room 0'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('incoming-share-search')),
      'nothing matches this',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('incoming-share-no-matches')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('incoming-share-search')),
      'road',
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('incoming-share-room-account-a-room-7')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('incoming-share-send')));
    await tester.pumpAndSettle();

    expect(sent?.roomToken, 'room-7');
  });

  testWidgets(
    'a recipient loads their picture from their own account after retry',
    (tester) async {
      const account = StoredAccount(
        id: 'account-a',
        serverUrl: 'https://cloud.example.invalid',
        loginName: 'user',
        serverProductName: 'Nextcloud',
        talkFeaturesJson: '[]',
        selected: true,
        createdAtMillis: 0,
      );
      final room = _shareRoom(
        account.id,
      ).copyWith(roomType: 1, roomName: 'recipient');
      final requested = <ConversationAvatarProviderKey>[];
      var attempts = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            conversationAvatarProvider.overrideWith((ref, key) async {
              requested.add(key);
              return ConversationAvatarImage(
                body: base64Decode(
                  'R0lGODlhAQABAIAAAAAAAP///ywAAAAAAQABAAACAUwAOw==',
                ),
                contentType: 'image/gif',
                isCustomAvatar: true,
              );
            }),
          ],
          child: _localizedApp(
            IncomingShareTargetDialog(
              share: const IncomingShare(id: 'text', text: 'hello', file: null),
              loadAccounts: () async {
                if (++attempts == 1) throw StateError('offline');
                return loadIncomingShareAccounts(
                  accounts: [account],
                  forFile: false,
                  conversations: (_) async => [room],
                  acceptsFiles: (_, _) async => true,
                );
              },
              send: (_) async {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(attempts, 2);
      expect(requested.single.account.id, account.id);
      expect(requested.single.uri.pathSegments, contains('recipient'));
      final tile = find.byKey(
        Key('incoming-share-room-${account.id}-${room.token}'),
      );
      expect(
        find.descendant(of: tile, matching: find.byType(Image)),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'phone keyboard keeps the search focused and a hidden recipient cannot be sent',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);
      addTearDown(tester.view.reset);
      IncomingShareTarget? sent;
      await tester.pumpWidget(
        _localizedApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<bool>(
                context: context,
                builder: (_) => IncomingShareTargetDialog(
                  share: const IncomingShare(
                    id: 'text',
                    text: 'hello',
                    file: null,
                    shortcutId: 'account|old',
                  ),
                  loadAccounts: () async => const [
                    IncomingShareAccount(
                      id: 'account',
                      label: 'Account',
                      rooms: [
                        IncomingShareRoom(token: 'old', label: 'Old choice'),
                        IncomingShareRoom(token: 'new', label: 'New choice'),
                      ],
                    ),
                  ],
                  send: (target) async => sent = target,
                ),
              ),
              child: const Text('Open picker'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open picker'));
      await tester.pumpAndSettle();
      final search = find.byKey(const Key('incoming-share-search'));
      await tester.tap(search);
      tester.view.viewInsets = const FakeViewPadding(bottom: 360);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );
      await tester.enterText(search, 'new');
      await tester.pumpAndSettle();
      expect(find.text('Old choice'), findsNothing);
      final send = find.byKey(const Key('incoming-share-send'));
      final scroll = find.byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.down,
      );
      await tester.scrollUntilVisible(
        send.hitTestable(),
        100,
        scrollable: scroll,
      );
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(send).onPressed, isNull);
      final tile = find.byKey(const Key('incoming-share-room-account-new'));
      await tester.ensureVisible(tile);
      await tester.pumpAndSettle();
      await tester.tap(tile);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(sent?.roomToken, 'new');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a large target list builds rows lazily and reaches the end', (
    tester,
  ) async {
    IncomingShareTarget? sent;
    await tester.pumpWidget(
      _localizedApp(
        IncomingShareTargetDialog(
          share: const IncomingShare(
            id: 'share-many',
            text: 'hello',
            file: null,
          ),
          loadAccounts: () async => [
            IncomingShareAccount(
              id: 'account-a',
              label: 'alice',
              rooms: [
                for (var index = 0; index < 80; index++)
                  IncomingShareRoom(token: 'room-$index', label: 'Room $index'),
              ],
            ),
          ],
          send: (target) async => sent = target,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final listFinder = find.byKey(const Key('incoming-share-room-list'));
    final list = tester.widget<ListView>(listFinder);
    expect(list.childrenDelegate, isA<SliverChildBuilderDelegate>());
    expect(
      find.byKey(const Key('incoming-share-room-account-a-room-79')),
      findsNothing,
      reason: 'off-screen room widgets must not be built up front',
    );

    await tester.scrollUntilVisible(
      find
          .byKey(const Key('incoming-share-room-account-a-room-79'))
          .hitTestable(),
      400,
      scrollable: find.descendant(
        of: listFinder,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('incoming-share-room-account-a-room-79')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('incoming-share-send')));
    await tester.pumpAndSettle();

    expect(sent?.roomToken, 'room-79');
  });

  testWidgets('a file share says so when no server takes attachments', (
    tester,
  ) async {
    await tester.pumpWidget(
      _localizedApp(
        IncomingShareTargetDialog(
          share: const IncomingShare(
            id: 'share-8',
            text: null,
            file: IncomingSharedFile(
              path: '/tmp/probe.png',
              mimeType: 'image/png',
              displayName: 'probe.png',
              byteLength: 12,
              sha256: 'deadbeef',
            ),
          ),
          // The host drops such accounts before the dialog sees them, so an
          // empty list is exactly what a file share meets on a server with
          // attachments turned off.
          loadAccounts: () async => const <IncomingShareAccount>[],
          send: (_) async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('incoming-share-no-targets')), findsOneWidget);
    expect(
      find.text(
        'None of your accounts takes file attachments. Their servers '
        'have them turned off; text can still be shared.',
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('incoming-share-send')))
          .onPressed,
      isNull,
    );
  });

  testWidgets('a file share offers the account whose server took the file', (
    tester,
  ) async {
    IncomingShareTarget? sent;
    await tester.pumpWidget(
      _localizedApp(
        IncomingShareTargetDialog(
          share: const IncomingShare(
            id: 'share-9',
            text: null,
            file: IncomingSharedFile(
              path: '/tmp/probe.png',
              mimeType: 'image/png',
              displayName: 'probe.png',
              byteLength: 12,
              sha256: 'deadbeef',
            ),
          ),
          // The other half of the pair above: the host keeps the accounts
          // whose profile came back enabled, and the dialog must offer them
          // for a file exactly as it does for text. Which accounts survive is
          // decided upstream, against the capability profile, and is covered
          // in chat_attachment_context_test.dart - rendering the host here
          // would reach live providers and never settle.
          loadAccounts: () async => const [
            IncomingShareAccount(
              id: 'account-a',
              label: 'alice',
              rooms: [IncomingShareRoom(token: 'room-a', label: 'Project')],
            ),
          ],
          send: (target) async => sent = target,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('incoming-share-no-targets')), findsNothing);
    expect(find.text('probe.png'), findsOneWidget);

    await tester.tap(
      find.byKey(const Key('incoming-share-room-account-a-room-a')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('incoming-share-send')));
    await tester.pumpAndSettle();

    expect(sent?.roomToken, 'room-a');
  });

  testWidgets('send failure keeps the picker open for retry', (tester) async {
    await tester.pumpWidget(
      _localizedApp(
        IncomingShareTargetDialog(
          share: const IncomingShare(id: 'share-4', text: 'hello', file: null),
          loadAccounts: () async => const [
            IncomingShareAccount(
              id: 'account-a',
              label: 'alice',
              rooms: [IncomingShareRoom(token: 'room-a', label: 'Project')],
            ),
          ],
          send: (_) => Future<void>.error(StateError('offline')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('incoming-share-room-account-a-room-a')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('incoming-share-send')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('incoming-share-target-dialog')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('incoming-share-error')), findsOneWidget);
  });
}

Widget _localizedApp(Widget home) => MaterialApp(
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: home),
);

final class _FakeIncomingSharePlatform implements IncomingSharePlatform {
  _FakeIncomingSharePlatform({this.launch});

  final IncomingShare? launch;
  final StreamController<IncomingShare> _opened =
      StreamController<IncomingShare>.broadcast();

  void open(IncomingShare share) => _opened.add(share);

  @override
  Stream<IncomingShare> get shareOpened => _opened.stream;

  @override
  Future<IncomingShare?> getLaunchShare() async => launch;

  @override
  Future<void> complete(String id) async {}

  @override
  Future<void> dispose() => _opened.close();
}

final class _QueuedIncomingSharePlatform implements IncomingSharePlatform {
  _QueuedIncomingSharePlatform(this.launches);

  final List<IncomingShare> launches;
  final List<String> completed = [];
  final StreamController<IncomingShare> _opened =
      StreamController<IncomingShare>.broadcast();

  @override
  Stream<IncomingShare> get shareOpened => _opened.stream;

  @override
  Future<IncomingShare?> getLaunchShare() async {
    return launches.isEmpty ? null : launches.removeAt(0);
  }

  @override
  Future<void> complete(String id) async => completed.add(id);

  @override
  Future<void> dispose() => _opened.close();
}

final class _ShareLockStore implements AppLockStore {
  @override
  Future<bool> readEnabled() async => true;

  @override
  Future<void> writeEnabled(bool value) async {}
}

final class _ShareLockAuthenticator implements AppLockAuthenticator {
  _ShareLockAuthenticator(this._result);

  final Future<bool> _result;

  @override
  Future<bool> authenticate(String reason) => _result;

  @override
  Future<bool> isSupported() async => true;
}

CachedConversation _shareRoom(String accountId) => CachedConversation(
  accountId: accountId,
  token: 'room-${accountId.split('-').last.padLeft(4, '0')}',
  displayName: 'Room $accountId',
  description: '',
  lastActivity: 0,
  unreadMessages: 0,
  favorite: false,
  isArchived: false,
  readOnly: 0,
  roomType: 2,
  roomName: accountId,
  objectType: '',
  avatarVersion: '',
  isCustomAvatar: false,
  rawJson: '{}',
);
