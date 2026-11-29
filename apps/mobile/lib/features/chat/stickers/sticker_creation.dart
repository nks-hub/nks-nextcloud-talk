import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../platform/media/image_attachment_picker.dart';
import 'sticker_editor_photo.dart';
import 'sticker_import.dart' show stickerInputByteLimit;

enum StickerInputSource { gallery, camera, file }

typedef StickerInputPicker =
    Future<StickerPhotoSelection?> Function(StickerInputSource);
final stickerInputPickerProvider = Provider<StickerInputPicker>((ref) => _pick);

Future<StickerInputSource?> chooseStickerSource(BuildContext context) {
  final mobile =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  final strings = AppLocalizations.of(context);
  Widget options(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final (source, icon, label) in [
        (
          StickerInputSource.gallery,
          Icons.photo_library_outlined,
          strings.attachFromGallery,
        ),
        if (mobile)
          (
            StickerInputSource.camera,
            Icons.photo_camera_outlined,
            strings.attachFromCamera,
          ),
        (
          StickerInputSource.file,
          Icons.file_open_outlined,
          strings.stickerImportFile,
        ),
      ])
        ListTile(
          key: ValueKey('sticker-source-${source.name}'),
          leading: Icon(icon),
          title: Text(label),
          subtitle: source == StickerInputSource.file
              ? Text(strings.stickerImportHint)
              : null,
          onTap: () => Navigator.of(context).pop(source),
        ),
    ],
  );
  if (mobile) {
    return showModalBottomSheet<StickerInputSource>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(child: options(context)),
      ),
    );
  }
  return showDialog<StickerInputSource>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(strings.stickerAddOwn),
      children: [SizedBox(width: 340, child: options(context))],
    ),
  );
}

Future<StickerPhotoSelection?> _pick(StickerInputSource source) async {
  if (source == StickerInputSource.gallery &&
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.iOS) {
    return pickStickerPhotoOnIos();
  }
  final int length;
  final Stream<List<int>> stream;
  if (source == StickerInputSource.file) {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'PNG, APNG, GIF, WebP',
          extensions: ['png', 'apng', 'gif', 'webp'],
          mimeTypes: ['image/png', 'image/apng', 'image/gif', 'image/webp'],
          uniformTypeIdentifiers: [
            'public.png',
            'com.compuserve.gif',
            'org.webmproject.webp',
          ],
        ),
      ],
    );
    if (file == null) return null;
    length = await file.length();
    stream = file.openRead();
  } else {
    final selection = await const PlatformAttachmentSelectionBackend()
        .selectImage(
          source == StickerInputSource.camera
              ? AttachmentPickerSource.camera
              : AttachmentPickerSource.gallery,
        );
    if (selection == null) return null;
    length = selection.byteLength;
    stream = selection.openRead();
  }
  if (length <= 0 || length > stickerInputByteLimit) {
    throw const FormatException('Invalid image size');
  }
  final data = BytesBuilder(copy: false);
  await for (final chunk in stream) {
    if (data.length + chunk.length > length) {
      throw const FormatException('Image changed while reading');
    }
    data.add(chunk);
  }
  if (data.length != length) throw const FormatException('Incomplete image');
  return (photo: data.takeBytes(), motion: null);
}
