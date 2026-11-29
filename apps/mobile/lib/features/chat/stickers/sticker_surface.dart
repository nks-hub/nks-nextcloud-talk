import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talk_protocol/talk_protocol.dart';

import '../../../app_providers.dart';
import '../../../data/app_database.dart';
import '../../../data/chat_media_repository.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../owntalk_extensions/owntalk_extensions_service.dart';
import '../chat_context_menu.dart';
import 'sticker_attachment.dart';
import 'sticker_image.dart';
import 'sticker_drag.dart';
import 'sticker_library.dart';
import 'sticker_placement.dart';
import 'sticker_placement_delivery.dart';

export 'sticker_attachment.dart' show isStickerFile;
export 'sticker_placement.dart';

part 'sticker_details.dart';
part 'placed_sticker_handle.dart';

typedef StickerRoom = ({String accountId, String roomToken});
typedef PlacedSticker = ({
  int messageId,
  int fileId,
  String filePath,
  int targetId,
  bool canEdit,
  StickerPosition position,
});

final stickerPlacementSupportProvider = FutureProvider.autoDispose
    .family<bool, String>((ref, account) async {
      final delivery = ref.watch(stickerPlacementDeliveryProvider);
      final supported = await ref
          .watch(ownTalkExtensionsServiceProvider)
          .supports(account, stickerPlacementFeature);
      if (supported) unawaited(delivery.resume(account));
      return supported;
    });

final stickerPlacementsProvider = Provider.autoDispose
    .family<RoomStickerPlacements, StickerRoom>((ref, room) {
      final service = ref.watch(ownTalkExtensionsServiceProvider);
      final placements = RoomStickerPlacements(
        (ids) => service.featureRequest(
          accountId: room.accountId,
          feature: stickerPlacementFeature,
          path: ['room', room.roomToken, 'stickers'],
          query: {'targetIds': ids.join(',')},
        ),
      );
      ref.onDispose(placements.dispose);
      return placements;
    });

/// Batches mounted bubbles so a screen of messages uses one bounded request.
class RoomStickerPlacements extends ChangeNotifier {
  RoomStickerPlacements(this.load);
  final Future<Map<String, dynamic>> Function(List<int> ids) load;
  final _targets = <int, int>{};
  final _previews = <int, Set<GlobalKey>>{};
  ({int target, Future<StickerTargetPreview?> preview})? _galleryPreview;

  void _attachPreview(int id, GlobalKey key) {
    (_previews[id] ??= {}).add(key);
    if (_galleryPreview?.target == id) _galleryPreview = null;
  }

  void _detachPreview(int id, GlobalKey key) {
    _previews[id]?.remove(key);
    if (_previews[id]?.isEmpty == true) _previews.remove(id);
  }

  // The menu closes the gallery before its action runs. A photo behind +N
  // has no remaining tile in the timeline to capture at that point.
  void retainGalleryPreview(int target) {
    _galleryPreview = (target: target, preview: _capturePreview(target));
  }

  Future<StickerTargetPreview?> preview(int target) {
    final previous = _galleryPreview;
    _galleryPreview = null;
    if (previous != null && previous.target == target) return previous.preview;
    return _capturePreview(target);
  }

  Size? targetSize(int id) {
    final box = _previews[id]?.lastOrNull?.currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize ? box.size : null;
  }

  Future<StickerTargetPreview?> _capturePreview(int target) async {
    final key = _previews[target]?.lastOrNull;
    final box = key?.currentContext?.findRenderObject();
    if (box is! RenderRepaintBoundary || !box.hasSize || box.size.isEmpty) {
      return null;
    }
    final size = box.size;
    ui.Image? image;
    try {
      image = await box.toImage(
        pixelRatio: math.min(2, 800 / size.longestSide),
      );
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      return data == null
          ? null
          : (
              bytes: data.buffer.asUint8List(
                data.offsetInBytes,
                data.lengthInBytes,
              ),
              size: size,
            );
    } catch (_) {
      // An offscreen message can lose its painted layer while the picker opens.
      return null;
    } finally {
      image?.dispose();
    }
  }

  final _items = <int, List<PlacedSticker>>{};
  Timer? _timer;
  bool _running = false, _disposed = false, _changed = false;

  List<PlacedSticker> forTarget(int id) => _items[id] ?? const [];

