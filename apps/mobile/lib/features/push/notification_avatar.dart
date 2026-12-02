import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:path_provider/path_provider.dart';
import 'package:talk_protocol/talk_protocol.dart';

import '../../data/account_repository.dart';
import '../../data/app_database.dart';
import '../../data/conversation_avatar_repository.dart';
import '../conversations/conversation_avatar.dart';
import '../conversations/conversation_avatar_widget.dart';

/// The native notification APIs and launcher shortcuts accept raster images.
Future<Uint8List?> notificationAvatarPng(ConversationAvatarImage image) async {
  const size = 96;
  if (image.body.isEmpty || image.body.length > 2 * 1024 * 1024) return null;
  try {
    final ui.Image thumbnail;
    if (image.contentType == 'image/svg+xml') {
      final source = await vg.loadPicture(SvgBytesLoader(image.body), null);
      try {
        if (source.size.isEmpty || !source.size.isFinite) return null;
        final scale = size / math.max(source.size.width, source.size.height);
        final recorder = ui.PictureRecorder();
        final canvas = ui.Canvas(recorder)
          ..translate(
            (size - source.size.width * scale) / 2,
            (size - source.size.height * scale) / 2,
          )
          ..scale(scale);
        canvas.drawPicture(source.picture);
        final picture = recorder.endRecording();
        try {
          thumbnail = await picture.toImage(size, size);
        } finally {
          picture.dispose();
        }
      } finally {
        source.picture.dispose();
      }
    } else {
      final buffer = await ui.ImmutableBuffer.fromUint8List(image.body);
      try {
        final descriptor = await ui.ImageDescriptor.encoded(buffer);
        try {
          if (descriptor.width * descriptor.height > 16 * 1024 * 1024) {
            return null;
          }
          final scale = math.min(
            1.0,
            size / math.max(descriptor.width, descriptor.height),
          );
          final codec = await descriptor.instantiateCodec(
            targetWidth: math.max(1, (descriptor.width * scale).round()),
            targetHeight: math.max(1, (descriptor.height * scale).round()),
          );
          try {
            thumbnail = (await codec.getNextFrame()).image;
          } finally {
            codec.dispose();
          }
        } finally {
          descriptor.dispose();
        }
      } finally {
        buffer.dispose();
      }
    }
    try {
      final bytes = await thumbnail.toByteData(format: ui.ImageByteFormat.png);
      return bytes?.buffer.asUint8List(
        bytes.offsetInBytes,
        bytes.lengthInBytes,
      );
    } finally {
      thumbnail.dispose();
    }
  } on Object {
    return null;
  }
}

Future<Uint8List?> loadDesktopNotificationAvatar(
  AccountRepository accounts,
  ConversationAvatarRepository avatars,
  String accountId,
  String roomToken,
  String? senderId,
) async {
  final account = await accounts.getAccount(accountId);
  if (account == null) return null;
  final NetworkConversationAvatar source;
  if (senderId != null) {
    final server = ServerBase.parse(account.serverUrl);
    source = NetworkConversationAvatar(
      uri: server.uri.replace(
        pathSegments: [
          ...server.uri.pathSegments,
          'index.php',
          'avatar',
          senderId,
          '64',
        ],
      ),
      versioned: false,
      fallback: ConversationAvatarIcon.user,
    );
  } else {
    final room = await accounts.getConversation(
      accountId: accountId,
      token: roomToken,
    );
    if (room == null) return null;
    final resolved = conversationAvatarForRoom(account, room, dark: false);
    if (resolved is! NetworkConversationAvatar) return null;
    source = resolved;
  }
  final image = await avatars.load(
    account: account,
    uri: source.uri,
    versioned: source.versioned,
  );
  return image == null ? null : notificationAvatarPng(image);
}

typedef NotificationRoomIdentity = ({
  String name,
  String? avatarKey,
  String? version,
});

NotificationRoomIdentity notificationRoomIdentity(
  StoredAccount account,
  CachedConversation room,
  Map<String, String> versions,
) {
  if (versions.isNotEmpty) {
    for (final dark in [false, true]) {
      final source = conversationAvatarForRoom(account, room, dark: dark);
      if (source is NetworkConversationAvatar) {
        final key = source.uri.toString();
        final version = versions[key];
        if (version != null) {
          return (
            name: room.displayName.trim(),
            avatarKey: key,
            version: version,
          );
        }
      }
    }
  }
  return (name: room.displayName.trim(), avatarKey: null, version: null);
}

String _hash(String value) => sha256.convert(utf8.encode(value)).toString();

Future<Directory> _androidPortraits() async =>
    Directory('${(await getTemporaryDirectory()).path}/notification-portraits');

Future<void> _pendingAndroidWrite = Future.value();

Future<T> _updateAndroidCache<T>(Future<T> Function() update) {
  final next = _pendingAndroidWrite.then((_) => update());
  _pendingAndroidWrite = next.then<void>((_) {}, onError: (Object _) {});
  return next;
}

/// Read by the push receiver even when Flutter is stopped.
Future<int?> writeAndroidNotificationAvatars(
  String accountId,
  Map<String, String> changed,
  Map<String, Uint8List> icons, {
  Iterable<String>? keepRooms,
}) => _updateAndroidCache(() async {
  try {
    final root = await _androidPortraits();
    final account = Directory('${root.path}/${_hash(accountId)}');
    if (keepRooms != null && await account.exists()) {
      final keep = keepRooms.map((token) => '${_hash(token)}.png').toSet();
      await for (final entry in account.list(followLinks: false)) {
        if (entry is File && !keep.contains(entry.uri.pathSegments.last)) {
          await entry.delete();
        }
      }
    }
    for (final token in changed.keys) {
      final file = File('${account.path}/${_hash(token)}.png');
      final png = icons[token];
      if (png == null) {
        if (await file.exists()) await file.delete();
      } else {
        await account.create(recursive: true);
        final temporary = File('${file.path}.tmp');
        await temporary.writeAsBytes(png);
        await temporary.rename(file.path);
      }
    }
    return changed.values.where((name) => name.isNotEmpty).length;
  } on Object {
    return null;
  }
});

Future<void> pruneAndroidNotificationAccounts(Iterable<String> accountIds) =>
    _updateAndroidCache(() async {
      try {
        final keep = accountIds.map(_hash).toSet();
        final root = await _androidPortraits();
        if (!await root.exists()) return;
        await for (final entity in root.list(followLinks: false)) {
          final name = entity.uri.pathSegments.where((p) => p.isNotEmpty).last;
          if (entity is Directory &&
              RegExp(r'^[0-9a-f]{64}$').hasMatch(name) &&
              !keep.contains(name)) {
            await entity.delete(recursive: true);
          }
        }
      } on Object {
        // The operating system may have evicted the private cache already.
      }
    });
