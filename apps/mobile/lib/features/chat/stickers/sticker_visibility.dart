part of 'sticker_library.dart';

/// Device-only preferences live beside the account's stickers so removing
/// the account also removes its hidden placements.
extension StickerVisibility on StickerLibrary {
  Future<File> _hiddenFile(AccountId account, String room) async {
    final folder = await _directory(account);
    final key = sha256.convert(utf8.encode(room));
    return File(p.join(folder.path, 'hidden', '$key.json'));
  }

  Future<Set<Object>> _hiddenIds(File file) async {
    if (!await file.exists()) return {};
    final list = jsonDecode(await file.readAsString()) as List<Object?>;
    // Existing installs store Talk message IDs. New layers have UUIDs.
    return {
      for (final id in list)
        if (id is int || id is String) id!,
    };
  }

  Future<Set<Object>> hiddenPlacements(AccountId account, String room) =>
      _ordered(
        account,
        () async => _hiddenIds(await _hiddenFile(account, room)),
      );

  Future<void> hidePlacement(
    AccountId account,
    String room,
    Object id, {
    required bool hide,
  }) => _ordered(account, () async {
    final file = await _hiddenFile(account, room);
    final ids = await _hiddenIds(file);
    final changed = hide ? ids.add(id) : ids.remove(id);
    if (!changed) return;
    if (ids.isEmpty) {
      await file.delete();
      _visibilityChanged();
      return;
    }
    await file.parent.create(recursive: true);
    final temp = File('${file.path}.tmp');
    try {
      await temp.writeAsString(jsonEncode(ids.toList()), flush: true);
      await temp.rename(file.path);
      _visibilityChanged();
    } finally {
      if (await temp.exists()) await temp.delete();
    }
  });
}
