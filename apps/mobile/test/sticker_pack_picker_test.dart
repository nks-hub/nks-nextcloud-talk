import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_library.dart';
import 'package:nextcloudtalk/features/chat/stickers/sticker_pack_picker.dart';
import 'package:nextcloudtalk/l10n/generated/app_localizations.dart';
import 'package:talk_protocol/talk_protocol.dart';

import 'clipboard_image_test_support.dart' show tinyPng;

Future<void> _until(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 120; i++) {
    await tester.pump(const Duration(milliseconds: 12));
    if (done()) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 4)),
    );
  }
  fail('The sticker picker did not finish');
}

void main() {
  final owner = AccountId.parse('picker-owner');
  late Directory directory;
  late StickerLibrary library;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('owntalk-sticker-pack-');
    library = StickerLibrary(directory: directory);
  });

  tearDown(() async {
    library.dispose();
    await directory.delete(recursive: true);
  });

  for (final composer in [true, false]) {
    testWidgets(
      'both packs in a short ${composer ? "composer" : "placement dialog"} return portable PNGs',
      (tester) async {
        final stored = (await tester.runAsync(
          () => library.save(owner, tinyPng),
        ))!;
        Uint8List? selected;
        Widget picker(BuildContext context) => SizedBox(
          width: 286,
          height: 136,
          child: StickerPackPicker(
            account: owner,
            library: library,
            selectionHint: AppLocalizations.of(context).stickerPickerDragHint,
            onCreate: () {},
            onVariant: composer ? (_) {} : null,
            onSelected: (bytes) {
              if (composer) {
                selected = bytes;
              } else {
                Navigator.pop(context, bytes);
              }
            },
          ),
        );
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('cs'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Builder(
                builder: (context) => composer
                    ? picker(context)
                    : TextButton(
                        onPressed: () async {
                          selected = await showDialog<Uint8List>(
                            context: context,
                            builder: (ctx) => AlertDialog(content: picker(ctx)),
                          );
                        },
                        child: const Text('Open'),
                      ),
              ),
            ),
          ),
        );
        Future<void> open() async {
          if (!composer) {
            await tester.tap(find.text('Open'));
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 350));
          }
        }

        await open();
        await tester.tap(find.byKey(const Key('emoji-sticker-pack')));
        await tester.pumpAndSettle();
        final field = find.byKey(const Key('emoji-sticker-search'));
        await tester.enterText(field, 'xxzz');
        await tester.pump();
        expect(find.text('Žádné emoji nenalezeno'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.clear));
        await tester.pump();
        expect(find.text('Žádné emoji nenalezeno'), findsNothing);
        await tester.enterText(field, 'cervene srdce');
        await tester.pump();
        final result = find.byTooltip('Červené srdce');
        expect(result.hitTestable(), findsOneWidget);
        await tester.tap(result);
        await _until(tester, () => selected != null);
        final decoded = (await tester.runAsync(() async {
          final codec = await ui.instantiateImageCodec(selected!);
          try {
            final image = (await codec.getNextFrame()).image;
            try {
              final rgba = (await image.toByteData())!;
              final alpha = [
                for (int i = 3; i < rgba.lengthInBytes; i += 4)
                  rgba.getUint8(i),
              ];
              return (
                image.width,
                image.height,
                alpha.contains(0),
                alpha.any((value) => value > 0),
              );
            } finally {
              image.dispose();
            }
          } finally {
            codec.dispose();
          }
        }))!;
        expect(decoded, (256, 256, true, true));
        selected = null;
        await tester.pump(const Duration(milliseconds: 350));
        await open();
        await tester.tap(find.byKey(const Key('my-sticker-pack')));
        await tester.pump();
        final tile = find.byKey(ValueKey(stored.id));
        await _until(tester, () => tile.evaluate().isNotEmpty);
        await tester.ensureVisible(tile);
        await tester.pumpAndSettle();
        await tester.tap(tile);
        await _until(tester, () => selected != null);
        expect(selected, orderedEquals(tinyPng));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