  void moved(PlacedSticker item, StickerPosition position) {
    if (_disposed) return;
    final items = _items[item.targetId];
    final index = items?.indexOf(item) ?? -1;
    if (index >= 0) {
      items![index] = (
        messageId: item.messageId,
        fileId: item.fileId,
        filePath: item.filePath,
        targetId: item.targetId,
        canEdit: item.canEdit,
        position: position,
      );
      notifyListeners();
    }
    refresh();
  }

  void add(int id) {
    _targets.update(id, (count) => count + 1, ifAbsent: () => 1);
    if (_targets[id] == 1) refresh();
  }

  void remove(int id, {bool retain = false}) {
    final count = _targets[id] ?? 0;
    if (count > 1) {
      _targets[id] = count - 1;
      return;
    }
    _targets.remove(id);
    if (!retain) _items.remove(id);
    if (_targets.isEmpty) _timer?.cancel();
  }

  void forget(int id) {
    if (!_targets.containsKey(id)) _items.remove(id);
  }

  void refresh() {
    if (_disposed || _targets.isEmpty) return;
    if (_running) {
      _changed = true;
      return;
    }
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 180), _read);
  }

  Future<void> _read() async {
    if (_disposed || _running || _targets.isEmpty) return;
    _running = true;
    final ids = _targets.keys.toList();
    var updated = false;
    try {
      for (var i = 0; i < ids.length && !_disposed; i += 25) {
        final batch = ids.skip(i).take(25).where(_targets.containsKey).toList();
        if (batch.isEmpty) continue;
        final result = await load(batch);
        if (_disposed) return;
        final rows = result['items'];
        if (rows is! List) {
          throw const FormatException('Invalid sticker placements');
        }
        final next = <int, List<PlacedSticker>>{};
        for (final row in rows.whereType<Map<String, dynamic>>()) {
          final target = row['targetId'],
              source = row['messageId'],
              file = row['fileId'];
          final pos = StickerPosition.fromMap(row);
          final path = row['filePath'];
          if (target is! int ||
              !batch.contains(target) ||
              source is! int ||
              source <= 0 ||
              file is! int ||
              file <= 0 ||
              path is! String ||
              path.isEmpty ||
              pos == null) {
            continue;
          }
          (next[target] ??= []).add((
            messageId: source,
            fileId: file,
            filePath: path,
            targetId: target,
            canEdit: row['canEdit'] == true,
            position: pos,
          ));
        }
        for (final id in batch.where(_targets.containsKey)) {
          final old = _items.remove(id);
          final fresh = next[id];
          if (fresh != null) _items[id] = fresh;
          if (!listEquals(old, fresh)) updated = true;
        }
      }
    } catch (_) {
      // Drop stale overlays if the room or its underlying files are no longer accessible.
      updated = updated || _items.isNotEmpty;
      _items.clear();
    } finally {
      _running = false;
      if (!_disposed) {
        if (updated) notifyListeners();
        if (_changed) {
          _changed = false;
          refresh();
        } else if (_targets.isNotEmpty) {
          _timer = Timer(const Duration(seconds: 20), _read);
        }
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}

class StickerBubbleSurface extends ConsumerWidget {
  const StickerBubbleSurface({
    super.key,
    required this.account,
    required this.room,
    required this.target,
    required this.child,
    this.overlayRestoreButton = false,
  });
  final StoredAccount account;
  final String room;
  final int target;
  final Widget child;
  final bool overlayRestoreButton;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(stickerPlacementSupportProvider(account.id)).valueOrNull !=
        true) {
      return child;
    }
    final data = ref.watch(
      stickerPlacementsProvider((accountId: account.id, roomToken: room)),
    );
    return StickerDropTarget(
      target: target,
      child: _TargetView(
        key: ObjectKey(data),
        data: data,
        active:
            TickerMode.valuesOf(context).enabled &&
            ModalRoute.isCurrentOf(context) != false &&
            ref.watch(windowActiveProvider),
        account: account,
        id: target,
        room: room,
        overlayRestoreButton: overlayRestoreButton,
        child: child,
      ),
    );
  }
}

class _TargetView extends StatefulWidget {
  const _TargetView({
    super.key,
    required this.data,
    required this.active,
    required this.account,
    required this.room,
    required this.id,
    required this.overlayRestoreButton,
    required this.child,
  });
  final RoomStickerPlacements data;
  final bool active;
  final StoredAccount account;
  final String room;
  final int id;
  final bool overlayRestoreButton;
  final Widget child;
  @override
  State<_TargetView> createState() => _TargetState();
}

