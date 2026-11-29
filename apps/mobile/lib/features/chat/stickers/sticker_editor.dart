import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'sticker_editor_image.dart';
import 'sticker_editor_mask.dart';

Future<Uint8List?> editSticker(
  BuildContext context,
  Uint8List bytes, {
  bool isSticker = false,
}) {
  return Navigator.of(context).push<Uint8List>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => _StickerEditor(bytes: bytes, isSticker: isSticker),
    ),
  );
}

enum _Tool { select, add, remove }

Uint8List _pickRegion(
  ({StickerMask mask, int x, int y, (int, int)? corner}) request,
) {
  if (request.corner case (final x1, final y1)) {
    request.mask.selectBox(request.x, request.y, x1, y1);
  } else {
    request.mask.selectAt(request.x, request.y);
  }
  return request.mask.coverage;
}

class _StickerEditor extends StatefulWidget {
  const _StickerEditor({required this.bytes, required this.isSticker});
  final Uint8List bytes;
  final bool isSticker;
  @override
  State<_StickerEditor> createState() => _StickerEditorState();
}

class _StickerEditorState extends State<_StickerEditor> {
  StickerSource? _source;
  StickerLayer? _layer;
  final _history = <Uint8List>[];
  final _caption = TextEditingController();
  final _captionFocus = FocusNode();
  _Tool _tool = _Tool.select;
  int? _pointer;
  Offset? _last;
  Offset? _selectionOrigin;
  Rect? _selectionBox;
  bool _outline = false, _busy = false, _rendering = false, _failed = false;
  bool _preview = false;
  int _revision = 0;

  @override
  void initState() {
    super.initState();
    _tool = widget.isSticker ? _Tool.add : _Tool.select;
    _captionFocus.addListener(_showCaptionPreview);
    _open();
  }

  @override
  void dispose() {
    _source?.image.dispose();
    _layer?.image.dispose();
    _caption.dispose();
    _captionFocus.dispose();
    super.dispose();
  }

  void _showCaptionPreview() {
    if (_captionFocus.hasFocus && _layer?.bounds.isEmpty == false) {
      setState(() => _preview = true);
    }
  }

