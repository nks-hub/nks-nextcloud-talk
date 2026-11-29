part of 'sticker_surface.dart';

const stickerLayerFeature = 'chat.stickerLayers';

typedef PlacedSticker = ({
  int? messageId,
  int? fileId,
  String? filePath,
  String? layerId,
  String? digest,
  String? authorId,
  int? createdAt,
  int targetId,
  bool canEdit,
  StickerPosition position,
});

extension StickerIdentity on PlacedSticker {
  Object get id => layerId ?? messageId!;

  PlacedSticker withPosition(StickerPosition value) => (
    messageId: messageId,
    fileId: fileId,
    filePath: filePath,
    layerId: layerId,
    digest: digest,
    authorId: authorId,
    createdAt: createdAt,
    targetId: targetId,
    canEdit: canEdit,
    position: value,
  );
}

final _uuidLayer = RegExp(
  r'^[a-f0-9]{8}-[a-f0-9]{4}-4[a-f0-9]{3}-[89ab][a-f0-9]{3}-[a-f0-9]{12}$',
);
final _stickerDigest = RegExp(r'^[a-f0-9]{64}$');

PlacedSticker? _readPlacement(Map<String, dynamic> row) {
  final target = row['targetId'];
  final position = StickerPosition.fromMap(row);
  if (target is! int || target <= 0 || position == null) return null;
  final source = row['messageId'];
  final file = row['fileId'];
  final path = row['filePath'];
  final layer = row['id'];
  final digest = row['digest'];
  final author = row['authorId'];
  final time = row['createdAt'];
  if (layer is String || digest != null) {
    if (layer is! String ||
        !_uuidLayer.hasMatch(layer) ||
        digest is! String ||
        !_stickerDigest.hasMatch(digest) ||
        author is! String ||
        author.isEmpty ||
        time is! int ||
        time < 0) {
      return null;
    }
    return (
      messageId: null,
      fileId: null,
      filePath: null,
      layerId: layer,
      digest: digest,
      authorId: author,
      createdAt: time,
      targetId: target,
      canEdit: row['canEdit'] == true,
      position: position,
    );
  }
  if (source is! int ||
      source <= 0 ||
      file is! int ||
      file <= 0 ||
      path is! String ||
      path.isEmpty) {
    return null;
  }
  return (
    messageId: source,
    fileId: file,
    filePath: path,
    layerId: null,
    digest: null,
    authorId: null,
    createdAt: null,
    targetId: target,
    canEdit: row['canEdit'] == true,
    position: position,
  );
}

bool canRetryStickerLayer(Object error) =>
    error is OwnTalkExtensionsException &&
    (error.code == OwnTalkExtensionsError.network ||
        error.code == OwnTalkExtensionsError.rateLimited ||
        (error.statusCode ?? 0) >= 500 ||
        (error.code == OwnTalkExtensionsError.invalidResponse &&
            error.statusCode == null));

final stickerLayerSupportProvider = FutureProvider.autoDispose
    .family<bool, String>(
      (ref, account) => ref
          .watch(ownTalkExtensionsServiceProvider)
          .supports(account, stickerLayerFeature),
    );

final _originalLayerBytes = FutureProvider.autoDispose
    .family<
      Uint8List,
      ({StickerRoom room, int target, String id, String digest})
    >((ref, key) async {
      final result = await ref
          .watch(ownTalkExtensionsServiceProvider)
          .featureRequest(
            accountId: key.room.accountId,
            feature: stickerLayerFeature,
            path: [
              'room',
              key.room.roomToken,
              'sticker-layers',
              '${key.target}',
              key.id,
            ],
          );
      final png = result['png'];
      if (result['digest'] != key.digest ||
          png is! String ||
          png.length > ((StickerLibrary.maxItemBytes + 2) ~/ 3) * 4) {
        throw const FormatException('Invalid sticker layer image');
      }
      final bytes = base64Decode(png);
      if (bytes.length > StickerLibrary.maxItemBytes ||
          sha256.convert(bytes).toString() != key.digest) {
        throw const FormatException('Invalid sticker layer digest');
      }
      StickerLibrary.checkPngHeader(bytes);
      return bytes;
    });

AutoDisposeFutureProvider<Uint8List> placedStickerBytesProvider(
  ({StoredAccount account, StickerRoom room, PlacedSticker item}) key,
) {
  final item = key.item;
  if (item.layerId case final id?) {
    return _originalLayerBytes((
      room: key.room,
      target: item.targetId,
      id: id,
      digest: item.digest!,
    ));
  }
  final uri = chatDavFileUri(
    key.account,
    DavRelativePath.parse(item.filePath!),
  );
  return stickerFileProvider((account: key.account, uri: uri));
}

Future<PlacedSticker> createStickerLayer(
  OwnTalkExtensionsService service, {
  required StickerRoom room,
  required String id,
  required int target,
  required Uint8List bytes,
  required StickerPosition position,
}) async {
  if (bytes.length > StickerLibrary.maxItemBytes) {
    throw const FormatException('Sticker too large');
  }
  StickerLibrary.checkPngHeader(bytes);
  final digest = sha256.convert(bytes).toString();
  final result = await service.featureRequest(
    accountId: room.accountId,
    feature: stickerLayerFeature,
    path: ['room', room.roomToken, 'sticker-layers', '$target', id],
    method: 'PUT',
    values: {
      'png': base64Encode(bytes),
      'digest': digest,
      ...position.toJson(),
    },
  );
  final item = _readPlacement(result);
  if (item == null ||
      item.layerId != id ||
      item.targetId != target ||
      item.digest != digest) {
    throw const OwnTalkExtensionsException(
      OwnTalkExtensionsError.invalidResponse,
    );
  }
  return item;
}
