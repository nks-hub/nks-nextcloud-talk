part of 'sticker_library.dart';

typedef StickerMutation = ({String operationId, bool present});

typedef StickerCollectionSnapshot = ({
  Map<String, LibrarySticker> local,
  Set<String> synced,
  Map<String, StickerMutation> changed,
});

class _StickerIndex {
  _StickerIndex(this.synced, this.changed);
  final Set<String> synced;
  final Map<String, StickerMutation> changed;

  static File file(Directory directory) =>
      File(p.join(directory.path, 'collection.json'));

  static Future<_StickerIndex> read(Directory directory) async {
    final source = file(directory);
    if (!await source.exists()) return _StickerIndex({}, {});
    final data = jsonDecode(await source.readAsString());
    Set<String> ids(Object? raw) {
      if (raw is! List ||
          raw.any(
            (id) =>
                id is! String || !StickerLibrary._fileName.hasMatch('$id.png'),
          )) {
        throw const FormatException('Invalid sticker sync index');
      }
      return raw.cast<String>().toSet();
    }

    if (data is! Map<String, dynamic> ||
        data['changed'] is! Map<String, dynamic>) {
      throw const FormatException('Invalid sticker sync index');
    }
    final changes = <String, StickerMutation>{};
    for (final item in (data['changed'] as Map<String, dynamic>).entries) {
      if (!StickerLibrary._fileName.hasMatch('${item.key}.png')) {
        throw const FormatException('Invalid sticker ID');
      }
      final value = item.value;
      // The first index format stored only UUIDs and inferred membership from disk.
      final (String uuid, bool present) = switch (value) {
        String uuid => (
          uuid,
          await File(p.join(directory.path, '${item.key}.png')).exists(),
        ),
        {'id': final String uuid, 'present': final bool desired} => (
          uuid,
          desired,
        ),
        _ => throw const FormatException('Invalid sticker operation'),
      };
      if (!Uuid.isValidUUID(fromString: uuid)) {
        throw const FormatException('Invalid sticker operation');
      }
      changes[item.key] = (operationId: uuid, present: present);
    }
    return _StickerIndex(ids(data['synced']), changes);
  }

  Future<void> write(Directory directory) async {
    await directory.create(recursive: true);
    final dest = file(directory);
    final temp = File('${dest.path}.tmp');
    await temp.writeAsString(
      jsonEncode({
        'synced': synced.toList(),
        'changed': {
          for (final e in changed.entries)
            e.key: {'id': e.value.operationId, 'present': e.value.present},
        },
      }),
      flush: true,
    );
    await temp.rename(dest.path);
  }
}

File _stagingFile(Directory dir, String id) =>
    File(p.join(dir.path, '.$id.pending'));

Future<void> _changeStickerFile(
  Directory directory,
  String id,
  bool present,
  Future<void> Function() apply,
) async {
  if (!await _StickerIndex.file(directory).exists()) {
    await apply();
    return;
  }
  final index = await _StickerIndex.read(directory);
  final previous = index.changed[id];
  index.changed[id] = (operationId: const Uuid().v4(), present: present);
  await index.write(directory);
  try {
    await apply();
  } on FileSystemException {
    if (previous == null) {
      index.changed.remove(id);
    } else {
      index.changed[id] = previous;
    }
    await index.write(directory);
    rethrow;
  }
}

extension StickerSyncStorage on StickerLibrary {
  Future<StickerCollectionSnapshot?> syncSnapshot(
    AccountId account,
    int epoch,
  ) => _ordered(account, () async {
    if (_closed || generation(account) != epoch) return null;
    final directory = await _directory(account);
    final index = await _StickerIndex.read(directory);
    // Finish the file move or deletion if the process stopped after recording an edit.
    bool dirty = false, filesChanged = false;
    for (final entry in index.changed.entries.toList()) {
      final id = entry.key;
      final file = File(p.join(directory.path, '$id.png'));
      if (entry.value.present && !await file.exists()) {
        final stage = _stagingFile(directory, id);
        if (await stage.exists()) {
          await stage.rename(file.path);
          filesChanged = true;
        } else {
          // Missing upload bytes can never authorize a remote deletion.
          index.changed.remove(id);
          dirty = true;
        }
      } else if (!entry.value.present && await file.exists()) {
        await file.delete();
        filesChanged = true;
      }
    }
    if (filesChanged) _visibilityChanged();
    final local = {
      for (final item in await _scan(account, directory)) item.id: item,
    };
    // Adopt stickers saved before this server advertised the feature.
    for (final id in local.keys) {
      if (!index.synced.contains(id) && !index.changed.containsKey(id)) {
        index.changed[id] = (operationId: const Uuid().v4(), present: true);
        dirty = true;
      }
    }
    if (dirty || !await _StickerIndex.file(directory).exists()) {
      await index.write(directory);
    }
    return (local: local, synced: index.synced, changed: index.changed);
  });

  Future<void> acknowledgeSticker(
    AccountId account,
    int epoch,
    String id,
    String operationId,
    bool present,
  ) => _ordered(account, () async {
    if (_closed || generation(account) != epoch) return;
    final directory = await _directory(account);
    final index = await _StickerIndex.read(directory);
    if (index.changed[id]?.operationId != operationId) return;
    final isLocal = await File(p.join(directory.path, '$id.png')).exists();
    if (present || isLocal) {
      index.synced.add(id);
    } else {
      index.synced.remove(id);
    }
    index.changed.remove(id);
    await index.write(directory);
  });

  Future<void> acceptRemoteSticker(
    AccountId account,
    int epoch,
    String id,
    Uint8List? png,
  ) => _ordered(account, () async {
    if (_closed || generation(account) != epoch) return;
    if (!StickerLibrary._fileName.hasMatch('$id.png')) {
      throw const FormatException('Invalid sticker ID');
    }
    final directory = await _directory(account);
    final index = await _StickerIndex.read(directory);
    // A local save or deletion made while the download was in flight wins.
    if (index.changed.containsKey(id)) return;
    if (png == null) {
      if (!index.synced.remove(id)) return;
      final file = File(p.join(directory.path, '$id.png'));
      if (await file.exists()) {
        await file.delete();
        _visibilityChanged();
      }
    } else {
      if (sha256.convert(png).toString() != id) {
        throw const FormatException('Sticker digest mismatch');
      }
      // Record the server origin first. A crash after publishing the PNG must
      // never turn a downloaded file into an unsent local save.
      if (index.synced.add(id)) await index.write(directory);
      await _savePng(account, png, local: false);
      return;
    }
    await index.write(directory);
  });
}
