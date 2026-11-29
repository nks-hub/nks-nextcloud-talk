import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talk_protocol/talk_protocol.dart';

import '../../../app_providers.dart';
import '../../../data/app_database.dart';
import '../../../data/chat_media_cache.dart';
import '../../../data/chat_media_repository.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'sticker_image.dart';
import 'sticker_library.dart';

final _stickerName = RegExp(
  r'^owntalk[-_ ]sticker(?:[-_ ].+|\s*\(\d+\))?\.png$',
  caseSensitive: false,
);

bool isStickerFile(String name, String? mime) {
  final type = mime?.split(';').first.trim().toLowerCase();
  return (type == null ||
          type.isEmpty ||
          type == 'image/png' ||
          type == 'image/apng' ||
          type == 'application/octet-stream') &&
      _stickerName.hasMatch(name.trim().split(RegExp(r'[/\\]')).last);
}

String? stickerFileName(ChatRichObjectParameter file) {
  if (file.type != 'file') return null;
  final rawMime = file.wire['mimetype'] ?? file.wire['mimeType'];
  final mime = rawMime is String ? rawMime : null;
  for (final candidate in [file.name, file.wire['path']]) {
    if (candidate is String && isStickerFile(candidate, mime)) {
      return candidate.trim().split(RegExp(r'[/\\]')).last;
    }
  }
  return null;
}

class StickerConversationActions extends InheritedWidget {
  const StickerConversationActions({
    super.key,
    required super.child,
    this.onUse,
  });
  final ValueChanged<Uint8List>? onUse;

  static StickerConversationActions? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StickerConversationActions>();

  @override
  bool updateShouldNotify(StickerConversationActions oldWidget) =>
      onUse != oldWidget.onUse;
}

typedef StickerFile = ({StoredAccount account, Uri uri});

final stickerFileProvider = FutureProvider.autoDispose
    .family<Uint8List, StickerFile>((ref, key) async {
      final repository = ref.watch(chatMediaRepositoryProvider);
      final cache = ref.watch(chatMediaCacheProvider);
      final account = key.account;
      final cacheKey = ChatMediaCache.keyOf(
        accountId: account.id,
        uri: key.uri.replace(fragment: 'owntalk-sticker-original'),
      );
      return cache.withEntry(cacheKey, () async {
        if (!repository.isAccountActive(account.id)) {
          throw const ChatMediaRepositoryException(
            ChatMediaRepositoryError.unavailable,
          );
        }
        final cached = cache.read(cacheKey);
        if (cached != null) {
          try {
            StickerLibrary.checkPngHeader(cached.body);
            return cached.body;
          } on FormatException {
            cache.evict(cacheKey);
          }
        }
        final file = await repository.loadOriginalFile(
          account: account,
          uri: key.uri,
          expectedContentType: 'image/png',
          maximumBytes: StickerLibrary.maxItemBytes,
        );
        StickerLibrary.checkPngHeader(file.body);
        if (repository.isAccountActive(account.id)) {
          cache.write(
            cacheKey,
            ChatMediaImage.takeOwnership(
              body: file.body,
              contentType: 'image/png',
            ),
          );
        }
        return file.body;
      });
    });

class ChatStickerAttachment extends ConsumerWidget {
  const ChatStickerAttachment({
    super.key,
    required this.account,
    required this.uri,
  });
  final StoredAccount account;
  final Uri uri;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = stickerFileProvider((account: account, uri: uri));
    final image = ref.watch(provider);
    final strings = AppLocalizations.of(context);
    final onUse = StickerConversationActions.maybeOf(context)?.onUse;
    return SizedBox.square(
      dimension: 128,
      child: image.when(
        data: (data) => Semantics(
          label: strings.stickerDetails,
          button: true,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              key: const Key('open-sticker-detail'),
              borderRadius: BorderRadius.circular(16),
              onTap: () => _openStickerDetail(
                context,
                data,
                ref.read(stickerLibraryProvider),
                onUse,
              ),
              child: StickerImage.memory(data, excludeFromSemantics: true),
            ),
          ),
        ),
        loading: () =>
            const Center(child: CircularProgressIndicator.adaptive()),
        error: (_, _) => IconButton(
          tooltip: strings.retry,
          icon: const Icon(Icons.refresh),
          onPressed: () => ref.invalidate(provider),
        ),
      ),
    );
  }

  Future<void> _openStickerDetail(
    BuildContext context,
    Uint8List data,
    StickerLibrary library,
    ValueChanged<Uint8List>? onUse,
  ) async {
    Widget detail(BuildContext sheet) {
      final strings = AppLocalizations.of(sheet);
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 20, end: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.stickerDetails,
                        style: Theme.of(sheet).textTheme.titleMedium,
                      ),
                    ),
                    const CloseButton(),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: StickerImage.memory(
                  data,
                  width: 164,
                  height: 164,
                  excludeFromSemantics: true,
                ),
              ),
              if (onUse != null)
                ListTile(
                  key: const Key('use-sticker-in-message'),
                  leading: const Icon(Icons.add_comment_outlined),
                  title: Text(strings.stickerUseInMessage),
                  onTap: () => Navigator.pop(sheet, _StickerAction.use),
                ),
              ListTile(
                key: const Key('save-sticker-from-detail'),
                leading: const Icon(Icons.bookmark_add_outlined),
                title: Text(strings.stickerSave),
                onTap: () => Navigator.pop(sheet, _StickerAction.save),
              ),
            ],
          ),
        ),
      );
    }

    final wide = MediaQuery.sizeOf(context).width >= 600;
    final action = wide
        ? await showDialog<_StickerAction>(
            context: context,
            builder: (dialog) => Dialog(
              child: SizedBox(
                width: 360,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: detail(dialog),
                ),
              ),
            ),
          )
        : await showModalBottomSheet<_StickerAction>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            showDragHandle: true,
            builder: detail,
          );
    if (action == null || !context.mounted) return;
    if (action == _StickerAction.use) {
      onUse?.call(data);
      return;
    }
    final strings = AppLocalizations.of(context);
    String message;
    try {
      await library.save(AccountId.parse(account.id), data);
      message = strings.stickerSaved;
    } on StickerLibraryFull {
      message = strings.stickerLibraryFull;
    } catch (_) {
      message = strings.stickerLibraryFailed;
    }
    if (context.mounted) {
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

enum _StickerAction { use, save }
