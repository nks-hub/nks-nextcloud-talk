import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nextcloudtalk/app_providers.dart';
import 'package:nextcloudtalk/data/account_repository.dart';
import 'package:nextcloudtalk/data/app_database.dart';
import 'package:nextcloudtalk/data/chat_media_repository.dart';
import 'package:nextcloudtalk/features/chat/media/photo_note_signals.dart';
import 'package:nextcloudtalk/features/chat/media/photo_notes.dart';
import 'package:nextcloudtalk/network/nextcloud_api.dart';

import 'owntalk_extensions_test_support.dart';
import 'test_support.dart';

void main() {
  late AppDatabase db;
  late StoredAccount account;
  late HttpNextcloudApi api;
  late ChatMediaRepository media;
  late MemoryCredentialVault vault;
  late FakeOwnTalkServer server;
  late List<Map<String, dynamic>> notes;
  late List<http.Request> calls;
  late String version;
  late bool permitted;
  late DateTime now;
  late Directory seen;
  List<String>? summaries;
  int? writeError, readError;
  Completer<void>? holdRead;
  late bool editable, loseResponse;
  setUp(() async {
    db = openTestDatabase();
    account = await AccountRepository(db).upsertAccount(
      accountId: 'account-a',
      serverUrl: 'https://cloud.example.invalid/nc',
      loginName: 'fixture-user',
      serverProductName: 'Nextcloud',
      createdAt: DateTime.utc(2026),
    );
    vault = MemoryCredentialVault()..values[account.id] = 'fixture-password';
    server = FakeOwnTalkServer(
      capability: ownTalkCapabilityJson(features: ['chat.photoNotes']),
    );
    version = 'revision-a';
    permitted = true;
    writeError = readError = null;
    holdRead = null;
    editable = true;
    loseResponse = false;
    summaries = null;
    seen = await Directory.systemTemp.createTemp('photo-notes-seen');
    notes = [];
    calls = [];
    now = DateTime.utc(2026);
    api = HttpNextcloudApi(
      clock: () => now,
      client: MockClient((r) async {
        if (r.url.path.endsWith('/room/rooma123/photo-notes')) {
          (summaries ??= []).add(r.url.queryParameters['photos']!);
          final last = notes.isEmpty
              ? null
              : (notes.last['replies'] as List).lastOrNull ?? notes.last;
          return ocsResponse(200, {
            'items': [
              if (last != null)
                {
                  'messageId': 10,
                  'fileId': 47,
                  'version': version,
                  'pins': notes.length,
                  'replies': notes.fold(
                    0,
                    (n, pin) => n + (pin['replies'] as List).length,
                  ),
                  'last': {
                    'pinId': notes.last['id'],
                    'id': last['id'],
                    'author': last['author'],
                    'body': last['body'],
                  },
                },
            ],
          });
        }
        if (!r.url.path.contains('/photo/')) return server.handle(r);
        calls.add(r);
        final base =
            '/nc/ocs/v2.php/apps/owntalk_extensions/api/v1/room/rooma123/photo/10/47/notes';
        expectSync(r.url.path, startsWith(base));
        if (!permitted) return ocsResponse(404, {});
        final body = r.method == 'POST'
            ? jsonDecode(r.body) as Map<String, dynamic>
            : null;
        final asked = body?['version'] ?? r.url.queryParameters['version'];
        if (asked != version && (body != null || asked != null)) {
          return ocsResponse(409, {});
        }
        if (body != null) {
          if (writeError case final status?) return ocsResponse(status, {});
          final entry = {
            'id': body['requestId'],
            'author': 'fixture-user',
            'body': body['body'],
          };
          if (r.url.path == base) {
            notes.add({
              ...entry,
              'x': body['x'],
              'y': body['y'],
              'replies': <Map<String, dynamic>>[],
            });
          } else {
            expectSync(r.url.path, '$base/${notes.single['id']}/replies');
            (notes.single['replies'] as List).add(entry);
          }
        }
        if (body != null && loseResponse) return ocsResponse(503, {});
        if (body == null && readError != null) {
          return ocsResponse(readError!, {});
        }
        final response = ocsResponse(200, {
          'version': version,
          'canEdit': editable,
          'notes': notes,
        });
        if (body == null && holdRead != null) await holdRead!.future;
        return response;
      }),
    );
    media = ChatMediaRepository(
      vault,
      client: MockClient((r) async {
        expectSync(
          r.url.path,
          '/nc/remote.php/dav/files/fixture-user/Talk/picture.png',
        );
        return http.Response.bytes(
          base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR4nGP6zwAAAgcBApocMXEAAAAASUVORK5CYII=',
          ),
          200,
          headers: {'content-type': 'image/png', 'etag': '"$version"'},
        );
      }),
    );
  });
  tearDown(() async {
    api.close();
    media.close();
    await db.close();
    try {
      await seen.delete(recursive: true);
    } on FileSystemException {
      // Windows keeps a file that is still being written.
    }
  });
  NotedPhoto photo() => (
    account: account,
    target: (room: 'rooma123', message: 10, file: 47),
    repository: media,
    uri: Uri.parse(
      '${account.serverUrl}/remote.php/dav/files/fixture-user/Talk/picture.png',
    ),
    contentType: 'image/png',
    name: 'picture.png',
  );
  Widget app([Widget? child]) => ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      credentialVaultProvider.overrideWithValue(vault),
      nextcloudApiProvider.overrideWithValue(api),
      photoNoteSeenStoreProvider.overrideWith(
        (ref) => PhotoNoteSeenStore(directory: seen),
      ),
    ],
    child: localizedTestApp(
      home: Scaffold(body: child ?? PhotoNotesButton(photo: photo())),
    ),
  );
  Map<String, dynamic> note(
    String id,
    String author,
    String body, {
    double x = .5,
    List<Map<String, dynamic>> replies = const [],
  }) => {
    'id': id,
    'x': x,
    'y': .5,
    'author': author,
    'body': body,
    'createdAt': 1770000000,
    'replies': [...replies],
  };
  Future<void> ready(WidgetTester t, Finder f) =>
      pumpUntilCondition(t, () => f.hitTestable().evaluate().isNotEmpty);
  Future<void> tap(WidgetTester t, Finder f) async {
    await t.ensureVisible(f);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(f);
    await t.pump();
  }

  Future<void> open(WidgetTester t) async {
    await t.pumpWidget(app());
    final button = find.byKey(const Key('open-photo-notes'));
    await ready(t, button);
    await tap(t, button);
    await pumpUntilCondition(
      t,
      () =>
          find.text('Add pin').hitTestable().evaluate().isNotEmpty ||
          find.text('Reload photo').evaluate().isNotEmpty,
      timeout: const Duration(seconds: 8),
    );
    expect(
      find.text('Add pin'),
      findsOneWidget,
      reason:
          'requests=${calls.length} text=${t.widgetList<Text>(find.byType(Text)).map((x) => x.data)}',
    );
  }

  for (final width in [390.0, 1180.0]) {
    testWidgets('positions a pin, adds a reply, then reopens at width $width', (
      t,
    ) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = Size(width, 844);
      addTearDown(t.view.reset);
      await open(t);
      await tap(t, find.text('Add pin'));
      final rect = t.getRect(find.byKey(const Key('photo-pin-surface')));
      await t.tapAt(rect.topLeft + Offset(rect.width * .65, rect.height * .3));
      await t.pump();
      await t.enterText(find.byType(TextField), 'This connector?');
      await tap(t, find.byKey(const Key('photo-save-pin')));
      await pumpUntilCondition(
        t,
        () =>
            notes.length == 1 &&
            find.byKey(const Key('photo-send-reply')).evaluate().isNotEmpty,
      );
      expect(notes.single['x'], closeTo(.65, .005));
      expect(notes.single['y'], closeTo(.3, .005));
      await t.enterText(find.byType(TextField), 'Yes, that one.');
      await tap(t, find.byTooltip('Pin 1'));
      expect(find.text('Yes, that one.'), findsOneWidget);
      await tap(t, find.byKey(const Key('photo-send-reply')));
      await pumpUntilCondition(
        t,
        () => t
            .widgetList<SelectableText>(find.byType(SelectableText))
            .any((w) => w.data == 'Yes, that one.'),
      );
      Navigator.of(t.element(find.byKey(const Key('photo-pin-surface')))).pop();
      await t.pumpAndSettle();
      await tap(t, find.byKey(const Key('open-photo-notes')));
      await ready(t, find.text('This connector?'));
      await tap(t, find.text('This connector?'));
      expect(find.text('Yes, that one.'), findsOneWidget);
      version = 'revision-b';
      await tap(t, find.byTooltip('Refresh'));
      await pumpUntilCondition(
        t,
        () => find.textContaining('The photo changed.').evaluate().isNotEmpty,
      );
      expect(find.text('Yes, that one.'), findsNothing);
      expect(calls.where((c) => c.method == 'POST'), hasLength(2));
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(milliseconds: 50));
    });
  }
  testWidgets(
    'without the capability no notes action or notes request is made',
    (t) async {
      server.capability = null;
      await t.pumpWidget(app());
      await pumpUntilCondition(t, () => server.requests.isNotEmpty);
      await t.pump(const Duration(milliseconds: 150));
      expect(find.byKey(const Key('open-photo-notes')), findsNothing);
      expect(calls, isEmpty);
    },
  );
  testWidgets(
    'zoom, keyboard placement and cancel leave the original photo untouched',
    (t) async {
      await open(t);
      await tap(t, find.byTooltip('Zoom in'));
      final zoom = t
          .widget<InteractiveViewer>(find.byType(InteractiveViewer))
          .transformationController!;
      expect(zoom.value.getMaxScaleOnAxis(), greaterThan(1));
      await tap(t, find.text('Add pin'));
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump();
      await t.enterText(find.byType(TextField), 'Unsaved');
      await tap(t, find.text('Cancel'));
      await ready(t, find.text('Discard'));
      await tap(t, find.text('Discard'));
      await t.pumpAndSettle();
      expect(find.text('Add pin').hitTestable(), findsOneWidget);
      expect(find.byKey(const Key('photo-save-pin')), findsNothing);
      expect(find.text('Unsaved'), findsNothing);
      expect(zoom.value.getMaxScaleOnAxis(), greaterThan(1));
      expect(notes, isEmpty);
      expect(calls.where((r) => r.method == 'POST'), isEmpty);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(milliseconds: 50));
    },
  );
  testWidgets('a direct tap starts a pin and moving it keeps its text', (
    t,
  ) async {
    notes.add(note('first', 'bob', 'Already here', x: .75));
    await open(t);
    await t.pumpAndSettle();
    final surface = find.byKey(const Key('photo-pin-surface'));
    final field = find.byType(TextField);
    final save = find.byKey(const Key('photo-save-pin'));
    final image = t.getRect(surface);
    await t.tapAt(image.topLeft + Offset(image.width * .25, image.height * .3));
    await t.pumpAndSettle();
    expect(save, findsOneWidget);
    await t.enterText(field, 'Watch this spot');
    await t.pumpAndSettle();

    // A visible old marker must let the tap through to the new pin.
    final existing = find.byTooltip('Pin 1');
    await t.tapAt(t.getCenter(existing));
    await t.pumpAndSettle();
    final marker = t.getCenter(find.byTooltip('Pin +'));
    expect((marker - t.getCenter(existing)).distance, lessThan(.1));
    expect(t.widget<TextField>(field).controller!.text, 'Watch this spot');
    expect(find.byKey(const Key('photo-send-reply')), findsNothing);

    final moved = t.getRect(surface);
    await t.tapAt(moved.topLeft + Offset(moved.width * .6, moved.height * .8));
    await t.pumpAndSettle();
    expect(t.widget<TextField>(field).controller!.text, 'Watch this spot');
    await tap(t, save);
    await pumpUntilCondition(t, () => notes.length == 2);
    expect(notes.last['body'], 'Watch this spot');
    expect(notes.last['x'], closeTo(.6, .005));
    expect(notes.last['y'], closeTo(.8, .005));
    expect(calls.where((r) => r.method == 'POST'), hasLength(1));
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(milliseconds: 50));
  });
  testWidgets('numpad Enter confirms the point moved with arrow keys', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(1180, 844);
    addTearDown(t.view.reset);
    notes.add(note('first', 'bob', 'Existing point', x: .2));
    await open(t);
    await tap(t, find.text('Add pin'));
    expect(find.byTooltip('Pin 1'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await t.sendKeyEvent(LogicalKeyboardKey.numpadEnter);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'Keyboard point');
    await tap(t, find.byKey(const Key('photo-save-pin')));
    await pumpUntilCondition(t, () => notes.length == 2);
    expect(notes.last['x'], closeTo(.52, .005));
    expect(notes.last['y'], closeTo(.48, .005));
    expect(notes.last['body'], 'Keyboard point');
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(milliseconds: 50));
  });
  testWidgets('zoom keeps pin size and selecting an edge pin brings it back', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    notes.addAll([
      note('edge', 'bob', 'Left edge', x: 0),
      note('center', 'bob', 'Middle'),
    ]);
    await open(t);
    await t.pumpAndSettle();
    final edge = find.byTooltip('Pin 1');
    final center = find.byTooltip('Pin 2');
    final viewer = find.byType(InteractiveViewer);
    final photo = find.byKey(const Key('photo-pin-surface'));
    expect(t.getRect(edge).left, greaterThanOrEqualTo(t.getRect(photo).left));
    expect(edge.hitTestable(), findsOneWidget);
    final diameter = t.getRect(center).width;
    for (var i = 0; i < 6; i++) {
      await t.tap(find.byTooltip('Zoom in'));
      await t.pump();
    }
    final zoom = t.widget<InteractiveViewer>(viewer).transformationController!;
    final scale = zoom.value.getMaxScaleOnAxis();
    expect(scale, greaterThan(1));
    expect(t.getRect(center).width, closeTo(diameter, .01));
    expect(t.getRect(viewer).overlaps(t.getRect(edge)), isFalse);
    await tap(t, find.text('Left edge'));
    await t.pumpAndSettle();
    expect(edge.hitTestable(), findsOneWidget);
    expect(
      t.getRect(edge).left,
      greaterThanOrEqualTo(t.getRect(viewer).left - .01),
    );
    expect(t.getRect(edge).width, closeTo(diameter, .01));
    expect(zoom.value.getMaxScaleOnAxis(), closeTo(scale, .001));
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(milliseconds: 50));
  });
  testWidgets('switching pins on the photo restores each unsent reply', (
    t,
  ) async {
    notes.addAll([
      note('left', 'bob', 'Left side', x: .25),
      note('right', 'bob', 'Right side', x: .75),
    ]);
    await open(t);
    await t.pumpAndSettle();
    final field = find.byType(TextField);
    Future<void> select(int number, String original, String draft) async {
      await t.tap(find.byTooltip('Pin $number'));
      await t.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) => w is SelectableText && w.data == original,
        ),
        findsOneWidget,
      );
      expect(t.widget<TextField>(field).controller!.text, draft);
    }

    await select(1, 'Left side', '');
    await t.enterText(field, 'Draft for the left');
    await t.pump();
    await select(2, 'Right side', '');
    await t.enterText(field, 'Draft for the right');
    await t.pump();
    await select(1, 'Left side', 'Draft for the left');
    await select(2, 'Right side', 'Draft for the right');
    expect(calls.where((r) => r.method == 'POST'), isEmpty);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(milliseconds: 50));
  });
  testWidgets(
    'a long thread can be answered above a phone keyboard without scrolling',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(360, 740);
      addTearDown(t.view.reset);
      notes.add(
        note(
          'first',
          'bob',
          'Start of thread',
          replies: [
            for (var i = 0; i < 30; i++)
              {
                'id': 'reply-$i',
                'author': 'bob',
                'body': 'Earlier reply $i',
                'createdAt': 1770000001 + i,
              },
          ],
        ),
      );
      await open(t);
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Pin 1'));
      await t.pumpAndSettle();
      final field = find.byType(TextField);
      final send = find.byKey(const Key('photo-send-reply'));
      expect(field.hitTestable(), findsOneWidget);
      await t.showKeyboard(field);
      t.view.viewInsets = const FakeViewPadding(bottom: 320);
      await t.pumpAndSettle();
      const reply = 'First line\nSecond line';
      await t.enterText(field, reply);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(field.hitTestable(), findsOneWidget);
      expect(send.hitTestable(), findsOneWidget);
      expect(t.getBottomRight(send).dy, lessThanOrEqualTo(740 - 320));
      await t.tap(send);
      await t.pump();
      final replies = notes.single['replies'] as List;
      await pumpUntilCondition(t, () => replies.length == 31);
      expect(replies.last['body'], reply);
      expect(calls.where((r) => r.method == 'POST'), hasLength(1));
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(milliseconds: 50));
    },
  );
  testWidgets('the badge counts pins, marks unread posts and opens the pin '
      'the newest one is on', (t) async {
    server.capability = ownTalkCapabilityJson(
      features: ['chat.photoNotes', 'chat.photoNotesSummary'],
    );
    notes.addAll([
      note('a', 'fixture-user', 'Too narrow'),
      note(
        'b',
        'fixture-user',
        'And here',
        replies: [
          {
            'id': 'c',
            'author': 'bob',
            'body': 'Fixed',
            'createdAt': 1770000100,
          },
        ],
      ),
    ]);
    await t.pumpWidget(app(PhotoNotesBadge(photo: photo())));
    final badge = find.byKey(const Key('photo-notes-badge-10-47'));
    final unread = find.byKey(const Key('photo-notes-unread'));
    await ready(t, unread);
    expect(summaries, ['10:47']);
    expect(
      find.descendant(of: badge, matching: find.text('2')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: badge, matching: find.text('1')),
      findsOneWidget,
    );
    expect(find.text('bob: Fixed'), findsOneWidget);

    await tap(t, badge);
    await ready(t, find.text('Fixed'));
    expect(find.text('Pin 2'), findsOneWidget);
    Navigator.of(t.element(find.byKey(const Key('photo-pin-surface')))).pop();
    await t.pumpAndSettle();
    await pumpUntilCondition(t, () => unread.evaluate().isEmpty);
    expect(badge, findsOneWidget);
    await pumpUntilCondition(t, () => summaries!.length > 1);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(milliseconds: 50));
  });
  testWidgets('a photo without pins has no badge, and neither has a server '
      'that cannot count them', (t) async {
    await t.pumpWidget(app(PhotoNotesBadge(photo: photo())));
    await pumpUntilCondition(t, () => server.requests.isNotEmpty);
    await t.pump(const Duration(milliseconds: 500));
    expect(summaries, isNull);

    await t.pumpWidget(const SizedBox.shrink());
    server.capability = ownTalkCapabilityJson(
      features: ['chat.photoNotes', 'chat.photoNotesSummary'],
    );
    now = now.add(api.capabilityCacheTtl);
    await t.pumpWidget(app(PhotoNotesBadge(photo: photo())));
    await pumpUntilCondition(t, () => summaries != null);
    await t.pump(const Duration(milliseconds: 50));
    expect(find.byType(InkWell), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(milliseconds: 50));
  });
  testWidgets('pins are drawn over the picture where they were placed', (
    t,
  ) async {
    notes.addAll([
      note('a', 'bob', 'Left', x: .25),
      note('b', 'bob', 'Right', x: .75),
    ]);
    await t.pumpWidget(
      app(
        Center(
          child: PhotoPinsOverlay(
            photo: photo(),
            child: const SizedBox(key: Key('picture'), width: 400, height: 200),
          ),
        ),
      ),
    );
    final right = find.byKey(const Key('photo-pin-b'));
    await ready(t, right);
    final picture = t.getRect(find.byKey(const Key('picture')));
    expect(picture.size, const Size(400, 200));
    expect(t.getCenter(right), picture.topLeft + const Offset(300, 100));
    await tap(t, right);
    await ready(t, find.text('Right'));
    expect(find.text('Pin 2'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(milliseconds: 50));
  });
  testWidgets('a full photo retains the typed note and original pins', (
    t,
  ) async {
    await open(t);
    await tap(t, find.text('Add pin'));
    await t.tap(find.byKey(const Key('photo-pin-surface')));
    await t.pump();
    await t.enterText(find.byType(TextField), 'Keep this text');
    writeError = 422;
    await tap(t, find.byKey(const Key('photo-save-pin')));
    await pumpUntilCondition(
      t,
      () => find.textContaining('notes limit').evaluate().isNotEmpty,
    );
    expect(
      t.widget<TextField>(find.byType(TextField)).controller!.text,
      'Keep this text',
    );
    expect(find.byKey(const Key('photo-pin-surface')), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(milliseconds: 50));
  });
  testWidgets('disabling the extension removes open notes and entry button', (
    t,
  ) async {
    await open(t);
    final count = calls.length;
    server.capability = null;
    now = now.add(api.capabilityCacheTtl);
    await tap(t, find.byTooltip('Refresh'));
    await ready(t, find.text('This photo is no longer available.'));
    expect(find.byKey(const Key('photo-pin-surface')), findsNothing);
    expect(calls, hasLength(count));
    Navigator.of(
      t.element(find.text('This photo is no longer available.')),
    ).pop();
    await t.pumpAndSettle();
    expect(find.byKey(const Key('open-photo-notes')), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(milliseconds: 50));
  });
  testWidgets('losing access hides previously visible replies', (t) async {
    notes.add({
      'id': 'f1',
      'x': .5,
      'y': .2,
      'author': 'first',
      'body': 'private note',
      'replies': [],
    });
    await open(t);
    await ready(t, find.text('private note'));
    permitted = false;
    await tap(t, find.byTooltip('Refresh'));
    await pumpUntilCondition(
      t,
      () =>
          find.text('This photo is no longer available.').evaluate().isNotEmpty,
    );
    expect(find.text('private note'), findsNothing);
    expect(find.byKey(const Key('photo-pin-surface')), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(milliseconds: 50));
  });

  final send = find.byKey(const Key('photo-send-reply'));
  final field = find.byType(TextField);
  final signals = photoNoteSignalsProvider((
    accountId: 'account-a',
    roomToken: 'rooma123',
  ));
  void signal(WidgetTester t, Finder target) {
    final scope = ProviderScope.containerOf(t.element(target), listen: false);
    expect(scope.exists(signals), isTrue);
    scope.read(signals).emit();
  }

  Future<void> thread(WidgetTester t) async {
    notes.add(note('one', 'bob', 'Check this'));
    await open(t);
    await tap(t, find.text('Check this'));
    await ready(t, field);
  }

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(milliseconds: 50));
  }

  testWidgets(
    'two clients exchange replies while typing without losing the cursor',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(900, 800);
      addTearDown(t.view.reset);
      notes.add(note('one', 'bob', 'Check this'));
      Widget client(String key) => Expanded(
        child: KeyedSubtree(key: Key(key), child: app()),
      );
      await t.pumpWidget(
        Row(
          textDirection: TextDirection.ltr,
          children: [client('a'), client('b')],
        ),
      );
      Finder at(String key, Finder item) =>
          find.descendant(of: find.byKey(Key(key)), matching: item);
      for (final key in ['a', 'b']) {
        final open = at(key, find.byKey(const Key('open-photo-notes')));
        await ready(t, open);
        await tap(t, open);
        final pin = at(key, find.text('Check this'));
        await ready(t, pin);
        await tap(t, pin);
        await ready(t, at(key, field));
      }
      await t.enterText(at('b', field), 'From B');
      final editor = t.widget<TextField>(at('b', field)).controller!;
      editor.selection = const TextSelection.collapsed(offset: 3);
      await t.enterText(at('a', field), 'From A');
      await tap(t, at('a', send));
      await pumpUntilCondition(
        t,
        () => t.widget<TextField>(at('a', field)).controller!.text.isEmpty,
      );
      expect(at('a', find.text('From A')), findsOneWidget);
      expect(at('b', find.text('From A')), findsNothing);
      final before = calls.length;
      signal(t, at('b', field));
      signal(t, at('b', field));
      await t.pump(const Duration(milliseconds: 200));
      await pumpUntilCondition(
        t,
        () => at('b', find.text('From A')).evaluate().isNotEmpty,
        timeout: const Duration(seconds: 2),
        frame: Duration.zero,
      );
      expect(calls.length, before + 1);
      expect(editor.text, 'From B');
      expect(editor.selection.baseOffset, 3);
      await tap(t, at('b', send));
      await pumpUntilCondition(t, () => editor.text.isEmpty);
      expect(at('b', find.text('From B')), findsOneWidget);
      signal(t, at('a', field));
      await ready(t, at('a', find.text('From B')));
      expect((notes.single['replies'] as List).map((r) => r['body']), [
        'From A',
        'From B',
      ]);
      await close(t);
    },
  );

  testWidgets('a slow read never blocks send or restores an older snapshot', (
    t,
  ) async {
    await thread(t);
    final old = holdRead = Completer<void>();
    final before = calls.length;
    await tap(t, find.byTooltip('Refresh'));
    await pumpUntilCondition(t, () => calls.length > before);
    await t.enterText(field, 'Send now');
    await tap(t, send);
    await pumpUntilCondition(
      t,
      () => (notes.first['replies'] as List).isNotEmpty,
      timeout: const Duration(seconds: 2),
    );
    await pumpUntilCondition(
      t,
      () => t.widget<TextField>(field).controller!.text.isEmpty,
      timeout: const Duration(seconds: 2),
    );
    old.complete();
    holdRead = null;
    await t.pumpAndSettle();
    expect(find.text('Send now'), findsOneWidget);
    expect(calls.where((r) => r.method == 'POST'), hasLength(1));
    await close(t);
  });

  testWidgets(
    'the fallback recovers, pauses in background and checks edit rights on resume',
    (t) async {
      await thread(t);
      await t.enterText(field, 'Keep writing');
      readError = 503;
      await t.pump(const Duration(seconds: 4));
      await ready(t, find.textContaining('Retrying'));
      expect(t.widget<TextField>(field).readOnly, isFalse);
      readError = null;
      (notes.first['replies'] as List).add(note('two', 'bob', 'After outage'));
      await t.pump(const Duration(seconds: 4));
      await ready(t, find.text('After outage'));
      expect(find.textContaining('Retrying'), findsNothing);
      final previous = calls.length;
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      signal(t, field);
      await t.pump(const Duration(minutes: 1));
      expect(calls.length, previous);
      editable = false;
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await ready(t, find.text('This conversation is read-only.'));
      expect(t.widget<TextField>(field).readOnly, isTrue);
      expect(find.text('Keep writing'), findsOneWidget);
      expect(send, findsNothing);
      editable = true;
      signal(t, field);
      await pumpUntilCondition(
        t,
        () => send.evaluate().isNotEmpty,
        timeout: const Duration(seconds: 2),
      );
      expect(t.widget<TextField>(field).controller!.text, 'Keep writing');
      await close(t);
    },
  );

  testWidgets(
    'a retry of the same draft sends the same operation ID and payload',
    (t) async {
      await thread(t);
      writeError = 503;
      await t.enterText(field, 'Try again');
      await tap(t, send);
      await ready(t, find.textContaining('confirm delivery'));
      writeError = null;
      await tap(t, send);
      await pumpUntilCondition(
        t,
        () => t.widget<TextField>(field).controller!.text.isEmpty,
      );
      final writes = calls.where((c) => c.method == 'POST').toList();
      expect(writes, hasLength(2));
      expect(writes.first.body, writes.last.body);
      expect(writes.first.url, writes.last.url);
      expect(notes.single['replies'], hasLength(1));
      await close(t);
    },
  );

  testWidgets('a lost send response is acknowledged by the next snapshot', (
    t,
  ) async {
    await thread(t);
    loseResponse = true;
    await t.enterText(field, 'Just once');
    await tap(t, send);
    await ready(t, find.textContaining('confirm delivery'));
    signal(t, field);
    await pumpUntilCondition(
      t,
      () => t.widget<TextField>(field).controller!.text.isEmpty,
      timeout: const Duration(seconds: 2),
    );
    expect(find.text('Just once'), findsOneWidget);
    expect(find.textContaining('confirm delivery'), findsNothing);
    expect(calls.where((c) => c.method == 'POST'), hasLength(1));
    await close(t);
  });

  testWidgets('back preserves a draft and confirms before leaving the photo', (
    t,
  ) async {
    await thread(t);
    await t.enterText(field, 'Not yet');
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('Draft: Not yet'), findsOneWidget);
    await t.binding.handlePopRoute();
    await ready(t, find.text('Discard'));
    await tap(t, find.text('Cancel'));
    await t.pumpAndSettle();
    await tap(t, find.text('Check this'));
    expect(t.widget<TextField>(field).controller!.text, 'Not yet');
    await close(t);
  });

  testWidgets('a single signal updates the viewer and the conversation badge', (
    t,
  ) async {
    server.capability = ownTalkCapabilityJson(
      features: ['chat.photoNotes', 'chat.photoNotesSummary'],
    );
    await t.pumpWidget(
      app(
        Column(
          children: [
            PhotoNotesButton(photo: photo()),
            PhotoPinsOverlay(
              photo: photo(),
              child: const SizedBox(width: 180, height: 180),
            ),
            PhotoNotesBadge(photo: photo()),
          ],
        ),
      ),
    );
    await pumpUntilCondition(t, () => summaries != null && calls.isNotEmpty);
    await t.pump(const Duration(milliseconds: 100));
    expect(calls, hasLength(1));
    notes.add(note('one', 'bob', 'On the photo'));
    signal(t, find.byKey(const Key('open-photo-notes')));
    await t.pump(const Duration(milliseconds: 200));
    await pumpUntilCondition(
      t,
      () =>
          find.text('bob: On the photo').evaluate().isNotEmpty &&
          find.byKey(const Key('photo-pin-one')).evaluate().isNotEmpty &&
          find.byKey(const Key('photo-notes-unread')).evaluate().isNotEmpty,
      timeout: const Duration(seconds: 2),
      frame: const Duration(milliseconds: 5),
    );
    expect(calls, hasLength(2));
    expect(summaries, hasLength(2));
    expect(find.byKey(const Key('photo-notes-unread')), findsOneWidget);
    await close(t);
  });

  testWidgets('a new post follows the bottom but does not interrupt reading', (
    t,
  ) async {
    notes.add(
      note(
        'one',
        'bob',
        'Question',
        replies: [for (var i = 0; i < 20; i++) note('r$i', 'bob', 'Reply $i')],
      ),
    );
    await open(t);
    await tap(t, find.text('Question'));
    await ready(t, find.text('Reply 19'));
    final replies = notes.single['replies'] as List;
    replies.add(note('r20', 'bob', 'Latest answer'));
    signal(t, field);
    await ready(t, find.text('Latest answer'));
    final thread = find.byType(SingleChildScrollView);
    final controller = t.widget<SingleChildScrollView>(thread).controller!;
    controller.jumpTo(0);
    await t.pumpAndSettle();
    replies.add(note('r21', 'bob', 'Another answer'));
    signal(t, field);
    await pumpUntilCondition(
      t,
      () => find.text('Another answer').evaluate().isNotEmpty,
    );
    await t.pumpAndSettle();
    expect(controller.offset, 0);
    final down = find.byTooltip('Jump to newest messages');
    expect(find.descendant(of: down, matching: find.text('1')), findsOneWidget);
    await t.tap(down);
    await t.pumpAndSettle();
    expect(find.text('Another answer').hitTestable(), findsOneWidget);
    expect(down, findsNothing);
    await close(t);
  });

  String typed(WidgetTester t) => t.widget<TextField>(field).controller!.text;
  Iterable<http.Request> posts() => calls.where((c) => c.method == 'POST');
  void window(WidgetTester t, Size size) {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
  }

  testWidgets('a refused refresh keeps the pins and the text being written', (
    t,
  ) async {
    await thread(t);
    await t.enterText(field, 'Half a reply');
    readError = 403;
    signal(t, field);
    await ready(t, find.textContaining('Retrying'));
    expect(find.text('Check this'), findsOneWidget);
    expect(typed(t), 'Half a reply');
    readError = null;
    await t.pump(const Duration(seconds: 4));
    await pumpUntilCondition(
      t,
      () => find.textContaining('Retrying').evaluate().isEmpty,
    );
    expect(typed(t), 'Half a reply');
    await close(t);
  });

  testWidgets('a reply refused by a locked conversation stays in the field', (
    t,
  ) async {
    await thread(t);
    await t.enterText(field, 'Too late');
    writeError = 403;
    editable = false;
    await tap(t, send);
    await ready(t, find.text('This conversation is read-only.'));
    expect(find.text('Check this'), findsOneWidget);
    expect(typed(t), 'Too late');
    await close(t);
  });

  // 200 % is the largest text Android offers.
  for (final scale in [1.0, 2.0]) {
    testWidgets('a landscape phone keeps line breaks and shows a failed send '
        'above its keyboard at text scale $scale', (t) async {
      window(t, const Size(800, 360));
      t.view.padding = const FakeViewPadding(top: 24);
      t.view.viewPadding = const FakeViewPadding(top: 24);
      await thread(t);
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.platformDispatcher.clearAllTestValues);
      await t.showKeyboard(field);
      t.view.viewInsets = const FakeViewPadding(bottom: 198);
      await t.pumpAndSettle();
      const reply = 'First line\nSecond line';
      await t.enterText(field, reply);
      await t.pumpAndSettle();
      final editor = t.state<EditableTextState>(
        find.descendant(of: field, matching: find.byType(EditableText)),
      );
      final box = editor.renderEditable;
      final caret = box.getLocalRectForCaret(
        const TextPosition(offset: reply.length),
      );
      expect(caret.top, greaterThanOrEqualTo(-1));
      expect(caret.bottom, lessThanOrEqualTo(box.size.height + 1));
      writeError = 503;
      await tap(t, send);
      await pumpUntilCondition(
        t,
        () => find.textContaining('confirm delivery').evaluate().isNotEmpty,
      );
      expect(t.takeException(), isNull);
      expect(t.getBottomRight(send).dy, lessThanOrEqualTo(360 - 198));
      expect(typed(t), reply);
      writeError = null;
      await tap(t, send);
      await pumpUntilCondition(t, () => typed(t).isEmpty);
      expect((notes.single['replies'] as List).single['body'], reply);
      expect(t.takeException(), isNull);
      await close(t);
    });
  }

  testWidgets('a docked keyboard does not rebuild the reply field', (t) async {
    window(t, const Size(620, 700));
    await thread(t);
    await t.showKeyboard(field);
    final editable = find.descendant(
      of: field,
      matching: find.byType(EditableText),
    );
    final editor = t.state(editable);
    t.view.viewInsets = const FakeViewPadding(bottom: 320);
    await t.pumpAndSettle();
    expect(t.state(editable), same(editor));
    expect(t.testTextInput.isVisible, isTrue);
    await close(t);
  });

  testWidgets('sending keeps the phone keyboard open', (t) async {
    await thread(t);
    await t.showKeyboard(field);
    await t.enterText(field, 'Quick answer');
    await tap(t, send);
    expect(
      find.descendant(
        of: send,
        matching: find.byType(CircularProgressIndicator),
      ),
      findsOneWidget,
    );
    expect(t.testTextInput.isVisible, isTrue);
    t.testTextInput.enterText('Quick answer, changed');
    await t.pump();
    expect(typed(t), 'Quick answer');
    await pumpUntilCondition(t, () => typed(t).isEmpty);
    expect(t.testTextInput.isVisible, isTrue);
    expect(posts(), hasLength(1));
    await close(t);
  });

  testWidgets('sending with a stylus or a mouse stays in the reply field', (
    t,
  ) async {
    await thread(t);
    for (final kind in [PointerDeviceKind.stylus, PointerDeviceKind.mouse]) {
      await t.showKeyboard(field);
      await t.enterText(field, 'Sent by ${kind.name}');
      await t.pump();
      await t.tap(send, kind: kind);
      await pumpUntilCondition(t, () => typed(t).isEmpty);
      expect(t.testTextInput.isVisible, isTrue, reason: kind.name);
      expect(t.widget<TextField>(field).focusNode!.hasFocus, isTrue);
    }
    expect(posts(), hasLength(2));
    await close(t);
  });

  testWidgets('moving a pin after a lost response does not save it twice', (
    t,
  ) async {
    await open(t);
    final surface = find.byKey(const Key('photo-pin-surface'));
    await t.tap(surface);
    await t.pumpAndSettle();
    await t.enterText(field, 'Loose screw');
    loseResponse = true;
    await tap(t, find.byKey(const Key('photo-save-pin')));
    await ready(t, find.textContaining('confirm delivery'));
    loseResponse = false;
    final area = t.getRect(surface);
    await t.tapAt(area.topLeft + Offset(area.width * .3, area.height * .3));
    await t.pump();
    await tap(t, find.byKey(const Key('photo-save-pin')));
    await ready(t, send);
    expect(notes, hasLength(1));
    expect(posts(), hasLength(1));
    expect(typed(t), isEmpty);
    await close(t);
  });

  testWidgets('editing a reply after a lost response keeps the new text and '
      'does not send it as a second reply', (t) async {
    await thread(t);
    await t.enterText(field, 'Just once');
    loseResponse = true;
    await tap(t, send);
    await ready(t, find.textContaining('confirm delivery'));
    loseResponse = false;
    await t.enterText(field, 'Just once, please');
    await tap(t, send);
    await pumpUntilCondition(
      t,
      () => find.text('Just once').evaluate().isNotEmpty,
    );
    await t.pumpAndSettle();
    expect(posts(), hasLength(1));
    expect(notes.single['replies'], hasLength(1));
    expect(typed(t), 'Just once, please');

    await tap(t, send);
    await pumpUntilCondition(t, () => typed(t).isEmpty);
    expect(notes.single['replies'], hasLength(2));
    await close(t);
  });

  testWidgets('an edited reply the server never stored is sent once', (
    t,
  ) async {
    await thread(t);
    await t.enterText(field, 'First wording');
    writeError = 503;
    await tap(t, send);
    await ready(t, find.textContaining('confirm delivery'));
    writeError = null;
    await t.enterText(field, 'Better wording');
    await tap(t, send);
    await pumpUntilCondition(t, () => typed(t).isEmpty);
    final replies = notes.single['replies'] as List;
    expect(replies.single['body'], 'Better wording');
    final ids = posts().map((c) => (jsonDecode(c.body) as Map)['requestId']);
    expect(ids.toSet(), hasLength(2));
    await close(t);
  });

  testWidgets('a menu over the viewer leaves its pins, and an open discussion '
      'pauses its updates', (t) async {
    notes.add(note('a', 'bob', 'Left', x: .25));
    await t.pumpWidget(
      app(
        PhotoPinsOverlay(
          photo: photo(),
          child: const SizedBox(width: 400, height: 200),
        ),
      ),
    );
    final pin = find.byKey(const Key('photo-pin-a'));
    await ready(t, pin);
    unawaited(
      showDialog<void>(
        context: t.element(pin),
        builder: (_) => const Dialog(child: Text('Menu')),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('Menu'), findsOneWidget);
    expect(pin, findsOneWidget);
    Navigator.of(t.element(find.text('Menu'))).pop();
    await t.pumpAndSettle();

    int unversioned() => calls
        .where((c) => !c.url.queryParameters.containsKey('version'))
        .length;
    await tap(t, pin);
    await ready(t, find.text('Left'));
    final before = unversioned();
    await t.pump(const Duration(seconds: 25));
    expect(unversioned(), before);
    Navigator.of(t.element(find.byKey(const Key('photo-pin-surface')))).pop();
    await t.pumpAndSettle();
    await pumpUntilCondition(t, () => unversioned() > before);
    await close(t);
  });

  testWidgets('replies keep arriving after two minutes without input, but '
      'count as seen only once the reader is back', (t) async {
    await thread(t);
    // The store finishes a write only while both real and test time advance.
    Future<bool> sawLate() async {
      for (var i = 0; i < 20; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await t.pump();
      }
      return seen
          .listSync(recursive: true)
          .whereType<File>()
          .any((file) => file.readAsStringSync().contains('"late"'));
    }

    await t.pump(const Duration(minutes: 2, seconds: 1));
    (notes.single['replies'] as List).add({
      ...note('late', 'bob', 'Are you there?'),
      'createdAt': 1770000100,
    });
    await t.pump(const Duration(seconds: 5));
    await ready(t, find.text('Are you there?'));
    expect(await sawLate(), isFalse);
    await tap(t, find.byTooltip('Pin 1'));
    expect(await sawLate(), isTrue);
    await close(t);
  });

  testWidgets('an update never moves a photo the reader has panned', (t) async {
    window(t, const Size(390, 844));
    notes.add(note('one', 'bob', 'Check this', x: 0));
    await open(t);
    await tap(t, find.text('Check this'));
    await ready(t, field);
    final viewer = find.byType(InteractiveViewer);
    // Placing the fitted photo rounds its size on some window sizes only.
    bool rounded() {
      final box = Offset.zero & t.getSize(viewer);
      final fitted = Size.square(box.size.shortestSide);
      return Alignment.center.inscribe(fitted, box).size != fitted;
    }

    for (var i = 0; i < 200 && !rounded(); i++) {
      t.view.physicalSize = Size(390, 844.0 + i * .7);
      await t.pumpAndSettle();
    }
    expect(rounded(), isTrue);
    final zoom = t.widget<InteractiveViewer>(viewer).transformationController!;
    final panned = Matrix4.identity()
      ..translateByDouble(-t.getSize(viewer).width * 3, -200, 0, 1)
      ..scaleByDouble(4, 4, 1, 1);
    zoom.value = panned.clone();
    await t.pumpAndSettle();
    (notes.single['replies'] as List).add(note('two', 'bob', 'News'));
    signal(t, field);
    await ready(t, find.text('News'));
    await t.pumpAndSettle();
    expect(zoom.value, panned);
    await close(t);
  });

  testWidgets(
    'the iOS edge swipe leaves an open pin unless a reply is unsent',
    (t) async {
      window(t, const Size(390, 844));
      await thread(t);
      await t.pumpAndSettle();
      Future<void> swipe() async {
        await t.dragFrom(const Offset(4, 600), const Offset(330, 0));
        await t.pumpAndSettle();
      }

      await t.enterText(field, 'Unsent');
      await t.pumpAndSettle();
      await swipe();
      expect(typed(t), 'Unsent');
      await t.enterText(field, '');
      await t.pumpAndSettle();
      await swipe();
      expect(field, findsNothing);
      expect(
        find.byKey(const Key('open-photo-notes')).hitTestable(),
        findsOneWidget,
      );
      await close(t);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('a failed first load does not claim there are no pins', (
    t,
  ) async {
    readError = 503;
    await t.pumpWidget(app());
    final button = find.byKey(const Key('open-photo-notes'));
    await ready(t, button);
    await tap(t, button);
    await ready(t, find.textContaining('Retrying'));
    expect(find.text('No pins yet'), findsNothing);
    readError = null;
    await t.pump(const Duration(seconds: 4));
    await ready(t, find.text('No pins yet'));
    await close(t);
  });

  testWidgets('Escape steps back from a pin and then leaves the photo', (
    t,
  ) async {
    final button = find.byKey(const Key('open-photo-notes'));
    await open(t);
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(button.hitTestable(), findsOneWidget);

    notes.add(note('one', 'bob', 'Check this'));
    await tap(t, button);
    await ready(t, find.text('Check this'));
    await tap(t, find.text('Check this'));
    await ready(t, field);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.text('1 pin'), findsOneWidget);

    await tap(t, find.text('Check this'));
    await ready(t, field);
    await t.showKeyboard(field);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(find.text('1 pin'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(button.hitTestable(), findsOneWidget);
    await close(t);
  });

  testWidgets(
    'Escape closes the text menu of a post before leaving the pin',
    (t) async {
      await thread(t);
      await t.pumpAndSettle();
      final post = find.byWidgetPredicate(
        (w) => w is SelectableText && w.data == 'Check this',
      );
      await t.tapAt(
        t.getTopLeft(post) + const Offset(20, 8),
        buttons: kSecondaryButton,
        kind: PointerDeviceKind.mouse,
      );
      await t.pumpAndSettle();
      expect(find.byType(AdaptiveTextSelectionToolbar), findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(find.byType(AdaptiveTextSelectionToolbar), findsNothing);
      expect(field, findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(field, findsNothing);
      await close(t);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets('losing the photo keeps unsent texts and offers them again', (
    t,
  ) async {
    await thread(t);
    await t.enterText(field, 'Reply in progress');
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await t.tapAt(
      t.getTopLeft(find.byKey(const Key('photo-pin-surface'))) +
          const Offset(60, 60),
    );
    await t.pumpAndSettle();
    await t.enterText(field, 'New pin in progress');
    permitted = false;
    await t.pump(const Duration(seconds: 4));
    await ready(t, find.text('This photo is no longer available.'));
    expect(find.text('Check this'), findsNothing);
    expect(find.byKey(const Key('photo-pin-surface')), findsNothing);
    expect(find.text('Reply in progress'), findsOneWidget);
    expect(find.text('New pin in progress'), findsOneWidget);
    await t.binding.handlePopRoute();
    await ready(t, find.text('Discard'));
    await tap(t, find.text('Cancel'));
    await t.pumpAndSettle();

    permitted = true;
    await tap(t, find.text('Reload photo'));
    await ready(t, find.text('Draft: Reply in progress'));
    expect(find.text('New pin in progress'), findsOneWidget);
    await t.tapAt(
      t.getTopLeft(find.byKey(const Key('photo-pin-surface'))) +
          const Offset(60, 60),
    );
    await t.pumpAndSettle();
    expect(typed(t), 'New pin in progress');
    await tap(t, find.byKey(const Key('photo-save-pin')));
    await pumpUntilCondition(t, () => notes.length == 2);
    expect(notes.last['body'], 'New pin in progress');
    await close(t);
  });

  testWidgets('a reply to a pin of the replaced photo can still be copied', (
    t,
  ) async {
    await thread(t);
    await t.enterText(field, 'Reply in progress');
    version = 'revision-b';
    notes.clear();
    await t.pump(const Duration(seconds: 4));
    await ready(t, find.textContaining('The photo changed.'));
    expect(find.text('Reply in progress'), findsOneWidget);
    await tap(t, find.text('Reload photo'));
    await ready(t, find.text('Add pin'));
    expect(find.text('Reply in progress'), findsOneWidget);
    await close(t);
  });

  testWidgets('pins return to the viewer after its photo was unavailable', (
    t,
  ) async {
    permitted = false;
    await t.pumpWidget(app());
    final button = find.byKey(const Key('open-photo-notes'));
    await pumpUntilCondition(t, () => calls.isNotEmpty);
    await ready(t, button);
    await t.pump(const Duration(milliseconds: 50));
    permitted = true;
    notes.add(note('one', 'bob', 'Check this'));
    await tap(t, button);
    await ready(t, find.text('Check this'));
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await pumpUntilCondition(
      t,
      () => find
          .descendant(of: button, matching: find.text('1'))
          .evaluate()
          .isNotEmpty,
    );
    await close(t);
  });

  testWidgets('a reply found after a lost response is not marked unread', (
    t,
  ) async {
    await thread(t);
    await t.enterText(field, 'Mine');
    loseResponse = true;
    await tap(t, send);
    await ready(t, find.textContaining('confirm delivery'));
    loseResponse = false;
    await t.binding.handlePopRoute();
    await t.pump(const Duration(seconds: 4));
    await pumpUntilCondition(
      t,
      () => find.text('fixture-user: Mine').evaluate().isNotEmpty,
    );
    final row = find.widgetWithText(ListTile, 'Check this');
    final badge = t.widget<Badge>(
      find.descendant(of: row, matching: find.byType(Badge)),
    );
    expect(badge.isLabelVisible, isFalse);
    await close(t);
  });

  testWidgets('a long note in large text fits above the keyboard', (t) async {
    window(t, const Size(360, 620));
    await open(t);
    await t.tap(find.byKey(const Key('photo-pin-surface')));
    await t.pumpAndSettle();
    t.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(t.platformDispatcher.clearAllTestValues);
    t.view.viewInsets = const FakeViewPadding(bottom: 280);
    await t.enterText(field, 'word ' * 380);
    await t.pumpAndSettle();
    expect(find.textContaining('/ 2000'), findsOneWidget);
    expect(t.takeException(), isNull);
    await close(t);
  });
}
