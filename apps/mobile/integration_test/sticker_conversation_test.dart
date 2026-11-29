import 'dart:io';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/chat_composer_integration_test.dart' as composer;
import '../test/sticker_animation_test.dart' as animation;
import 'gui_test_guard.dart';

// On a device, use --dart-define-from-file with OWNTALK_TEST_CONTRACTS set to
// a JSON string mapping these paths under contracts/ to their JSON contents:
// conversation-list/fixtures/conversations-full.response.json and
// chat-messages/fixtures/send-success.response.json.
void main() {
  if (!Platform.isAndroid && !Platform.isIOS) requireGuiTestHost();
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  composer.main(stickersOnly: true);
  animation.main();
  const movieExport = String.fromEnvironment('OWNTALK_TEST_STICKER_PNG');
  if (movieExport.isNotEmpty) {
    test(
      'the native movie export plays with a transparent background',
      () async {
        final bytes = await File(movieExport).readAsBytes();
        final codec = await ui.instantiateImageCodec(bytes);
        try {
          expect(codec.frameCount, greaterThan(1));
          const expectedFrames = int.fromEnvironment(
            'OWNTALK_TEST_STICKER_FRAMES',
          );
          if (expectedFrames > 0) expect(codec.frameCount, expectedFrames);
          final uniqueFrames = <String>{};
          for (var i = 0; i < codec.frameCount; i++) {
            final frame = await codec.getNextFrame();
            try {
              expect(frame.duration, greaterThan(Duration.zero));
              final data = (await frame.image.toByteData())!;
              final pixels = data.buffer.asUint8List(
                data.offsetInBytes,
                data.lengthInBytes,
              );
              uniqueFrames.add(sha256.convert(pixels).toString());
              var transparent = false, visible = false;
              for (var offset = 3; offset < pixels.length; offset += 4) {
                transparent |= pixels[offset] == 0;
                visible |= pixels[offset] == 255;
                if (transparent && visible) break;
              }
              expect(transparent && visible, isTrue, reason: 'frame $i');
            } finally {
              frame.image.dispose();
            }
          }
          expect(uniqueFrames.length, greaterThan(1));
          if (expectedFrames > 0) expect(uniqueFrames.length, expectedFrames);
        } finally {
          codec.dispose();
        }
      },
    );
  }
}
