import 'dart:async';
import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nextcloudtalk/data/account_repository.dart';
import 'package:nextcloudtalk/data/app_database.dart';
import 'package:nextcloudtalk/data/chat_media_repository.dart';
import 'package:nextcloudtalk/features/chat/media/text_attachment_viewer.dart';
import 'package:nextcloudtalk/features/chat/chat_message_content.dart';

import 'test_support.dart';

final Uri _uri = Uri.parse(
  'https://cloud.example.invalid/remote.php/dav/files/fixture-user/Talk/notes.md',
);

ChatMediaRepository _repository(
  List<int> body, {
  String type = 'text/markdown',
}) {
  final vault = MemoryCredentialVault()
    ..values['account-a'] = 'fixture-app-password';
  return ChatMediaRepository(
    vault,
    wait: (_) async {},
    client: MockClient(
      (request) async =>
          http.Response.bytes(body, 200, headers: {'content-type': type}),
    ),
  );
}

Future<void> _pump(
  WidgetTester tester,
  StoredAccount account,
  ChatMediaRepository repository, {
  String type = 'text/markdown',
  String? fileName,
  VoidCallback? onOpenExternally,
}) async {
  await tester.pumpWidget(
    localizedTestApp(
      home: TextAttachmentViewer(
        account: account,
        uri: _uri,
        fileName: fileName ?? (type == 'text/plain' ? 'notes.txt' : 'notes.md'),
        contentType: type,
        repository: repository,
        onOpenExternally: onOpenExternally,
      ),
    ),
  );
  await tester.pump();
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase database;
  late StoredAccount account;

  setUp(() async {
    database = openTestDatabase();
    account = await AccountRepository(database).upsertAccount(
      accountId: 'account-a',
      serverUrl: 'https://cloud.example.invalid',
      loginName: 'fixture-user',
      serverProductName: 'Nextcloud',
      createdAt: DateTime.utc(2026, 1, 1),
    );
  });

  tearDown(() => database.close());

  test('only plain text and Markdown are read in the app', () {
    expect(isReadableText('text/plain'), isTrue);
    expect(isReadableText('text/markdown'), isTrue);
    expect(isReadableText('text/markdown; charset=utf-8'), isTrue);
    expect(isReadableText('TEXT/PLAIN'), isTrue);
    // Reading these means interpreting them, which is somebody else's job.
    expect(isReadableText('text/html'), isFalse);
    expect(isReadableText('application/pdf'), isFalse);
    expect(isReadableText('image/png'), isFalse);
  });

  for (final type in ['text/plain', 'text/markdown']) {
    testWidgets('Escape from focused $type returns to the draft', (
      tester,
    ) async {
      final repository = _repository(utf8.encode('Read this line'), type: type);
      addTearDown(repository.close);
      await tester.pumpWidget(localizedTestApp(home: const Scaffold()));
      final navigator = Navigator.of(tester.element(find.byType(Scaffold)));
      unawaited(
        navigator.push<void>(
          MaterialPageRoute<void>(
            builder: (_) => const Scaffold(body: TextField()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Unsent draft');

      unawaited(
        showTextAttachmentViewer(
          tester.element(find.byType(TextField)),
          account: account,
          uri: _uri,
          fileName: type == 'text/plain' ? 'notes.txt' : 'notes.md',
          contentType: type,
          repository: repository,
        ),
      );
      await tester.pumpAndSettle();
      final content = find.byKey(const Key('text-attachment-content'));
      final focus = type == 'text/plain'
          ? tester.widget<EditableText>(find.byType(EditableText)).focusNode
          : Focus.of(tester.element(content));
      focus.requestFocus();
      await tester.pump();
      expect(focus.hasPrimaryFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(TextAttachmentViewer), findsNothing);
      expect(find.text('Unsent draft'), findsOneWidget);
      expect(navigator.canPop(), isTrue);
    });
  }

  for (final type in ['text/plain', 'text/markdown']) {
    testWidgets(
      'Escape in $type closes the text menu first, then the preview',
      (tester) async {
        final repository = _repository(
          utf8.encode('Read this line'),
          type: type,
        );
        addTearDown(repository.close);
        await tester.pumpWidget(localizedTestApp(home: const Scaffold()));
        unawaited(
          showTextAttachmentViewer(
            tester.element(find.byType(Scaffold)),
            account: account,
            uri: _uri,
            fileName: type == 'text/plain' ? 'notes.txt' : 'notes.md',
            contentType: type,
            repository: repository,
          ),
        );
        await tester.pumpAndSettle();
        await tester.tapAt(
          tester.getTopLeft(find.byKey(const Key('text-attachment-content'))) +
              const Offset(20, 8),
          buttons: kSecondaryButton,
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(find.byType(AdaptiveTextSelectionToolbar), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(AdaptiveTextSelectionToolbar), findsNothing);
        expect(find.byType(TextAttachmentViewer), findsOneWidget);

        // Whatever held the focus may lose it, for example to a click aside.
        FocusManager.instance.primaryFocus!.unfocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.byType(TextAttachmentViewer), findsNothing);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );
  }

  testWidgets('a Markdown attachment renders headings and emphasis', (
    tester,
  ) async {
    const source = '# Notes\n\nA line with **stars** and <b>markup</b>.';
    final repository = _repository(utf8.encode(source));
    addTearDown(repository.close);

    await _pump(tester, account, repository);

    expect(find.byKey(const Key('text-attachment-viewer')), findsOneWidget);
    expect(find.byType(RichChatDocumentContent), findsOneWidget);
    final heading = tester.widget<RichText>(
      find.text('Notes', findRichText: true),
    );
    expect(heading.text.style!.fontSize, greaterThan(16));
    expect(find.textContaining('**stars**', findRichText: true), findsNothing);
    expect(find.textContaining('stars', findRichText: true), findsOneWidget);
    expect(find.byKey(const Key('text-attachment-truncated')), findsNothing);
  });

  testWidgets('a Markdown filename is formatted when served as plain text', (
    tester,
  ) async {
    final repository = _repository(utf8.encode('# Title'), type: 'text/plain');
    addTearDown(repository.close);
    await _pump(
      tester,
      account,
      repository,
      type: 'text/plain',
      fileName: 'notes.md',
    );
    expect(find.byType(RichChatDocumentContent), findsOneWidget);
    expect(find.text('Title', findRichText: true), findsOneWidget);
  });

  testWidgets('Markdown does not activate unsafe links or load remote images', (
    tester,
  ) async {
    final repository = _repository(
      utf8.encode(
        '[unsafe](javascript:alert(1))\n\n![remote](https://example.invalid/image.png)',
      ),
    );
    addTearDown(repository.close);
    await _pump(tester, account, repository);
    final content = tester.widget<RichChatDocumentContent>(
      find.byType(RichChatDocumentContent),
    );
    expect(content.document.activeLinks, isEmpty);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('a file too long to show says so and still shows the start', (
    tester,
  ) async {
    final long = utf8.encode('x' * (maximumReadableTextBytes + 500));
    final repository = _repository(long, type: 'text/plain');
    addTearDown(repository.close);

    await _pump(tester, account, repository, type: 'text/plain');

    expect(find.byKey(const Key('text-attachment-truncated')), findsOneWidget);
    expect(
      tester
          .widget<SelectableText>(
            find.byKey(const Key('text-attachment-content')),
          )
          .data!
          .length,
      maximumReadableTextBytes,
    );
  });

  testWidgets('bytes that are not valid UTF-8 still open', (tester) async {
    final repository = _repository(<int>[
      ...utf8.encode('before '),
      0xff,
      0xfe,
      ...utf8.encode(' after'),
    ], type: 'text/plain');
    addTearDown(repository.close);

    await _pump(tester, account, repository, type: 'text/plain');

    final shown = tester
        .widget<SelectableText>(
          find.byKey(const Key('text-attachment-content')),
        )
        .data!;
    expect(shown, startsWith('before '));
    expect(shown, endsWith(' after'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed download offers a retry, not an empty page', (
    tester,
  ) async {
    var attempts = 0;
    final vault = MemoryCredentialVault()
      ..values['account-a'] = 'fixture-app-password';
    final repository = ChatMediaRepository(
      vault,
      wait: (_) async {},
      client: MockClient((request) async {
        attempts++;
        if (attempts == 1) {
          return http.Response('', 503);
        }
        return http.Response.bytes(
          utf8.encode('recovered'),
          200,
          headers: const {'content-type': 'text/plain'},
        );
      }),
    );
    addTearDown(repository.close);

    await _pump(tester, account, repository, type: 'text/plain');
    expect(find.byKey(const Key('text-attachment-failed')), findsOneWidget);

    await tester.tap(find.byKey(const Key('text-attachment-retry')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<SelectableText>(
            find.byKey(const Key('text-attachment-content')),
          )
          .data,
      'recovered',
    );
  });

  testWidgets('a line can be selected and copied out', (tester) async {
    const source = 'alpha beta gamma';
    final repository = _repository(utf8.encode(source), type: 'text/plain');
    addTearDown(repository.close);
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add(
            (call.arguments as Map<Object?, Object?>)['text'] as String,
          );
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await _pump(tester, account, repository, type: 'text/plain');

    // Reading a log in place is only useful if a line can be taken out of it.
    final finder = find.byKey(const Key('text-attachment-content'));
    // The centre of a wide, one-line block is past the end of the text, where
    // a press selects nothing; the word itself is near the start.
    await tester.longPressAt(tester.getTopLeft(finder) + const Offset(20, 8));
    await tester.pumpAndSettle();
    final state = tester.state<EditableTextState>(
      find.descendant(of: finder, matching: find.byType(EditableText)),
    );
    expect(state.textEditingValue.selection.isCollapsed, isFalse);
    expect(
      state.textEditingValue.selection.textInside(source).trim(),
      isNotEmpty,
    );

    state.copySelection(SelectionChangedCause.toolbar);
    await tester.pump();
    expect(copied, isNotEmpty);
    expect(source, contains(copied.single));
  });

  testWidgets('a credential the server no longer accepts is reported', (
    tester,
  ) async {
    final vault = MemoryCredentialVault()
      ..values['account-a'] = 'fixture-app-password';
    final repository = ChatMediaRepository(
      vault,
      wait: (_) async {},
      client: MockClient((request) async => http.Response('', 401)),
    );
    addTearDown(repository.close);

    await _pump(tester, account, repository, type: 'text/plain');

    expect(find.byKey(const Key('text-attachment-failed')), findsOneWidget);
    expect(find.byKey(const Key('text-attachment-content')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('handing the file to another app stays available', (
    tester,
  ) async {
    var opened = 0;
    final repository = _repository(utf8.encode('hello'), type: 'text/plain');
    addTearDown(repository.close);

    await _pump(
      tester,
      account,
      repository,
      type: 'text/plain',
      onOpenExternally: () => opened++,
    );

    await tester.tap(find.byKey(const Key('text-attachment-open-externally')));
    await tester.pump();

    expect(opened, 1);
  });
}
