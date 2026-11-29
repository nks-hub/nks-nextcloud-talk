import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:talk_protocol/talk_protocol.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../platform/emoji_glyph_support.dart';
import '../composer/emoji_picker.dart';
import 'sticker_library_panel.dart';
import 'sticker_library_sync.dart';

/// Both packs select the same portable image, in the composer and on a message.
class StickerPackPicker extends StatefulWidget {
  const StickerPackPicker({
    super.key,
    required this.account,
    required this.library,
    required this.onSelected,
    this.selectionHint,
    this.onCreate,
    this.onVariant,
    this.onDrop,
    this.sync,
  });

  final AccountId account;
  final StickerLibrary library;
  final StickerSelection? onSelected;
  final String? selectionHint;
  final FutureOr<void> Function()? onCreate;
  final StickerSelection? onVariant;
  final StickerDropHandler? onDrop;
  final StickerLibrarySync? sync;

  @override
  State<StickerPackPicker> createState() => _StickerPackPickerState();
}

class _StickerPackPickerState extends State<StickerPackPicker> {
  bool _emoji = false;
  Timer? _poll;
  void _refresh() => unawaited(widget.sync?.refresh(widget.account));
  void _bind() {
    _poll?.cancel();
    if (widget.sync == null) return;
    _refresh();
    _poll = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted &&
          TickerMode.valuesOf(context).enabled &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        _refresh();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _bind();
  }

  @override
  void didUpdateWidget(StickerPackPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.account != widget.account || oldWidget.sync != widget.sync) {
      _bind();
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final hint = widget.selectionHint;
        final compact = box.maxHeight < 180;
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 295),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          children: [
                            for (final pack in [false, true])
                              Flexible(
                                flex: pack ? 2 : 3,
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    end: 4,
                                  ),
                                  child: ChoiceChip(
                                    key: Key(
                                      pack
                                          ? 'emoji-sticker-pack'
                                          : 'my-sticker-pack',
                                    ),
                                    label: Text(
                                      pack
                                          ? strings.emojiPickerTitle
                                          : strings.stickerMyPack,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    showCheckmark: false,
                                    selected: _emoji == pack,
                                    visualDensity: VisualDensity.compact,
                                    onSelected: (_) {
                                      if (_emoji != pack) {
                                        setState(() => _emoji = pack);
                                      }
                                    },
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (compact && hint != null)
                  Tooltip(
                    triggerMode: TooltipTriggerMode.tap,
                    message: hint,
                    child: SizedBox.square(
                      dimension: 40,
                      child: Icon(
                        Icons.info_outline,
                        size: 20,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                if (widget.sync case final sync?)
                  ListenableBuilder(
                    listenable: sync,
                    builder: (context, _) => sync.failed(widget.account)
                        ? IconButton(
                            tooltip:
                                '${strings.stickerSyncFailed} ${strings.retry}',
                            icon: const Icon(Icons.sync_problem_outlined),
                            onPressed: _refresh,
                          )
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
            Expanded(
              child: _emoji
                  ? _EmojiStickerPack(
                      key: ValueKey(widget.account),
                      onSelected: widget.onSelected,
                      onDrop: widget.onDrop,
                      hint: compact ? null : hint,
                    )
                  : StickerLibraryPanel(
                      account: widget.account,
                      library: widget.library,
                      onSelected: widget.onSelected,
                      onDrop: widget.onDrop,
                      onVariant: widget.onVariant,
                      onCreate: widget.onCreate,
                      selectionHint: compact ? null : hint,
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _EmojiStickerPack extends StatefulWidget {
  const _EmojiStickerPack({
    super.key,
    required this.onSelected,
    required this.onDrop,
    this.hint,
  });
  final StickerSelection? onSelected;
  final StickerDropHandler? onDrop;
  final String? hint;

  @override
  State<_EmojiStickerPack> createState() => _EmojiStickerPackState();
}

class _EmojiStickerPackState extends State<_EmojiStickerPack> {
  final _catalog = EmojiCatalog.standard();
  late final _unsupported = EmojiGlyphSupport.system.unsupported(
    _catalog.choices.map((e) => e.glyph).toList(),
  );
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _selecting = false;

  Future<void> _select(String glyph) async {
    final callback = widget.onSelected;
    if (callback == null || _selecting) return;
    _selecting = true;
    try {
      final png = await renderEmojiSticker(glyph);
      if (mounted && widget.onSelected != null) await callback(png);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).stickerImageError),
          ),
        );
      }
    } finally {
      _selecting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context);
    return FutureBuilder<Set<String>>(
      future: _unsupported,
      builder: (context, snapshot) {
        final entries = _catalog
            .search(_search.text)
            .where(
              (e) => EmojiGlyphSupport.isDrawable(
                e.glyph,
                snapshot.data ?? const {},
              ),
            )
            .toList();
        return CustomScrollView(
          key: const Key('emoji-sticker-grid'),
          primary: false,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: TextField(
                  key: const Key('emoji-sticker-search'),
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.search),
                    hintText: strings.emojiSearchHint,
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).clearButtonTooltip,
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(_search.clear),
                          ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
            if (widget.hint case final String hint)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 2),
                  child: Text(
                    hint,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            if (entries.isEmpty)
              SliverToBoxAdapter(
                child: Center(child: Text(strings.emojiNoResults)),
              ),
            SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 56,
                mainAxisExtent: 48,
              ),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                final glyph = Text(
                  entry.glyph,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 29,
                    fontFamilyFallback: _emojiFonts,
                  ),
                );
                final name = entry.nameFor(locale);
                final select = widget.onSelected == null
                    ? null
                    : () => _select(entry.glyph);
                final tile = Semantics(
                  button: true,
                  label: name,
                  enabled: select != null,
                  onTap: select,
                  child: Tooltip(
                    message: name,
                    triggerMode: TooltipTriggerMode.manual,
                    excludeFromSemantics: true,
                    child: InkWell(
                      excludeFromSemantics: true,
                      onTap: select,
                      child: Center(child: ExcludeSemantics(child: glyph)),
                    ),
                  ),
                );
                final drop = select == null ? null : widget.onDrop;
                return drop == null
                    ? tile
                    : StickerDragSource(
                        handler: drop,
                        preview: Center(
                          child: FittedBox(fit: BoxFit.contain, child: glyph),
                        ),
                        loadBytes: () => renderEmojiSticker(entry.glyph),
                        child: tile,
                      );
              },
            ),
          ],
        );
      },
    );
  }
}

const _emojiFonts = ['Apple Color Emoji', 'Segoe UI Emoji', 'Noto Color Emoji'];

Future<Uint8List> renderEmojiSticker(String glyph) async {
  const side = 256;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final text = TextPainter(
    textDirection: TextDirection.ltr,
    text: TextSpan(
      text: glyph,
      style: const TextStyle(
        fontSize: 170,
        color: Colors.black,
        fontFamilyFallback: _emojiFonts,
      ),
    ),
  )..layout();
  final factor = (side - 16) / text.size.longestSide;
  canvas.scale(factor);
  text.paint(
    canvas,
    Offset((side / factor - text.width) / 2, (side / factor - text.height) / 2),
  );
  text.dispose();
  final picture = recorder.endRecording();
  try {
    final image = await picture.toImage(side, side);
    try {
      final result = await image.toByteData(format: ui.ImageByteFormat.png);
      if (result == null) throw const FormatException('Could not render emoji');
      return Uint8List.sublistView(result);
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
  }
}
