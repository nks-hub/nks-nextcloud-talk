import 'dart:async';
import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:nextcloudtalk/data/app_database.dart';
import 'package:nextcloudtalk/data/chat_media_repository.dart';
import 'package:nextcloudtalk/features/chat/media/authenticated_image_viewer.dart';
import 'package:nextcloudtalk/features/chat/media/authenticated_image_gallery.dart';
import 'package:nextcloudtalk/features/chat/media/chat_image_exporter.dart';
import 'package:nextcloudtalk/features/chat/media/chat_image_copy_action.dart';

import 'test_support.dart';

void main({bool galleryOnly = false}) {
  testWidgets('gallery opens selected photo, swipes, zooms and exports it', (
    tester,
  ) async {
    final repository = _repository((request) async {
      if (request.url.path.endsWith('photo-2.png')) {
        return http.StreamedResponse(
          Stream.value(_originalPng),
          200,
          headers: {'content-type': 'image/png'},
        );
      }
      return _imageResponse();
    });
    final exporter = _RecordingExporter();
    await tester.pumpWidget(
      localizedTestApp(
        home: AuthenticatedImageGallery(
          account: _account,
          initialIndex: 1,
          images: List.generate(
            4,
            (index) => ChatGalleryImage(
              previewUri: _previewUri.replace(
                queryParameters: {
                  ..._previewUri.queryParameters,
                  'fileId': '${index + 1}',
                },
              ),
              originalUri: _originalUri.resolve('photo-$index.png'),
              contentType: 'image/png',
              name: 'photo-$index.png',
            ),
          ),
          repository: repository,
          exporter: exporter,
        ),
      ),
    );
    await _pumpRouteAndFuture(tester);
    expect(find.text('2 / 4'), findsOneWidget);
    await swipeGalleryLeft(tester);
    await _pumpRouteAndFuture(tester);
    expect(find.text('3 / 4'), findsOneWidget);
    await _pumpRouteAndFuture(tester);
    await tester.tap(
      find.byKey(const Key('authenticated-image-save')).hitTestable(),
    );
    await _pumpRouteAndFuture(tester);
    expect(exporter.saved.single.fileName, 'photo-2');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('authenticated-image-copy')).hitTestable(),
    );
    await _pumpRouteAndFuture(tester);
    expect(exporter.copied.single, _originalPng);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('authenticated-image-zoom-in')).hitTestable(),
    );
    await tester.pump();
    await swipeGalleryLeft(tester);
    await tester.pumpAndSettle();
    expect(find.text('3 / 4'), findsOneWidget);
    await tester.tap(find.byKey(const Key('chat-gallery-next')));
    await _pumpRouteAndFuture(tester);
    expect(find.text('4 / 4'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await _pumpRouteAndFuture(tester);
    expect(find.text('3 / 4'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('right click in the gallery offers the commands of the shown '
      'picture, also after swiping', (tester) async {
    final repository = _repository((request) async {
      if (request.url.path.endsWith('.png') &&
          request.url.path.contains('photo-')) {
        return http.StreamedResponse(
          Stream.value(_originalPng),
          200,
          headers: {'content-type': 'image/png'},
        );
      }
      return _imageResponse();
    });
    final exporter = _RecordingExporter();
    final openedFiles = <int>[];
    final forwarded = <int>[];
    await tester.pumpWidget(
      localizedTestApp(
        home: AuthenticatedImageGallery(
          account: _account,
          initialIndex: 1,
          images: List.generate(
            4,
            (index) => ChatGalleryImage(
              previewUri: _previewUri.replace(
                queryParameters: {
                  ..._previewUri.queryParameters,
                  'fileId': '${index + 1}',
                },
              ),
              originalUri: _originalUri.resolve('photo-$index.png'),
              contentType: 'image/png',
              name: 'photo-$index.png',
            ),
          ),
          repository: repository,
          exporter: exporter,
          onOpenFile: openedFiles.add,
          onForward: forwarded.add,
        ),
      ),
    );
    await _pumpRouteAndFuture(tester);

    Future<void> rightClick() async {
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const Key('chat-gallery-pages'))),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await gesture.up();
      await tester.pumpAndSettle();
    }

    await rightClick();
    for (final name in ['copy-image', 'save-image', 'open-file', 'forward']) {
      expect(find.byKey(Key('message-action-$name')), findsOneWidget, reason: name);
    }
    await tester.tap(find.byKey(const Key('message-action-open-file')));
    await tester.pumpAndSettle();
    expect(openedFiles, [1]);

    await swipeGalleryLeft(tester);
    await tester.pumpAndSettle();
    await _pumpRouteAndFuture(tester);
    expect(find.text('3 / 4'), findsOneWidget);

    await rightClick();
    await tester.tap(find.byKey(const Key('message-action-forward')));
    await tester.pumpAndSettle();
    expect(forwarded, [2]);

    await rightClick();
    await tester.tap(find.byKey(const Key('message-action-save-image')));
    await _pumpRouteAndFuture(tester);
    expect(exporter.saved.single.fileName, 'photo-2');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await rightClick();
    await tester.tap(find.byKey(const Key('message-action-copy-image')));
    await _pumpRouteAndFuture(tester);
    expect(exporter.copied.single, _originalPng);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Escape after changing photos closes the gallery over a draft', (
    tester,
  ) async {
    final repository = _repository((_) async => _imageResponse());
    addTearDown(repository.close);
    await tester.pumpWidget(
      localizedTestApp(home: const Scaffold(body: TextField())),
    );
    await tester.enterText(find.byType(TextField), 'Unsent draft');
    unawaited(
      showAuthenticatedImageGallery(
        tester.element(find.byType(TextField)),
        account: _account,
        initialIndex: 0,
        repository: repository,
        images: [
          for (final name in ['one.png', 'two.png'])
            ChatGalleryImage(
              previewUri: _previewUri,
              originalUri: _originalUri.resolve(name),
              contentType: 'image/png',
              name: name,
            ),
        ],
      ),
    );
    await _pumpRouteAndFuture(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await _pumpRouteAndFuture(tester);
    expect(find.text('2 / 2'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(AuthenticatedImageGallery), findsNothing);
    expect(find.text('Unsent draft'), findsOneWidget);
  });

  if (galleryOnly) return;

  testWidgets('opens an authorized 2048 preview with accessible zoom controls', (
    tester,
  ) async {
    late http.BaseRequest captured;
    final repository = _repository((request) async {
      captured = request;
      return _imageResponse();
    });

    await tester.pumpWidget(
      _app(repository: repository, textScaler: const TextScaler.linear(2)),
    );
    await tester.tap(find.byKey(const Key('open-synthetic-image')));
    await _pumpRouteAndFuture(tester);

    expect(find.byKey(const Key('authenticated-image-viewer')), findsOneWidget);
    expect(
      find.byKey(const Key('authenticated-image-fullscreen')),
      findsOneWidget,
    );
    expect(captured.url, _previewUri);
    expect(
      captured.headers['Authorization'],
      'Basic ${base64Encode(utf8.encode('fixture-user:fixture-app-password'))}',
    );

    for (final key in <String>[
      'authenticated-image-close',
      'authenticated-image-zoom-out',
      'authenticated-image-reset-zoom',
      'authenticated-image-zoom-in',
    ]) {
      final size = tester.getSize(find.byKey(Key(key)));
      expect(size.width, greaterThanOrEqualTo(48), reason: key);
      expect(size.height, greaterThanOrEqualTo(48), reason: key);
    }

    await tester.tap(find.byKey(const Key('authenticated-image-zoom-in')));
    await tester.pump();
    final zoomOut = tester.widget<IconButton>(
      find.descendant(
        of: find.byKey(const Key('authenticated-image-zoom-out')),
        matching: find.byType(IconButton),
      ),
    );
    expect(zoomOut.onPressed, isNotNull);
    await tester.tap(find.byKey(const Key('authenticated-image-reset-zoom')));
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('authenticated-image-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('authenticated-image-viewer')), findsNothing);
  });

  testWidgets('a size the server refuses falls back to the chat preview', (
    tester,
  ) async {
    final asked = <Uri>[];
    final repository = _repository((request) async {
      asked.add(request.url);
      if (request.url == _previewUri) {
        return http.StreamedResponse(const Stream<List<int>>.empty(), 404);
      }
      return _imageResponse();
    });

    await tester.pumpWidget(_app(repository: repository));
    await tester.tap(find.byKey(const Key('open-synthetic-image')));
    await _pumpRouteAndFuture(tester);

    expect(asked, [_previewUri, _smallerPreviewUri]);
    expect(
      find.byKey(const Key('authenticated-image-fullscreen')),
      findsOneWidget,
    );
    expect(find.text('The image could not be loaded.'), findsNothing);
  });

  testWidgets('a large preview that fails falls back to the chat preview', (
    tester,
  ) async {
    // Measured on 9 October 2026: the 2048 preview of an 11 MB screenshot is
    // generated anew on every request and did not arrive within the timeout,
    // so the viewer said the image could not be loaded although the chat
    // preview of the same picture was already on screen.
    final asked = <Uri>[];
    final repository = _repository((request) async {
      asked.add(request.url);
      if (request.url == _previewUri) {
        return http.StreamedResponse(const Stream<List<int>>.empty(), 503);
      }
      return _imageResponse();
    });

    await tester.pumpWidget(_app(repository: repository));
    await tester.tap(find.byKey(const Key('open-synthetic-image')));
    await _pumpRouteAndFuture(tester);

    expect(asked, [_previewUri, _smallerPreviewUri]);
    expect(
      find.byKey(const Key('authenticated-image-fullscreen')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('authenticated-image-retry')), findsNothing);
  });

  testWidgets('Escape closes the picture and leaves the chat behind', (
    tester,
  ) async {
    final repository = _repository((request) async => _imageResponse());
    await tester.pumpWidget(_app(repository: repository));
    await tester.tap(find.byKey(const Key('open-synthetic-image')));
    await _pumpRouteAndFuture(tester);
    expect(find.byKey(const Key('authenticated-image-viewer')), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('authenticated-image-viewer')), findsNothing);
    expect(find.byKey(const Key('open-synthetic-image')), findsOneWidget);
  });

  testWidgets('button zoom keeps the picture centred in the viewport', (
    tester,
  ) async {
    final repository = _repository((request) async => _imageResponse());
    await tester.pumpWidget(_app(repository: repository));
    await tester.tap(find.byKey(const Key('open-synthetic-image')));
    await _pumpRouteAndFuture(tester);

    final viewer = find.byKey(
      const Key('authenticated-image-interactive-viewer'),
    );
    final centreBefore = tester.getCenter(
      find.byKey(const Key('authenticated-image-fullscreen')),
    );
    final viewportCentre = tester.getCenter(viewer);
    expect(
      (centreBefore - viewportCentre).distance,
      lessThan(1),
      reason: 'the unzoomed picture starts centred',
    );

    await tester.tap(find.byKey(const Key('authenticated-image-zoom-in')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('authenticated-image-zoom-in')));
    await tester.pump();

    final centreAfter = tester.getCenter(
      find.byKey(const Key('authenticated-image-fullscreen')),
    );
    expect(
      (centreAfter - viewportCentre).distance,
      lessThan(1),
      reason: 'zooming around the child origin walks the picture off screen',
    );
  });

  testWidgets('replaces a failed load with the image after retry', (
    tester,
  ) async {
    var failing = true;
    final repository = _repository((_) async {
      if (failing) {
        return http.StreamedResponse(const Stream<List<int>>.empty(), 503);
      }
      return _imageResponse();
    });

    await tester.pumpWidget(_app(repository: repository));
    await tester.tap(find.byKey(const Key('open-synthetic-image')));
    await _pumpRouteAndFuture(tester);

    expect(find.byKey(const Key('authenticated-image-retry')), findsOneWidget);
    failing = false;
    await tester.tap(find.byKey(const Key('authenticated-image-retry')));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.byKey(const Key('authenticated-image-fullscreen')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  for (final offered in [true, false]) {
    testWidgets('copying original reports clipboard success=$offered', (
      tester,
    ) async {
      final exporter = _RecordingExporter(shareOffered: offered);
      await tester.pumpWidget(
        _app(
          repository: _repository(_previewAndOriginalResponse),
          exporter: exporter,
        ),
      );
      await tester.tap(find.byKey(const Key('open-synthetic-image')));
      await _pumpRouteAndFuture(tester);
      await tester.tap(find.byKey(const Key('authenticated-image-copy')));
      await _pumpRouteAndFuture(tester);
      expect(exporter.copied.single, _originalPng);
      expect(
        find.text(
          offered
              ? 'Image copied to clipboard.'
              : 'The image could not be copied to clipboard.',
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets('failed original download does not copy the thumbnail', (
    tester,
  ) async {
    final exporter = _RecordingExporter();
    await tester.pumpWidget(
      _app(
        repository: _repository(
          (request) async => request.url == _originalUri
              ? http.StreamedResponse(const Stream.empty(), 404)
              : _imageResponse(),
        ),
        exporter: exporter,
      ),
    );
    await tester.tap(find.byKey(const Key('open-synthetic-image')));
    await _pumpRouteAndFuture(tester);
    await tester.tap(find.byKey(const Key('authenticated-image-copy')));
    await _pumpRouteAndFuture(tester);
    expect(exporter.copied, isEmpty);
    expect(
      find.text('The image could not be copied to clipboard.'),
      findsOneWidget,
    );
  });

  testWidgets('message copy action closes its menu and copies original bytes', (
    tester,
  ) async {
    final exporter = _RecordingExporter();
    final download = Completer<http.StreamedResponse>();
    final repository = _repository((_) => download.future);
    await tester.pumpWidget(
      localizedTestApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                builder: (_) => ChatImageCopyAction(
                  messageContext: context,
                  account: _account,
                  image: ChatGalleryImage(
                    previewUri: _previewUri,
                    originalUri: _originalUri,
                    contentType: 'image/png',
                    name: 'image.png',
                  ),
                  repository: repository,
                  exporter: exporter,
                ),
              ),
              child: const Text('Actions'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('message-action-copy-image')));
    await _pumpRouteAndFuture(tester);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    download.complete(
      http.StreamedResponse(
        Stream.value(_originalPng),
        200,
        headers: {'content-type': 'image/png'},
      ),
    );
    await _pumpRouteAndFuture(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('message-action-copy-image')), findsNothing);
    expect(exporter.copied.single, _originalPng);
    expect(find.text('Image copied to clipboard.'), findsOneWidget);
  });

  testWidgets('saving downloads and exports the original instead of preview', (
    tester,
  ) async {
    final exporter = _RecordingExporter();
    await tester.pumpWidget(
      _app(
        repository: _repository(_previewAndOriginalResponse),
        exporter: exporter,
        imageName: 'holiday photo (1).JPG',
      ),
    );
    await tester.tap(find.byKey(const Key('open-synthetic-image')));
    await _pumpRouteAndFuture(tester);

    await tester.tap(find.byKey(const Key('authenticated-image-save')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(exporter.saved, hasLength(1));
    expect(exporter.saved.single.contentType, 'image/png');
    expect(exporter.saved.single.bytes, _originalPng.length);
    expect(
      exporter.saved.single.fileName,
      'holiday_photo__1_',
      reason: 'a peer-supplied name is never passed through as a path',
    );
    expect(find.text('Image saved to your gallery.'), findsOneWidget);
  });

  testWidgets('a refused gallery permission is spoken out, not swallowed', (
    tester,
  ) async {
    final exporter = _RecordingExporter(
      saveResult: ChatImageSaveResult.permissionDenied,
    );
    var settingsOpenCalls = 0;
    await tester.pumpWidget(
      _app(
        repository: _repository((_) async => _imageResponse()),
        exporter: exporter,
        openAppSettings: () async {
          settingsOpenCalls++;
          return false;
        },
      ),
    );
    await tester.tap(find.byKey(const Key('open-synthetic-image')));
    await _pumpRouteAndFuture(tester);

    await tester.tap(find.byKey(const Key('authenticated-image-save')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      find.textContaining('Grant it in the system settings'),
      findsOneWidget,
    );
    final settings = find.byType(SnackBarAction);
    expect(settings, findsOneWidget);
    await tester.tap(settings);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(settingsOpenCalls, 1);
    expect(
      find.text('The system settings could not be opened.'),
      findsOneWidget,
    );
  });

  testWidgets('the settings action still works after the viewer is closed', (
    tester,
  ) async {
    var settingsOpenCalls = 0;
    await tester.pumpWidget(
      _app(
        repository: _repository((_) async => _imageResponse()),
        exporter: _RecordingExporter(
          saveResult: ChatImageSaveResult.permissionDenied,
        ),
        openAppSettings: () async {
          settingsOpenCalls++;
          return false;
        },
      ),
    );
    await tester.tap(find.byKey(const Key('open-synthetic-image')));
    await _pumpRouteAndFuture(tester);
    await tester.tap(find.byKey(const Key('authenticated-image-save')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    await tester.tap(find.byType(SnackBarAction));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    expect(settingsOpenCalls, 1);
  });

  testWidgets('sharing downloads and offers the original bytes', (
    tester,
  ) async {
    final exporter = _RecordingExporter();
    await tester.pumpWidget(
      _app(
        repository: _repository(_previewAndOriginalResponse),
        exporter: exporter,
      ),
    );
    await tester.tap(find.byKey(const Key('open-synthetic-image')));
    await _pumpRouteAndFuture(tester);

    await tester.tap(find.byKey(const Key('authenticated-image-share')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(exporter.shared, hasLength(1));
    expect(exporter.shared.single.contentType, 'image/png');
    expect(exporter.shared.single.bytes, _originalPng.length);
    expect(
      find.byType(SnackBar),
      findsNothing,
      reason: 'a dismissed sheet is not an error',
    );
  });

  testWidgets('an unavailable share sheet is reported', (tester) async {
    await tester.pumpWidget(
      _app(
        repository: _repository((_) async => _imageResponse()),
        exporter: _RecordingExporter(shareOffered: false),
      ),
    );
    await tester.tap(find.byKey(const Key('open-synthetic-image')));
    await _pumpRouteAndFuture(tester);

    await tester.tap(find.byKey(const Key('authenticated-image-share')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('The image could not be shared.'), findsOneWidget);
  });

  testWidgets('a failed original download never exports preview bytes', (
    tester,
  ) async {
    final exporter = _RecordingExporter();
    await tester.pumpWidget(
      _app(
        repository: _repository((request) async {
          if (request.url == _originalUri) {
            return http.StreamedResponse(
              Stream<List<int>>.value(const <int>[1, 2, 3]),
              503,
            );
          }
          return _imageResponse();
        }),
        exporter: exporter,
      ),
    );
    await tester.tap(find.byKey(const Key('open-synthetic-image')));
    await _pumpRouteAndFuture(tester);

    await tester.tap(find.byKey(const Key('authenticated-image-save')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(exporter.saved, isEmpty);
    expect(find.text('The image could not be saved.'), findsOneWidget);
  });

  testWidgets('save and share stay disabled while there is nothing to export', (
    tester,
  ) async {
    final exporter = _RecordingExporter();
    await tester.pumpWidget(
      _app(
        repository: _repository(
          (_) async =>
              http.StreamedResponse(const Stream<List<int>>.empty(), 503),
        ),
        exporter: exporter,
      ),
    );
    await tester.tap(find.byKey(const Key('open-synthetic-image')));
    await _pumpRouteAndFuture(tester);

    expect(find.byKey(const Key('authenticated-image-retry')), findsOneWidget);
    for (final key in <String>[
      'authenticated-image-save',
      'authenticated-image-share',
    ]) {
      final button = tester.widget<IconButton>(
        find.descendant(
          of: find.byKey(Key(key)),
          matching: find.byType(IconButton),
        ),
      );
      expect(button.onPressed, isNull, reason: key);
    }
    expect(exporter.saved, isEmpty);
    expect(exporter.shared, isEmpty);
  });

  group('chatImageBaseName', () {
    test('keeps a plain name and drops the extension', () {
      expect(chatImageBaseName('sunset.jpeg'), 'sunset');
    });

    test('never lets a peer name escape into a path', () {
      expect(chatImageBaseName('../../etc/passwd'), 'passwd');
      expect(chatImageBaseName(r'C:\Windows\system.ini'), 'system');
      expect(chatImageBaseName('a/b\\c.png'), 'c');
    });

    test('falls back when nothing usable is left', () {
      expect(chatImageBaseName(''), 'image');
      expect(chatImageBaseName('...'), 'image');
      expect(chatImageBaseName('/'), 'image');
    });

    test('bounds the length', () {
      expect(chatImageBaseName('a' * 200).length, 64);
    });
  });

  test('the share file name carries the extension for the content type', () {
    expect(
      chatImageFileName(fileName: 'sunset', contentType: 'image/jpeg'),
      'sunset.jpg',
    );
    expect(
      chatImageFileName(fileName: 'sunset', contentType: 'image/png'),
      'sunset.png',
    );
    expect(
      chatImageFileName(fileName: 'sunset', contentType: 'application/x-none'),
      'sunset.img',
    );
  });
}

Future<void> _pumpRouteAndFuture(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 20)),
  );
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 50));
}

Widget _app({
  required ChatMediaRepository repository,
  TextScaler textScaler = TextScaler.noScaling,
  ChatImageExporter? exporter,
  Future<bool> Function()? openAppSettings,
  String imageName = 'Synthetic image',
}) {
  return localizedTestApp(
    home: MediaQuery(
      data: MediaQueryData(size: const Size(320, 640), textScaler: textScaler),
      child: _ViewerLauncher(
        repository: repository,
        exporter: exporter ?? _RecordingExporter(),
        imageName: imageName,
        openAppSettings: openAppSettings,
      ),
    ),
  );
}

final class _ViewerLauncher extends StatelessWidget {
  const _ViewerLauncher({
    required this.repository,
    required this.exporter,
    required this.imageName,
    this.openAppSettings,
  });

  final ChatMediaRepository repository;
  final ChatImageExporter exporter;
  final String imageName;
  final Future<bool> Function()? openAppSettings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: InkWell(
          key: const Key('open-synthetic-image'),
          onTap: () => showAuthenticatedImageViewer(
            context,
            account: _account,
            previewUri: _previewUri,
            smallerPreviewUri: _smallerPreviewUri,
            originalUri: _originalUri,
            originalContentType: 'image/png',
            imageName: imageName,
            repository: repository,
            exporter: exporter,
            openAppSettings: openAppSettings,
          ),
          child: const SizedBox.square(
            dimension: 96,
            child: Icon(Icons.image_outlined),
          ),
        ),
      ),
    );
  }
}

final class _RecordingExporter implements ChatImageExporter {
  _RecordingExporter({
    this.saveResult = ChatImageSaveResult.saved,
    this.shareOffered = true,
  });

  final ChatImageSaveResult saveResult;
  final bool shareOffered;
  final List<({String fileName, String contentType, int bytes})> saved = [];
  final List<({String fileName, String contentType, int bytes})> shared = [];
  final List<Uint8List> copied = [];

  @override
  Future<bool> copyToClipboard({required Uint8List bytes}) async {
    copied.add(bytes);
    return shareOffered;
  }

  @override
  Future<ChatImageSaveResult> saveToGallery({
    required Uint8List bytes,
    required String fileName,
    required String contentType,
  }) async {
    saved.add((
      fileName: fileName,
      contentType: contentType,
      bytes: bytes.lengthInBytes,
    ));
    return saveResult;
  }

  @override
  Future<bool> share({
    required Uint8List bytes,
    required String fileName,
    required String contentType,
  }) async {
    shared.add((
      fileName: fileName,
      contentType: contentType,
      bytes: bytes.lengthInBytes,
    ));
    return shareOffered;
  }
}

ChatMediaRepository _repository(
  Future<http.StreamedResponse> Function(http.BaseRequest request) handler,
) {
  final vault = MemoryCredentialVault()
    ..values[_account.id] = 'fixture-app-password';
  // No real waiting between the repository's own retries: these tests are
  // about the viewer, not about how long a server takes to make a preview.
  return ChatMediaRepository(
    vault,
    client: _StreamingClient(handler),
    wait: (_) async {},
  );
}

http.StreamedResponse _imageResponse() => http.StreamedResponse(
  Stream<List<int>>.value(base64Decode(_onePixelPngBase64)),
  200,
  headers: const <String, String>{'content-type': 'image/png'},
);

Future<http.StreamedResponse> _previewAndOriginalResponse(
  http.BaseRequest request,
) async => request.url == _originalUri
    ? http.StreamedResponse(
        Stream<List<int>>.value(_originalPng),
        200,
        headers: const <String, String>{'content-type': 'image/png'},
      )
    : _imageResponse();

const _onePixelPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR4nGP6zwAAAgcB'
    'ApocMXEAAAAASUVORK5CYII=';

final class _StreamingClient extends http.BaseClient {
  _StreamingClient(this._handler);

  final Future<http.StreamedResponse> Function(http.BaseRequest request)
  _handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      _handler(request);
}

const StoredAccount _account = StoredAccount(
  id: 'account-a',
  serverUrl: 'https://cloud.example.invalid',
  loginName: 'fixture-user',
  serverProductName: 'Nextcloud',
  talkFeaturesJson: '[]',
  selected: true,
  createdAtMillis: 1767225600000,
);

final Uri _previewUri = Uri.parse(
  'https://cloud.example.invalid/index.php/core/preview'
  '?fileId=42&x=2048&y=2048&a=0',
);

final Uri _smallerPreviewUri = Uri.parse(
  'https://cloud.example.invalid/index.php/core/preview'
  '?fileId=42&x=1024&y=1024&a=0',
);

final Uri _originalUri = Uri.parse(
  'https://cloud.example.invalid/remote.php/dav/files/'
  'fixture-user/Talk/original.png',
);

final Uint8List _originalPng = Uint8List.fromList(<int>[
  ...base64Decode(_onePixelPngBase64),
  1,
  2,
  3,
  4,
]);