class _TargetState extends State<_TargetView> {
  final _previewKey = GlobalKey();
  bool hidden = false;
  @override
  void initState() {
    super.initState();
    widget.data._attachPreview(widget.id, _previewKey);
    if (widget.active) widget.data.add(widget.id);
  }

  @override
  void didUpdateWidget(_TargetView old) {
    super.didUpdateWidget(old);
    if (old.id != widget.id) {
      old.data._detachPreview(old.id, _previewKey);
      widget.data._attachPreview(widget.id, _previewKey);
    }
    if (old.id != widget.id || old.active != widget.active) {
      if (old.active) old.data.remove(old.id, retain: old.id == widget.id);
      if (!old.active && old.id != widget.id) old.data.forget(old.id);
      if (widget.active) widget.data.add(widget.id);
      if (old.id != widget.id) hidden = false;
    }
  }

  @override
  void dispose() {
    widget.data._detachPreview(widget.id, _previewKey);
    if (widget.active) {
      widget.data.remove(widget.id);
    } else {
      widget.data.forget(widget.id);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.data,
    child: RepaintBoundary(key: _previewKey, child: widget.child),
    builder: (context, child) {
      final items = widget.data.forTarget(widget.id);
      if (items.isEmpty) return child!;
      final room = (accountId: widget.account.id, roomToken: widget.room);
      final placements = widget.data;
      return Consumer(
        builder: (context, ref, _) {
          final muted =
              ref.watch(_hiddenStickerIds(room)).valueOrNull ?? const <int>{};
          final visible = items
              .where((item) => !muted.contains(item.messageId))
              .toList();
          if (visible.isEmpty) return child!;
          if (hidden) {
            if (widget.overlayRestoreButton) {
              return Stack(
                fit: StackFit.passthrough,
                children: [
                  child!,
                  PositionedDirectional(
                    top: 0,
                    end: 0,
                    child: IconButton.filledTonal(
                      tooltip: AppLocalizations.of(context).stickerShowAgain,
                      onPressed: () => setState(() => hidden = false),
                      icon: const Icon(Icons.layers_outlined),
                    ),
                  ),
                ],
              );
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                child!,
                TextButton.icon(
                  onPressed: () => setState(() => hidden = false),
                  icon: const Icon(Icons.layers_outlined, size: 16),
                  label: Text(AppLocalizations.of(context).stickerShowAgain),
                ),
              ],
            );
          }
          return Stack(
            fit: widget.overlayRestoreButton
                ? StackFit.passthrough
                : StackFit.loose,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onDoubleTap: () => setState(() => hidden = true),
                child: child!,
              ),
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, box) => Stack(
                    children: [
                      for (final item in visible)
                        _PlacedStickerHandle(
                          key: ValueKey(
                            'sticker-overlay-${widget.id}-${item.messageId}',
                          ),
                          item: item,
                          size: box.biggest,
                          onReveal: () => setState(() => hidden = true),
                          onDetails: () => _showStickerDetails(
                            context,
                            widget.account,
                            room,
                            widget.id,
                            widget.data,
                            selected: item.messageId,
                          ),
                          onMove: (position) async {
                            await writeStickerPlacement(
                              ref.read(ownTalkExtensionsServiceProvider),
                              room: room,
                              messageId: item.messageId,
                              targetId: item.targetId,
                              position: position,
                            );
                            placements.moved(item, position);
                          },
                          child: _StickerImage(
                            account: widget.account,
                            path: item.filePath,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

class _StickerImage extends ConsumerWidget {
  const _StickerImage({required this.account, required this.path});
  final StoredAccount account;
  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Uri uri;
    try {
      uri = chatDavFileUri(account, DavRelativePath.parse(path));
    } on TalkProtocolException {
      return const SizedBox.shrink();
    }
    final provider = stickerFileProvider((account: account, uri: uri));
    return ref
        .watch(provider)
        .when(
          data: (bytes) => StickerImage.memory(
            bytes,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
          loading: () => const SizedBox.shrink(),
          error: (_, _) => IconButton(
            icon: const Icon(Icons.refresh, size: 16),
            tooltip: AppLocalizations.of(context).retry,
            onPressed: () => ref.invalidate(provider),
          ),
        );
  }
}