  Future<void> _open() async {
    try {
      final source = await StickerSource.decode(
        widget.bytes,
        isSticker: widget.isSticker,
      );
      if (!mounted) {
        source.image.dispose();
        return;
      }
      setState(() => _source = source);
      await _refresh();
    } on Object {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _refresh() async {
    _revision++;
    if (_rendering) return;
    setState(() => _rendering = true);
    try {
      while (mounted) {
        final revision = _revision;
        final next = await StickerLayer.fromMask(_source!.mask);
        if (!mounted || revision != _revision) {
          next.image.dispose();
          continue;
        }
        final old = _layer;
        setState(() => _layer = next);
        old?.image.dispose();
        break;
      }
    } on Object {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _rendering = false);
    }
  }

  void _remember() {
    if (_history.length == 12) _history.removeAt(0);
    _history.add(Uint8List.fromList(_source!.mask.coverage));
  }

  void _undo() {
    _source!.mask.coverage = _history.removeLast();
    unawaited(_refresh());
  }

  Future<void> _select(Offset point, {Offset? corner}) async {
    final mask = _source!.mask;
    final x = point.dx.floor(), y = point.dy.floor();
    if (corner == null && mask.pixels[(y * mask.width + x) * 4 + 3] == 0) {
      return;
    }
    _remember();
    setState(() => _busy = true);
    try {
      final result = await compute(_pickRegion, (
        mask: mask,
        x: x,
        y: y,
        corner: corner == null ? null : (corner.dx.floor(), corner.dy.floor()),
      ));
      if (!mounted) return;
      mask.coverage = result;
      await _refresh();
    } on Object {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _brush(Offset point) {
    final mask = _source!.mask;
    final from = _last ?? point;
    mask.stroke(
      from.dx,
      from.dy,
      point.dx,
      point.dy,
      mask.brushRadius,
      _tool == _Tool.add,
    );
    _last = point;
    unawaited(_refresh());
  }

  Future<void> _finish() async {
    final layer = _layer;
    if (_busy ||
        _rendering ||
        _pointer != null ||
        layer == null ||
        layer.bounds.isEmpty) {
      return;
    }
    setState(() => _busy = true);
    try {
      final png = await exportSticker(
        layer,
        outline: _outline,
        caption: _caption.text,
        direction: Directionality.of(context),
        preserveCanvas: widget.isSticker && _history.isEmpty,
      );
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context, png);
      }
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).stickerImageError),
          ),
        );
        setState(() => _busy = false);
      }
    }
  }

  Widget _canvas(AppLocalizations strings) {
    final source = _source!;
    final dimensions = Size(
      source.mask.width.toDouble(),
      source.mask.height.toDouble(),
    );
    return Padding(
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final area = Offset.zero & constraints.biggest;
          final inner = area.deflate(6);
          if (inner.isEmpty) return const SizedBox.shrink();
          final frame = Alignment.center.inscribe(
            applyBoxFit(BoxFit.contain, dimensions, inner.size).destination,
            inner,
          );
          Offset map(Offset location) {
            return Offset(
              ((location.dx - frame.left) * dimensions.width / frame.width)
                  .clamp(0.0, dimensions.width - .001),
              ((location.dy - frame.top) * dimensions.height / frame.height)
                  .clamp(0.0, dimensions.height - .001),
            );
          }

          Rect? selectionBox(Offset start, Offset end) {
            final box = Rect.fromPoints(start, end).intersect(frame);
            return box.shortestSide >= 8 ? box : null;
          }

          void end(int pointer) {
            if (_pointer == pointer) {
              setState(() {
                _pointer = null;
                _last = null;
                _selectionOrigin = null;
                _selectionBox = null;
              });
            }
          }

          return Semantics(
            label: strings.stickerSelectObject,
            hint: strings.stickerSelectHint,
            child: Listener(
              key: const Key('sticker-canvas'),
              behavior: HitTestBehavior.opaque,
              onPointerDown: (e) {
                if (_preview ||
                    _busy ||
                    _pointer != null ||
                    !frame.contains(e.localPosition)) {
                  return;
                }
                FocusManager.instance.primaryFocus?.unfocus();
                _pointer = e.pointer;
                if (_tool == _Tool.select) {
                  _selectionOrigin = e.localPosition;
                  return;
                }
                _remember();
                _brush(map(e.localPosition));
              },
              onPointerMove: (e) {
                if (_pointer != e.pointer) return;
                if (_selectionOrigin case final start?) {
                  final box = selectionBox(start, e.localPosition);
                  if (_selectionBox != box) setState(() => _selectionBox = box);
                  return;
                }
                if (!frame.contains(e.localPosition)) {
                  _last = null;
                } else {
                  _brush(map(e.localPosition));
                }
              },
              onPointerUp: (e) {
                if (_pointer != e.pointer) return;
                final start = _selectionOrigin;
                end(e.pointer);
                if (start == null) return;
                final box = selectionBox(start, e.localPosition);
                unawaited(
                  _select(
                    map(start),
                    corner: box == null ? null : map(e.localPosition),
                  ),
                );
              },
              onPointerCancel: (e) => end(e.pointer),
              child: CustomPaint(
                painter: _MaskPainter(
                  source,
                  _layer,
                  frame,
                  _outline,
                  _preview,
                  _caption.text,
                  Directionality.of(context),
                  widget.isSticker && _history.isEmpty,
                  Theme.of(context).colorScheme.surfaceContainer,
                  Theme.of(context).colorScheme.surfaceContainerHighest,
                  _selectionBox,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _tools(AppLocalizations strings) {
    final choices = [
      (_Tool.select, Icons.touch_app_outlined, strings.stickerSelectObject),
      (_Tool.add, Icons.brush_outlined, strings.stickerAddMask),
      (_Tool.remove, Icons.auto_fix_normal, strings.stickerRemoveMask),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!widget.isSticker)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                strings.stickerSelectHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          Wrap(
            spacing: 5,
            runSpacing: 2,
            children: [
              for (final (mode, icon, label) in choices)
                ChoiceChip(
                  label: Text(label),
                  avatar: Icon(icon, size: 17),
                  selected: mode == _tool,
                  showCheckmark: false,
                  onSelected: _busy
                      ? null
                      : (_) {
                          _captionFocus.unfocus();
                          setState(() {
                            _tool = mode;
                            _preview = false;
                          });
                        },
                ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(strings.stickerOutline),
            value: _outline,
            onChanged: _busy ? null : (v) => setState(() => _outline = v),
          ),
          TextField(
            controller: _caption,
            focusNode: _captionFocus,
            maxLength: 64,
            enabled: !_busy,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: strings.stickerCaption,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.stickerEditorTitle),
        actions: [
          IconButton(
            tooltip: strings.stickerEditorPreview,
            isSelected: _preview,
            icon: const Icon(Icons.visibility_outlined),
            selectedIcon: const Icon(Icons.visibility),
            onPressed: _busy || _layer?.bounds.isEmpty != false
                ? null
                : () {
                    _captionFocus.unfocus();
                    setState(() => _preview = !_preview);
                  },
          ),
          IconButton(
            tooltip: strings.stickerUndo,
            icon: const Icon(Icons.undo),
            onPressed: !_busy && _pointer == null && _history.isNotEmpty
                ? _undo
                : null,
          ),
        ],
      ),
      body: SafeArea(
        child: _failed
            ? Center(child: Text(strings.stickerImageError))
            : _source == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Expanded(
                    child: LayoutBuilder(
                      builder: (_, size) {
                        if (size.maxWidth >= 620 &&
                            size.maxWidth > size.maxHeight * 1.3) {
                          return Row(
                            children: [
                              Expanded(child: _canvas(strings)),
                              SizedBox(
                                width: math.min(300.0, size.maxWidth * .42),
                                child: SingleChildScrollView(
                                  child: _tools(strings),
                                ),
                              ),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            Expanded(child: _canvas(strings)),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: size.maxHeight * .57,
                              ),
                              child: SingleChildScrollView(
                                child: _tools(strings),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed:
                            !_busy &&
                                !_rendering &&
                                _pointer == null &&
                                _layer?.bounds.isEmpty == false
                            ? _finish
                            : null,
                        child: Text(strings.stickerUseSelection),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _MaskPainter extends CustomPainter {
  const _MaskPainter(
    this.source,
    this.layer,
    this.frame,
    this.outline,
    this.preview,
    this.caption,
    this.direction,
    this.preserveCanvas,
    this.background,
    this.check,
    this.selectionBox,
  );
  final StickerSource source;
  final StickerLayer? layer;
  final Rect frame;
  final bool outline;
  final bool preview, preserveCanvas;
  final String caption;
  final TextDirection direction;
  final Color background, check;
  final Rect? selectionBox;
  @override
  void paint(Canvas canvas, Size size) {
    final tile = Paint()..color = check;
    final area = Offset.zero & size;
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(area, const Radius.circular(12)));
    canvas.drawRect(area, Paint()..color = background);
    for (var y = 0; y < size.height; y += 16) {
      for (var x = (y ~/ 16).isEven ? 0 : 16; x < size.width; x += 32) {
        canvas.drawRect(
          Rect.fromLTWH(x.toDouble(), y.toDouble(), 16, 16),
          tile,
        );
      }
    }
    if (preview && layer != null && !layer!.bounds.isEmpty) {
      final square = math.min(size.width, size.height);
      canvas.translate((size.width - square) / 2, (size.height - square) / 2);
      canvas.scale(square / stickerEdge);
      paintStickerComposition(
        canvas,
        layer!,
        outline: outline,
        caption: caption,
        direction: direction,
        preserveCanvas: preserveCanvas,
      );
      canvas.restore();
      return;
    }
    final from = Rect.fromLTWH(
      0,
      0,
      source.image.width.toDouble(),
      source.image.height.toDouble(),
    );
    canvas.drawImageRect(
      source.image,
      from,
      frame,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = layer == null || layer!.bounds.isEmpty
            ? const Color(0xffffffff)
            : const Color(0x60ffffff),
    );
    if (layer case final cutout?) {
      paintStickerLayer(canvas, cutout, from, frame, outline ? 4 : 0);
    }
    if (selectionBox case final box?) {
      final border = Paint()..style = PaintingStyle.stroke;
      canvas.drawRect(
        box,
        border
          ..color = const Color(0x99000000)
          ..strokeWidth = 4,
      );
      canvas.drawRect(
        box,
        border
          ..color = Colors.white
          ..strokeWidth = 2,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MaskPainter old) =>
      source != old.source ||
      layer != old.layer ||
      frame != old.frame ||
      selectionBox != old.selectionBox ||
      outline != old.outline ||
      background != old.background ||
      check != old.check ||
      preview != old.preview ||
      caption != old.caption ||
      direction != old.direction ||
      preserveCanvas != old.preserveCanvas;
}
