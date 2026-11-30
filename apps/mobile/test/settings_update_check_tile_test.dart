import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nextcloudtalk/app_providers.dart';
import 'package:nextcloudtalk/features/settings/update_check_preference.dart';
import 'package:nextcloudtalk/features/settings/update_check_service.dart';
import 'package:nextcloudtalk/features/settings/update_check_tile.dart';
import 'package:nextcloudtalk/features/settings/update_installer_service.dart';

import 'test_support.dart';

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  testWidgets(
    'check now refreshes immediately and is disabled while checking',
    (tester) async {
      var checks = 0;
      final pending = Completer<UpdateCheckResult>();
      await tester.pumpWidget(
        _tile(
          store: _Store(enabled: true),
          answer: () async {
            checks++;
            return checks == 1 ? const UpdateUpToDate() : pending.future;
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(checks, 1);
      final button = find.byKey(const Key('settings-update-check-now'));
      await tester.tap(button);
      await tester.pump();
      expect(checks, 2);
      expect(tester.widget<TextButton>(button).onPressed, isNull);
      pending.complete(const UpdateUpToDate());
      await tester.pumpAndSettle();
      expect(tester.widget<TextButton>(button).onPressed, isNotNull);
    },
  );

  testWidgets('the check is off until it is switched on, and asks nothing', (
    tester,
  ) async {
    final store = _Store();
    var checks = 0;
    await tester.pumpWidget(
      _tile(
        store: store,
        answer: () async {
          checks++;
          return const UpdateUpToDate();
        },
      ),
    );
    await tester.pump();

    expect(tester.widget<SwitchListTile>(_switch).value, isFalse);
    expect(find.byKey(const Key('settings-update-check-result')), findsNothing);
    expect(checks, 0);

    await tester.tap(_switch);
    await tester.pump();
    await tester.pump();

    expect(store.writes, <bool>[true]);
    expect(checks, 1);
    expect(
      find.byKey(const Key('settings-update-check-result')),
      findsOneWidget,
    );
  });

  testWidgets('a stored yes asks on its own and reports the newest build', (
    tester,
  ) async {
    await tester.pumpWidget(
      _tile(
        store: _Store(enabled: true),
        answer: () async => UpdateAvailable(
          buildNumber: 63,
          name: 'Build 63',
          releaseUri: Uri.parse(
            'https://github.com/nks-hub/nks-nextcloud-talk/releases/latest',
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Build 63 is out: Build 63'), findsOneWidget);
    expect(find.byKey(const Key('settings-update-check-open')), findsOneWidget);
  });

  testWidgets('the button opens the release page and never installs it', (
    tester,
  ) async {
    final opened = <Uri>[];
    await tester.pumpWidget(
      _tile(
        store: _Store(enabled: true),
        answer: () async => UpdateAvailable(
          buildNumber: 63,
          name: 'Build 63',
          releaseUri: Uri.parse(
            'https://github.com/nks-hub/nks-nextcloud-talk/releases/latest',
          ),
        ),
        launcher: (uri) async {
          opened.add(uri);
          return true;
        },
      ),
    );
    await tester.pump();
    await tester.pump();

    await tester.tap(find.byKey(const Key('settings-update-check-open')));
    await tester.pump();

    expect(opened, <Uri>[
      Uri.parse(
        'https://github.com/nks-hub/nks-nextcloud-talk/releases/latest',
      ),
    ]);
  });

  testWidgets('a check that could not be made says so, with no button', (
    tester,
  ) async {
    await tester.pumpWidget(
      _tile(
        store: _Store(enabled: true),
        answer: () async => const UpdateCheckUnavailable(),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(
      find.text('GitHub could not be asked. Try again later.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('settings-update-check-open')), findsNothing);
  });

  testWidgets('nothing newer reads as up to date', (tester) async {
    await tester.pumpWidget(
      _tile(
        store: _Store(enabled: true),
        answer: () async => const UpdateUpToDate(),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Nothing newer has been published.'), findsOneWidget);
    expect(find.byKey(const Key('settings-update-check-open')), findsNothing);
  });

  for (final platform in const [
    TargetPlatform.windows,
    TargetPlatform.macOS,
    TargetPlatform.linux,
  ]) {
    testWidgets(
      '$platform offers to download the new build once one is published',
      (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        try {
          await tester.pumpWidget(
            _tile(
              store: _Store(enabled: true),
              answer: () async => _releaseWithInstaller(),
            ),
          );
          await tester.pump();
          await tester.pump();

          await tester.tap(
            find.byKey(const Key('settings-update-check-result')),
          );
          await tester.pumpAndSettle();
          expect(
            find.widgetWithText(FilledButton, 'Install update'),
            findsOneWidget,
          );
          expect(
            find.byKey(const Key('settings-update-check-open')),
            findsOneWidget,
          );
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      },
    );
  }

  for (final platform in const [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets(
      '$platform is never offered a download, whatever the release carries',
      (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        try {
          await tester.pumpWidget(
            _tile(
              store: _Store(enabled: true),
              answer: () async => _releaseWithInstaller(),
            ),
          );
          await tester.pump();
          await tester.pump();

          expect(
            find.byKey(const Key('settings-update-check-download')),
            findsNothing,
          );
          expect(
            find.byKey(const Key('settings-update-check-open')),
            findsOneWidget,
          );
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      },
    );
  }

  testWidgets(
    'manual check opens the offer and release notes can be retried',
    (tester) async {
      var checks = 0;
      final opened = <Uri>[];
      await tester.pumpWidget(
        _tile(
          store: _Store(enabled: true),
          answer: () async =>
              ++checks == 1 ? const UpdateUpToDate() : _releaseWithInstaller(),
          launcher: (uri) async {
            opened.add(uri);
            return opened.length > 1;
          },
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('settings-update-check-now')));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      final notes = find.widgetWithText(TextButton, 'Release notes');
      await tester.tap(notes);
      await tester.pump();
      expect(
        find.text('The release page could not be opened.'),
        findsOneWidget,
      );
      await tester.tap(notes);
      await tester.pump();
      expect(opened, List.filled(2, _releaseWithInstaller().releaseUri));
      expect(find.text('The release page could not be opened.'), findsNothing);
      expect(
        find.widgetWithText(FilledButton, 'Install update'),
        findsOneWidget,
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets(
    'shows download progress, blocks dismissal and allows cancellation',
    (tester) async {
      final stream = StreamController<List<int>>();
      final bytes = [1, 2, 3, 4];
      final client = MockClient.streaming((request, _) async {
        if (request.url.pathSegments.last == 'SHA256SUMS') {
          final sum = utf8.encode(
            '${sha256.convert(bytes)}  $_installerName\n',
          );
          return http.StreamedResponse(Stream.value(sum), 200);
        }
        return http.StreamedResponse(
          stream.stream,
          200,
          contentLength: bytes.length,
        );
      });
      await tester.pumpWidget(
        _tile(
          store: _Store(enabled: true),
          answer: () async => _releaseWithInstaller(),
          installerClient: client,
          startProcess: (_, _) async =>
              fail('Cancelled download launched an installer'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('settings-update-check-result')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Install update'));
      await tester.pump();
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        isNull,
      );
      stream.add(bytes.sublist(0, 2));
      await pumpUntilCondition(
        tester,
        () => find.text('Downloading… 50%').evaluate().isNotEmpty,
      );
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        .5,
      );
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Cancel download'));
      stream.add(bytes.sublist(2));
      unawaited(stream.close());
      await pumpUntilCondition(
        tester,
        () => find.text('Download cancelled.').evaluate().isNotEmpty,
      );
      expect(
        find.widgetWithText(FilledButton, 'Install update'),
        findsOneWidget,
      );
      expect(find.widgetWithText(TextButton, 'Release notes'), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  for (final outcome in ['verified', 'mismatch', 'start-failed']) {
    testWidgets('one-click update handles $outcome', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      var validHash = outcome != 'mismatch';
      final bytes = utf8.encode('installer fixture');
      var launches = 0;
      final opened = <Uri>[];
      final client = MockClient((request) async {
        if (request.url.pathSegments.last == 'SHA256SUMS') {
          final hash = sha256.convert(validHash ? bytes : [0]);
          return http.Response('$hash  $_installerName\n', 200);
        }
        return http.Response.bytes(bytes, 200);
      });
      await tester.pumpWidget(
        _tile(
          store: _Store(enabled: true),
          answer: () async => _releaseWithInstaller(),
          installerClient: client,
          launcher: (uri) async {
            opened.add(uri);
            return true;
          },
          startProcess: (path, arguments) async {
            launches++;
            expect(await File(path).readAsBytes(), bytes);
            expect(arguments, [
              '/VERYSILENT',
              '/SUPPRESSMSGBOXES',
              '/NORESTART',
              '/AUTORESTART=1',
            ]);
            addTearDown(() => File(path).parent.delete(recursive: true));
            if (outcome == 'start-failed') {
              throw ProcessException(path, arguments);
            }
          },
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.tap(find.byKey(const Key('settings-update-check-result')));
      await tester.pumpAndSettle();
      final button = find.byKey(const Key('settings-update-check-download'));
      await tester.tap(button);
      await tester.tap(button);
      final expected = switch (outcome) {
        'verified' => 'Installing. OwnTalk will close and open again.',
        'mismatch' =>
          'The download did not match the checksum GitHub published for it, so it was refused and deleted.',
        _ => 'The new build could not be installed.',
      };
      await pumpUntilCondition(
        tester,
        () => find.text(expected).evaluate().isNotEmpty,
      );
      await pumpUntilCondition(
        tester,
        () => find
            .widgetWithText(TextButton, 'Download manually')
            .evaluate()
            .isNotEmpty,
      );
      expect(launches, validHash ? 1 : 0);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(button, outcome == 'verified' ? findsNothing : findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Download manually'));
      await tester.pump();
      expect(opened, [_releaseWithInstaller().releaseUri]);
      if (outcome == 'mismatch') {
        validHash = true;
        await tester.tap(button);
        await pumpUntilCondition(
          tester,
          () =>
              launches == 1 &&
              find
                  .widgetWithText(TextButton, 'Download manually')
                  .evaluate()
                  .isNotEmpty,
        );
        expect(button, findsNothing);
      }
      await tester.tap(find.widgetWithText(TextButton, 'Close'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('the way into settings is marked while a build is waiting', (
    tester,
  ) async {
    await tester.pumpWidget(
      _tile(
        store: _Store(enabled: true),
        answer: () async => _releaseWithInstaller(),
        child: const SettingsIconWithUpdateMark(),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byKey(const Key('settings-update-mark')), findsOneWidget);
  });

  testWidgets('nothing newer leaves the way into settings unmarked', (
    tester,
  ) async {
    await tester.pumpWidget(
      _tile(
        store: _Store(enabled: true),
        answer: () async => const UpdateUpToDate(),
        child: const SettingsIconWithUpdateMark(),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byKey(const Key('settings-update-mark')), findsNothing);
  });

  testWidgets('a check that is switched off never marks anything', (
    tester,
  ) async {
    await tester.pumpWidget(
      _tile(
        store: _Store(enabled: false),
        answer: () async => _releaseWithInstaller(),
        child: const SettingsIconWithUpdateMark(),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byKey(const Key('settings-update-mark')), findsNothing);
  });
}

final _switch = find.byKey(const Key('settings-update-check'));

const _installerName = 'NKS-Talk-0.1.0-63-windows-x64-setup.exe';

UpdateAvailable _releaseWithInstaller() => UpdateAvailable(
  buildNumber: 63,
  name: 'Build 63',
  releaseUri: Uri.parse(
    'https://github.com/nks-hub/nks-nextcloud-talk/releases/tag/v0.1.0%2B63',
  ),
  installerAssetUri: Uri.parse(
    'https://github.com/nks-hub/nks-nextcloud-talk/releases/download/'
    'v0.1.0%2B63/$_installerName',
  ),
  sha256SumsAssetUri: Uri.parse(
    'https://github.com/nks-hub/nks-nextcloud-talk/releases/download/'
    'v0.1.0%2B63/SHA256SUMS',
  ),
);

Widget _tile({
  required _Store store,
  required Future<UpdateCheckResult> Function() answer,
  ReferenceUriLauncher? launcher,
  http.Client? installerClient,
  Future<void> Function(String, List<String>)? startProcess,
  // The mark on the way into settings reads the same answer as the tile, so
  // it is worth pumping under the same overrides rather than a second set.
  Widget child = const UpdateCheckSettingsTile(),
}) {
  return ProviderScope(
    overrides: [
      updateCheckPreferenceStoreProvider.overrideWithValue(store),
      // The tile only ever reads the answer, so the service itself is
      // replaced rather than its HTTP client — update_check_service_test.dart
      // is where the wire behaviour is pinned down.
      latestBuildProvider.overrideWith((ref) async {
        if (!ref.watch(updateCheckEnabledProvider)) {
          return null;
        }
        return answer();
      }),
      referenceUriLauncherProvider.overrideWithValue(
        launcher ?? (_) async => true,
      ),
      if (installerClient != null)
        updateInstallerServiceProvider.overrideWithValue(
          UpdateInstallerService(
            clientFactory: () => installerClient,
            startProcess: startProcess,
          ),
        ),
    ],
    child: localizedTestApp(home: Scaffold(body: child)),
  );
}

final class _Store implements UpdateCheckPreferenceStore {
  _Store({this.enabled = false});

  final bool enabled;
  final List<bool> writes = [];

  @override
  Future<bool> read() async => enabled;

  @override
  Future<void> write(bool value) async => writes.add(value);
}
