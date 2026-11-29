import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app_providers.dart';
import '../../../data/app_database.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'sticker_library.dart';

bool isStickerFile(String name, String? mime) =>
    mime == 'image/png' &&
    name.toLowerCase().startsWith('owntalk-sticker-') &&
    name.toLowerCase().endsWith('.png');

typedef StickerFile = ({StoredAccount account, Uri uri});

final stickerFileProvider = FutureProvider.autoDispose
    .family<Uint8List, StickerFile>((ref, key) async {
      final file = await ref
          .watch(chatMediaRepositoryProvider)
          .loadOriginalFile(
            account: key.account,
            uri: key.uri,
            expectedContentType: 'image/png',
            maximumBytes: StickerLibrary.maxItemBytes,
          );
      StickerLibrary.checkPngHeader(file.body);
      return file.body;
    });

/// Use the original PNG because a server thumbnail may flatten its transparency.
class ChatStickerAttachment extends ConsumerWidget {
  const ChatStickerAttachment({
    super.key,
    required this.account,
    required this.uri,
    this.onOpen,
  });
  final StoredAccount account;
  final Uri uri;
  final VoidCallback? onOpen;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = stickerFileProvider((account: account, uri: uri));
    final image = ref.watch(provider);
    final s = AppLocalizations.of(context);
    return SizedBox(
      width: 128,
      height: 128,
      child: image.when(
        data: (data) => Semantics(
          label: s.stickerTab,
          button: onOpen != null,
          child: GestureDetector(
            onTap: onOpen,
            child: Image.memory(
              data,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.broken_image_outlined),
            ),
          ),
        ),
        loading: () =>
            const Center(child: CircularProgressIndicator.adaptive()),
        error: (_, _) => IconButton(
          tooltip: s.retry,
          icon: const Icon(Icons.refresh),
          onPressed: () => ref.invalidate(provider),
        ),
      ),
    );
  }
}
