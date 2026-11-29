part of 'sticker_library.dart';

/// Device-only preferences live beside the account's stickers so removing
/// the account also removes its hidden placements.
extension StickerVisibility on StickerLibrary {
  Future<File> _hiddenFile(AccountId account, String room) async {
    final folder = await _directory(account);
    final key = sha256.convert(utf8.encode(room));
    return File(p.join(folder.path, 'hidden', '$key.json'));
  }

  Future<Set<int>> _hiddenIds(File file) async {
    if (!await file.exists()) return {};
    final list = jsonDecode(await file.readAsString()) as List<Object?>;
    return list.whereType<int>().toSet();
  }

  Future<Set<int>> hiddenPlacements(AccountId account, String room) => _ordered(
    account,
    () async => _hiddenIds(await _hiddenFile(account, room)),
  );

  Future<void> hidePlacement(
    AccountId account,
    String room,
    int id, {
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
