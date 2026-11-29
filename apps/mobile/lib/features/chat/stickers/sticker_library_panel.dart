import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:talk_protocol/talk_protocol.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'sticker_drag.dart';
import 'sticker_image.dart';
import 'sticker_library.dart';

export 'sticker_drag.dart'
    show StickerDragBackdrop, StickerDragSource, StickerDropHandler;
export 'sticker_library.dart';

typedef StickerSelection = FutureOr<void> Function(Uint8List bytes);

/// A single tap selects a sticker. Pass editing actions in the composer, or
/// just a selection callback when choosing a sticker for a message.
final class StickerLibraryPanel extends StatefulWidget {
  const StickerLibraryPanel({
    super.key,
    required this.account,
    required this.library,
    required this.onSelected,
    this.selectionHint,
    this.onCreate,
    this.onVariant,
    this.onDrop,
  });

  final AccountId account;
  final StickerLibrary library;
  final StickerSelection? onSelected;
  final String? selectionHint;
  final FutureOr<void> Function()? onCreate;
  final StickerSelection? onVariant;
  final StickerDropHandler? onDrop;

  @override
  State<StickerLibraryPanel> createState() => _StickerLibraryPanelState();
}

final class _StickerLibraryPanelState extends State<StickerLibraryPanel> {
  late Future<List<LibrarySticker>> _entries;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    widget.library.addListener(_refresh);
    _entries = widget.library.list(widget.account);
  }

  @override
  void didUpdateWidget(StickerLibraryPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.library == widget.library &&
        oldWidget.account == widget.account) {
      return;
    }
    oldWidget.library.removeListener(_refresh);
    widget.library.addListener(_refresh);
    _entries = widget.library.list(widget.account);
    _busy = false;
  }

  @override
  void dispose() {
    widget.library.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    final entries = widget.library.list(widget.account);
    setState(() {
      _entries = entries;
    });
  }

  Future<void> _run(FutureOr<void> Function() action) async {
    if (_busy) return;
    final account = widget.account;
    setState(() => _busy = true);
    try {
      await action();
    } catch (error) {
      if (!mounted || account != widget.account) return;
      final strings = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is StickerLibraryFull
                ? strings.stickerLibraryFull
                : strings.stickerLibraryFailed,
          ),
        ),
      );
    } finally {
      if (mounted && account == widget.account) setState(() => _busy = false);
    }
  }

  Future<void> _select(LibrarySticker entry, StickerSelection callback) async {
    final account = widget.account;
    final bytes = await entry.readBytes();
    if (mounted && account == widget.account) await callback(bytes);
  }

  Future<void> _remove(LibrarySticker entry) async {
    final account = widget.account;
    final strings = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.stickerRemoveConfirm),
        content: SizedBox(height: 96, child: _preview(entry)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(strings.remove),
          ),
        ],
      ),
    );
    if (mounted && account == widget.account && confirmed == true) {
      await widget.library.remove(account, entry.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return FutureBuilder<List<LibrarySticker>>(
      key: ValueKey(widget.account),
      future: _entries,
      builder: (context, result) {
        if (result.hasError) {
          return Center(
            child: TextButton.icon(
              icon: const Icon(Icons.refresh),
              label: Text(strings.retry),
              onPressed: _refresh,
            ),
          );
        }
        final entries = result.data;
        if (entries == null) {
          return const Center(child: CircularProgressIndicator.adaptive());
        }
        return CustomScrollView(
          primary: false,
          slivers: [
            if (widget.selectionHint case final hint?)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                  child: Text(
                    hint,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            if (entries.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (widget.onCreate case final create?)
                        FilledButton.tonalIcon(
                          key: const Key('sticker-create'),
                          onPressed: _busy ? null : () => _run(create),
                          icon: const Icon(Icons.add),
                          label: Text(strings.stickerAddOwn),
                        ),
                      Text(
                        strings.stickerLibraryEmpty,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 100,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                  ),
                  itemCount: entries.length + (widget.onCreate == null ? 0 : 1),
                  itemBuilder: (context, index) {
                    final create = widget.onCreate;
                    if (index == 0 && create != null) {
                      return Tooltip(
                        message: strings.stickerAddOwn,
                        child: Material(
                          color: Theme.of(
                            context,
                          ).colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(12),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            key: const Key('sticker-create'),
                            onTap: _busy ? null : () => _run(create),
                            child: Center(
                              child: const Icon(Icons.add_rounded, size: 30),
                            ),
                          ),
                        ),
                      );
                    }
                    final stickerIndex = index - (create == null ? 0 : 1);
                    final entry = entries[stickerIndex];
                    final select = widget.onSelected;
                    final variant = widget.onVariant;
                    return _StickerTile(
                      key: ValueKey(entry.id),
                      entry: entry,
                      label: strings.stickerItemLabel(stickerIndex + 1),
                      onSelect: _busy || select == null
                          ? null
                          : () => _run(() => _select(entry, select)),
                      onDrop: _busy ? null : widget.onDrop,
                      onVariant: _busy || variant == null
                          ? null
                          : () => _run(() => _select(entry, variant)),
                      onRemove: _busy || variant == null
                          ? null
                          : () => _run(() => _remove(entry)),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

Widget _preview(LibrarySticker entry) =>
    _LibraryPreview(key: ValueKey(entry.file.path), entry: entry);

class _LibraryPreview extends StatefulWidget {
  const _LibraryPreview({required super.key, required this.entry});
  final LibrarySticker entry;

  @override
  State<_LibraryPreview> createState() => _LibraryPreviewState();
}

class _LibraryPreviewState extends State<_LibraryPreview> {
  Future<Uint8List>? _bytes;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List>(
      future: _bytes ??= widget.entry.readBytes(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Icon(Icons.broken_image_outlined);
        final bytes = snapshot.data;
        return bytes == null
            ? const SizedBox.shrink()
            : StickerImage.memory(
                bytes,
                excludeFromSemantics: true,
                decodeEdge: 192,
              );
      },
    );
  }
}

final class _StickerTile extends StatelessWidget {
  const _StickerTile({
    super.key,
    required this.entry,
    required this.label,
    required this.onSelect,
    required this.onDrop,
    required this.onVariant,
    required this.onRemove,
  });

  final LibrarySticker entry;
  final String label;
  final VoidCallback? onSelect;
  final StickerDropHandler? onDrop;
  final VoidCallback? onVariant;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: MenuAnchor(
        menuChildren: [
          MenuItemButton(
            leadingIcon: const Icon(Icons.auto_fix_high_outlined),
            onPressed: onVariant,
            child: Text(strings.stickerMakeVariant),
          ),
          MenuItemButton(
            leadingIcon: const Icon(Icons.delete_outline),
            onPressed: onRemove,
            child: Text(strings.remove),
          ),
        ],
        builder: (context, menu, _) {
          final tile = Semantics(
            button: true,
            label: label,
            child: InkWell(
              onTap: onSelect,
              onLongPress: onRemove == null || onDrop != null
                  ? null
                  : menu.open,
              onSecondaryTap: onRemove == null ? null : menu.open,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: _preview(entry),
              ),
            ),
          );
          return Stack(
            fit: StackFit.expand,
            children: [
              if (onDrop case final drop?)
                StickerDragSource(
                  handler: drop,
                  preview: _preview(entry),
                  loadBytes: entry.readBytes,
                  child: tile,
                )
              else
                tile,
              if (onRemove != null)
                PositionedDirectional(
                  top: 0,
                  end: 0,
                  child: IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).moreButtonTooltip,
                    iconSize: 18,
                    style: IconButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      backgroundColor: colors.surfaceContainerHigh.withValues(
                        alpha: .9,
                      ),
                    ),
                    icon: const Icon(Icons.more_horiz),
                    onPressed: menu.open,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
