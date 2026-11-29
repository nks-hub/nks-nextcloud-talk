import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:talk_protocol/talk_protocol.dart';
import 'package:uuid/uuid.dart';

import 'sticker_png.dart';

part 'sticker_visibility.dart';
part 'sticker_sync_index.dart';

final stickerLibraryProvider = Provider<StickerLibrary>((ref) {
  final library = StickerLibrary();
  ref.onDispose(library.dispose);
  return library;
});

final class StickerLibraryFull implements Exception {
  const StickerLibraryFull();
}

final class LibrarySticker {
  const LibrarySticker._(
    this._store,
    this._account,
    this.file,
    this.size,
    this.modified,
  );

  final StickerLibrary _store;
  final AccountId _account;

  final File file;
  final int size;
  final DateTime modified;

  String get id => p.basenameWithoutExtension(file.path);
  // Windows does not allow removing a PNG while a thumbnail still reads it.
  Future<Uint8List> readBytes() => _store._ordered(_account, () async {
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
  });
}

final class StickerLibrary extends ChangeNotifier {
  StickerLibrary({Directory? directory}) : _root = directory;

  static const maxItems = 96;
  static const maxItemBytes = 2 * 1024 * 1024;
  static const maxTotalBytes = 32 * 1024 * 1024;
  static const maxDimension = 1024;
  void _visibilityChanged() {
    if (!_closed) notifyListeners();
  }

  final _localChanges = StreamController<AccountId>.broadcast();
  Stream<AccountId> get localChanges => _localChanges.stream;
  final _generations = <AccountId, int>{};
  int generation(AccountId account) => _generations[account] ?? 0;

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
      _ordered(account, () async => _scan(account, await _directory(account)));

  Future<List<LibrarySticker>> _scan(
    AccountId account,
    Directory directory,
  ) async {
    final found = <LibrarySticker>[];
    if (!await directory.exists()) return found;
    await for (final file in directory.list(followLinks: false)) {
      if (file is! File || !_fileName.hasMatch(p.basename(file.path))) continue;
      final stat = await file.stat();
      found.add(
        LibrarySticker._(this, account, file, stat.size, stat.modified),
      );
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
      return _savePng(account, png, local: true);
    });
  }

  Future<LibrarySticker> _savePng(
    AccountId account,
    Uint8List png, {
    required bool local,
  }) async {
    final directory = await _directory(account);
    final id = sha256.convert(png).toString();
    final entries = await _scan(account, directory);
    final existing = entries.where((entry) => entry.id == id).firstOrNull;
    if (existing != null) return existing;
    final used = entries.fold<int>(0, (sum, entry) => sum + entry.size);
    if (entries.length >= maxItems || used + png.length > maxTotalBytes) {
      throw const StickerLibraryFull();
    }
    await _validate(png);
    await directory.create(recursive: true);
    final file = File(p.join(directory.path, '$id.png'));
    final staging = _stagingFile(directory, id);
    try {
      await staging.writeAsBytes(png, flush: true);
      Future<void> publish() async {
        await staging.rename(file.path);
      }

      if (local) {
        await _changeStickerFile(directory, id, true, publish);
      } else {
        await publish();
      }
    } finally {
      if (await staging.exists()) await staging.delete();
    }
    if (!_closed) {
      notifyListeners();
      if (local) _localChanges.add(account);
    }
    return LibrarySticker._(
      this,
      account,
      file,
      png.length,
      await file.lastModified(),
    );
  }

  static void checkPngHeader(Uint8List png) {
    StickerPng.inspect(png);
  }

  static Future<void> _validate(Uint8List png) async {
    final frames = StickerPng.inspect(png).frames;
    ui.Codec? codec;
    try {
      codec = await ui.instantiateImageCodec(png);
      if (codec.frameCount != frames) {
        throw const FormatException('Unsupported sticker animation');
      }
      for (var i = 0; i < frames; i++) {
        (await codec.getNextFrame()).image.dispose();
      }
    } on Exception {
      throw const FormatException('Unreadable sticker image');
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
        if (!await file.exists()) return;
        await _changeStickerFile(directory, id, false, () async {
          await file.delete();
        });
        if (!_closed) {
          notifyListeners();
          _localChanges.add(account);
        }
      });

  Future<void> delete(AccountId account) {
    _generations[account] = generation(account) + 1;
    return _ordered(account, () async {
      final directory = await _directory(account);
      if (await directory.exists()) await directory.delete(recursive: true);
      if (!_closed) notifyListeners();
    });
  }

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
    unawaited(_localChanges.close());
    super.dispose();
  }
}
