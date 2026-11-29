import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:talk_protocol/talk_protocol.dart';

final stickerLibraryProvider = Provider<StickerLibrary>((ref) {
  final library = StickerLibrary();
  ref.onDispose(library.dispose);
  return library;
});

final class StickerLibraryFull implements Exception {
  const StickerLibraryFull();
}

final class LibrarySticker {
  const LibrarySticker._(this.file, this.size, this.modified);

  final File file;
  final int size;
  final DateTime modified;

  String get id => p.basenameWithoutExtension(file.path);
  Future<Uint8List> readBytes() async {
    final input = await file.open();
    try {
      final length = await input.length();
      if (length <= 0 || length > StickerLibrary.maxItemBytes) {
        throw const FormatException('Invalid sticker size');
      }
      final bytes = await input.read(length);
      if (sha256.convert(bytes).toString() != id) {
        throw const FormatException('Sticker file has changed');
      }
      return bytes;
    } finally {
      await input.close();
    }
  }
}

final class StickerLibrary extends ChangeNotifier {
  StickerLibrary({Directory? directory}) : _root = directory;

  static const maxItems = 96;
  static const maxItemBytes = 2 * 1024 * 1024;
  static const maxTotalBytes = 32 * 1024 * 1024;
  static const maxDimension = 1024;
  final Directory? _root;
  final _pending = <AccountId, Future<void>>{};
  static final _fileName = RegExp(r'^[0-9a-f]{64}\.png$');
  bool _closed = false;

  Future<Directory> _directory(AccountId account) async {
    final root = _root ?? await getApplicationSupportDirectory();
    final digest = sha256.convert(utf8.encode(account.value));
    return Directory(p.join(root.path, 'stickers-v1', '$digest'));
  }

  Future<List<LibrarySticker>> list(AccountId account) =>
      _ordered(account, () async => _scan(await _directory(account)));

  Future<List<LibrarySticker>> _scan(Directory directory) async {
    final found = <LibrarySticker>[];
    if (!await directory.exists()) return found;
    await for (final file in directory.list(followLinks: false)) {
      if (file is! File || !_fileName.hasMatch(p.basename(file.path))) continue;
      final stat = await file.stat();
      found.add(LibrarySticker._(file, stat.size, stat.modified));
    }
    found.sort((a, b) {
      final order = b.modified.compareTo(a.modified);
      return order == 0 ? a.id.compareTo(b.id) : order;
    });
    return found;
  }

  Future<LibrarySticker> save(AccountId account, Uint8List bytes) {
    if (bytes.length > maxItemBytes || bytes.length < 33) {
      return Future.error(const FormatException('Invalid sticker size'));
    }
    // Keep one immutable snapshot from validation through hashing and writing.
    final png = Uint8List.fromList(bytes);
    return _ordered(account, () async {
      final directory = await _directory(account);
      final id = sha256.convert(png).toString();
      final entries = await _scan(directory);
      final existing = entries.where((entry) => entry.id == id).firstOrNull;
      if (existing != null) return existing;
      final used = entries.fold<int>(0, (sum, entry) => sum + entry.size);
      if (entries.length >= maxItems || used + png.length > maxTotalBytes) {
        throw const StickerLibraryFull();
      }
      await _validate(png);
      await directory.create(recursive: true);
      final file = File(p.join(directory.path, '$id.png'));
      final staging = File(p.join(directory.path, '.new'));
      try {
        await staging.writeAsBytes(png, flush: true);
        await staging.rename(file.path);
      } finally {
        if (await staging.exists()) await staging.delete();
      }
      if (!_closed) notifyListeners();
      return LibrarySticker._(file, png.length, await file.lastModified());
    });
  }

  static void checkPngHeader(Uint8List png) {
    if (png.length < 33 || png.length > maxItemBytes) {
      throw const FormatException('Invalid sticker size');
    }
    if (!listEquals(png.sublist(0, 8), [137, 80, 78, 71, 13, 10, 26, 10]) ||
        !listEquals(png.sublist(12, 16), [73, 72, 68, 82])) {
      throw const FormatException('Expected a PNG sticker');
    }
    final header = ByteData.sublistView(png);
    final width = header.getUint32(16);
    final height = header.getUint32(20);
    if (width < 1 ||
        width > maxDimension ||
        height < 1 ||
        height > maxDimension) {
      throw const FormatException('Invalid sticker dimensions');
    }
  }

  static Future<void> _validate(Uint8List png) async {
    checkPngHeader(png);
    ui.Codec? codec;
    try {
      codec = await ui.instantiateImageCodec(png);
      if (codec.frameCount != 1) {
        throw const FormatException('Expected one frame');
      }
      (await codec.getNextFrame()).image.dispose();
    } finally {
      codec?.dispose();
    }
  }

  Future<void> remove(AccountId account, String id) =>
      _ordered(account, () async {
        final name = '$id.png';
        if (!_fileName.hasMatch(name)) {
          throw const FormatException('Invalid sticker ID');
        }
        final directory = await _directory(account);
        final file = File(p.join(directory.path, name));
        if (await file.exists()) await file.delete();
        if (!_closed) notifyListeners();
      });

  Future<void> delete(AccountId account) => _ordered(account, () async {
    final directory = await _directory(account);
    if (await directory.exists()) await directory.delete(recursive: true);
    if (!_closed) notifyListeners();
  });

  Future<T> _ordered<T>(AccountId account, Future<T> Function() action) {
    final previous = _pending[account] ?? Future<void>.value();
    final result = previous.then((_) => action());
    final tail = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    _pending[account] = tail;
    return result.whenComplete(() {
      if (identical(_pending[account], tail)) _pending.remove(account);
    });
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}
