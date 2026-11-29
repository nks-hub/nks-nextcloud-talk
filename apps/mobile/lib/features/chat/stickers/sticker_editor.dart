import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'sticker_editor_effect.dart';
import 'sticker_editor_image.dart';
import 'sticker_editor_mask.dart';
import 'sticker_editor_motion.dart';
import 'sticker_editor_subject.dart';
import 'sticker_image.dart';
import 'sticker_png.dart';

export 'sticker_editor_photo.dart'
    show StickerPhotoSelection, pickStickerPhotoOnIos;

Future<Uint8List?> editSticker(
  BuildContext context,
  Uint8List bytes, {
  bool isSticker = false,
  Future<Uint8List?>? motion,
}) {
  return Navigator.of(context).push<Uint8List>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) =>
          _StickerEditor(bytes: bytes, isSticker: isSticker, motion: motion),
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
  const _StickerEditor({
    required this.bytes,
    required this.isSticker,
    required this.motion,
  });
  final Uint8List bytes;
  final bool isSticker;
  final Future<Uint8List?>? motion;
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
  StickerEffect _effect = StickerEffect.original;
  StickerFinish _sourceFinish = StickerFinish.none;
  StickerFinish get _finishSurface => switch (_effect) {
    StickerEffect.shiny => StickerFinish.shiny,
    StickerEffect.puffy => StickerFinish.puffy,
    StickerEffect.original => _sourceFinish,
    _ => StickerFinish.none,
  };
  bool _busy = false, _rendering = false, _failed = false;
  bool _preview = false;
  int _revision = 0;
  int _interactions = 0;
  Uint8List? _animation, _styledAnimation;
  bool _stylingMotion = false, _styleFailed = false;
  Timer? _styleTimer;
  int _styleGeneration = 0;

  void _updateMotionStyle() {
    _styleTimer?.cancel();
    final generation = ++_styleGeneration;
    final original = _animation;
    if (!_live || original == null) return;
    final label = _caption.text;
    final effect = _effect;
    if (effect == StickerEffect.original && label.trim().isEmpty) {
      setState(() {
        _styledAnimation = original;
        _stylingMotion = _styleFailed = false;
      });
      return;
    }
    setState(() {
      _stylingMotion = true;
      _styleFailed = false;
    });
    final direction = Directionality.of(context);
    bool cancelled() => !mounted || generation != _styleGeneration || !_live;
    _styleTimer = Timer(const Duration(milliseconds: 240), () async {
      try {
        final png = await styleStickerMotion(
          original,
          effect: effect,
          caption: label,
          direction: direction,
          cancelled: cancelled,
          finish: _finishSurface,
        );
        if (!cancelled()) {
          setState(() {
            _styledAnimation = png;
            _stylingMotion = false;
          });
        }
      } on Object {
        if (!cancelled()) {
          setState(() {
            _styleFailed = true;
            _stylingMotion = false;
          });
        }
      }
    });
  }

  bool _live = false, _loadingMotion = false, _motionFailed = false;

  @override
  void initState() {
    super.initState();
    _tool = widget.isSticker ? _Tool.add : _Tool.select;
    _captionFocus.addListener(_showCaptionPreview);
    if (widget.motion case final future?) {
      _live = true;
      _loadingMotion = true;
      unawaited(_loadMotion(future));
    }
    _open();
  }

  Future<void> _loadMotion(Future<Uint8List?> future) async {
    Uint8List? bytes;
    try {
      bytes = await future;
    } on Object {
      bytes = null;
    }
    if (!mounted) return;
    setState(() {
      _loadingMotion = false;
      _animation = _styledAnimation = bytes;
      if (bytes == null) {
        _motionFailed = true;
        _live = false;
      }
    });
    if (bytes != null && _live) _updateMotionStyle();
  }

  @override
  void dispose() {
    _styleTimer?.cancel();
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
      Uint8List photo = widget.bytes;
      if (widget.isSticker) {
        _sourceFinish = StickerPng.finishOf(photo);
        final original = StickerPng.inspect(photo, extractPoster: true);
        if (original.poster case final poster?) {
          _animation = _styledAnimation = photo;
          _live = true;
          photo = poster;
        }
      }
      final source = await StickerSource.decode(
        photo,
        isSticker: widget.isSticker,
      );
      if (!mounted) {
        source.image.dispose();
        return;
      }
      setState(() => _source = source);
      if (widget.isSticker) {
        await _refresh();
      } else {
        final interaction = _interactions;
        final suggested =
            await liftStickerSubject(source.mask) ??
            await compute(simpleStickerSubject, source.mask);
        if (mounted && interaction == _interactions && suggested != null) {
          source.mask.coverage = suggested;
          setState(() => _preview = true);
          await _refresh();
        }
      }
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
        final next = await StickerLayer.fromMask(
          _source!.mask,
          effect: _effect,
        );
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
      final lifted = corner == null
          ? await liftStickerSubject(mask, x: x, y: y)
          : null;
      final Uint8List result =
          lifted ??
          await compute(_pickRegion, (
            mask: mask,
            x: x,
            y: y,
            corner: corner == null
                ? null
                : (corner.dx.floor(), corner.dy.floor()),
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
    if (_live) {
      if (_styledAnimation != null &&
          !_busy &&
          !_stylingMotion &&
          !_styleFailed) {
        Navigator.pop(context, _styledAnimation);
      }
      return;
    }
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
        outline: _effect == StickerEffect.outline,
        caption: _caption.text,
        direction: Directionality.of(context),
        preserveCanvas: widget.isSticker && _history.isEmpty,
      );
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context, StickerPng.withFinish(png, _finishSurface));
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
    if (_live) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Center(
              child: _styledAnimation == null
                  ? const CircularProgressIndicator.adaptive()
                  : StickerImage.memory(
                      _styledAnimation!,
                      semanticLabel: strings.stickerMotionLive,
                    ),
            ),
            if (_stylingMotion)
              const Align(
                alignment: Alignment.bottomCenter,
                child: LinearProgressIndicator(),
              ),
            if (_styleFailed)
              Align(
                alignment: Alignment.bottomCenter,
                child: Text(strings.stickerImageError),
              ),
          ],
        ),
      );
    }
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
                _interactions++;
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
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CustomPaint(
                  painter: _StickerBackgroundPainter(
                    Theme.of(context).colorScheme.surfaceContainer,
                    Theme.of(context).colorScheme.surfaceContainerHighest,
                  ),
                  child: StickerFinishView(
                    finish: _preview ? _finishSurface : StickerFinish.none,
                    child: CustomPaint(
                      painter: _MaskPainter(
                        source,
                        _layer,
                        frame,
                        _effect == StickerEffect.outline,
                        _preview,
                        _caption.text,
                        Directionality.of(context),
                        widget.isSticker && _history.isEmpty,
                        _selectionBox,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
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
          if (_loadingMotion || _animation != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.motion_photos_on_outlined),
                    label: Text(strings.stickerMotionLive),
                  ),
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.photo_outlined),
                    label: Text(strings.stickerMotionStill),
                  ),
                ],
                selected: {_live},
                onSelectionChanged: (values) {
                  _captionFocus.unfocus();
                  setState(() => _live = values.single);
                  _updateMotionStyle();
                  if (!_live && _source != null) unawaited(_refresh());
                },
              ),
            ),
          if (_motionFailed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(strings.stickerMotionUnavailable),
            ),
          if (!_live) ...[
            if (!widget.isSticker && !_preview)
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
                            _interactions++;
                            setState(() {
                              _tool = mode;
                              _preview = false;
                            });
                          },
                  ),
              ],
            ),
          ],
          Semantics(
            label: strings.stickerEffectTitle,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final effect in StickerEffect.values)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 5),
                        child: ChoiceChip(
                          label: Text(switch (effect) {
                            StickerEffect.original =>
                              strings.stickerEffectOriginal,
                            StickerEffect.outline => strings.stickerOutline,
                            StickerEffect.comic => strings.stickerEffectComic,
                            StickerEffect.puffy => strings.stickerEffectPuffy,
                            StickerEffect.shiny => strings.stickerEffectShiny,
                          }),
                          selected: _effect == effect,
                          onSelected:
                              _busy ||
                                  (_live
                                      ? _animation == null
                                      : _layer?.bounds.isEmpty != false)
                              ? null
                              : (_) {
                                  _captionFocus.unfocus();
                                  setState(() {
                                    _effect = effect;
                                    _preview = true;
                                  });
                                  if (_live) {
                                    _updateMotionStyle();
                                  } else {
                                    unawaited(_refresh());
                                  }
                                },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          TextField(
            controller: _caption,
            focusNode: _captionFocus,
            maxLength: 64,
            enabled: !_busy,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (_live) {
                _updateMotionStyle();
              } else {
                setState(() {});
              }
            },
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
            onPressed: _live || _busy || _layer?.bounds.isEmpty != false
                ? null
                : () {
                    _captionFocus.unfocus();
                    setState(() => _preview = !_preview);
                  },
          ),
          IconButton(
            tooltip: strings.stickerUndo,
            icon: const Icon(Icons.undo),
            onPressed:
                !_live && !_busy && _pointer == null && _history.isNotEmpty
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
                        onPressed: _live
                            ? (_styledAnimation == null ||
                                      _stylingMotion ||
                                      _styleFailed
                                  ? null
                                  : _finish)
                            : !_busy &&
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

class _StickerBackgroundPainter extends CustomPainter {
  const _StickerBackgroundPainter(this.background, this.check);
  final Color background, check;

  @override
  void paint(Canvas canvas, Size size) {
    final tile = Paint()..color = check;
    final area = Offset.zero & size;
    canvas.drawRect(area, Paint()..color = background);
    for (var y = 0; y < size.height; y += 16) {
      for (var x = (y ~/ 16).isEven ? 0 : 16; x < size.width; x += 32) {
        canvas.drawRect(
          Rect.fromLTWH(x.toDouble(), y.toDouble(), 16, 16),
          tile,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_StickerBackgroundPainter old) =>
      background != old.background || check != old.check;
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
    this.selectionBox,
  );
  final StickerSource source;
  final StickerLayer? layer;
  final Rect frame;
  final bool outline;
  final bool preview, preserveCanvas;
  final String caption;
  final TextDirection direction;
  final Rect? selectionBox;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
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
      preview != old.preview ||
      caption != old.caption ||
      direction != old.direction ||
      preserveCanvas != old.preserveCanvas;
}
