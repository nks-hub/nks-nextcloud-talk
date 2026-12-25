import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import 'clipboard_image_source.dart';
import 'pasted_image.dart';

/// Lets the draft field dismiss its own floating tile without taking focus.
final class ClipboardImageOfferController {
  bool Function()? _dismiss;

  bool dismissVisible() => _dismiss?.call() ?? false;
}

/// Offers the image waiting on the clipboard — usually a screenshot copied a
/// moment ago — as a tile floating over the end of the message list, to be
/// sent or dismissed in one tap. It takes no room in the composer: nothing
/// moves when it comes or goes.
///
/// The offer follows the clipboard while the chat is in front, including
/// desktop windows that are visible without focus.
final class ClipboardImageOffer extends ConsumerStatefulWidget {
  const ClipboardImageOffer({
    required this.focusNode,
    required this.blocked,
    required this.refresh,
    required this.sending,
    required this.onAttach,
    required this.onSend,
    this.controller,
    super.key,
  });

  final ClipboardImageOfferController? controller;

  /// A focus change is another chance to check for a clip.
  final FocusNode focusNode;

  /// Whether something else already occupies the composer: a prepared
  /// attachment, a voice recording, a send in flight.
  final bool Function() blocked;

  /// Fires when [blocked] may answer differently.
  final Listenable refresh;
  final bool sending;

  /// Puts the image into the composer like a pasted one; true once it waits
  /// there.
  final Future<bool> Function(PastedImage image) onAttach;

  /// Sends what the composer holds, same as the send button.
  final VoidCallback onSend;

  /// The identity of the image now on the clipboard, for [answer] once that
  /// image went into the composer some other way, such as Ctrl+V.
  static Future<String?> currentClip(ClipboardImageSource? source) async {
    try {
      return await source?.peek().timeout(const Duration(seconds: 1));
    } on Object {
      return null;
    }
  }

  /// Marks the clip [id] as answered in every pane, so no tile offers it
  /// again until something new is copied.
  static void answer(
    String id,
    ClipboardImageSource source,
    ClipboardOfferMemory memory,
  ) => _ClipboardImageOfferState._answer(id, source, memory);

  /// Forgets which clip was last sent or dismissed, as a restart of the app
  /// does to what is only held in memory.
  @visibleForTesting
  static void debugForgetHandledClip() {
    _ClipboardImageOfferState._handledClip.value = null;
    _ClipboardImageOfferState._unreadable = null;
    _ClipboardImageOfferState._restoring = null;
    _ClipboardImageOfferState._lastRead = null;
    _ClipboardImageOfferState._inFlight = null;
    _ClipboardImageOfferState._claimed.clear();
  }

  @override
  ConsumerState<ClipboardImageOffer> createState() =>
      _ClipboardImageOfferState();
}

final class _Offer {
  const _Offer(this.id, {this.raw, this.thumbnail});

  final String id;
  final Uint8List? raw;
  final ui.Image? thumbnail;
}

final class _ClipboardImageOfferState extends ConsumerState<ClipboardImageOffer>
    with WidgetsBindingObserver {
  final LayerLink _anchor = LayerLink();
  final OverlayPortalController _portal = OverlayPortalController();

  /// The clip the user already answered, in any room and any pane: it is not
  /// offered again until something new is copied. Every pane listens, so a
  /// tile answered in a thread does not stay behind in the room under it.
  static final ValueNotifier<String?> _handledClip = ValueNotifier<String?>(
    null,
  );

  /// A clip whose content arrived and is no image the engine decodes. Not
  /// stored: it only keeps the same clip from being read on every look.
  static String? _unreadable;

  /// Restores [_handledClip] from [ClipboardOfferMemory] once; every look
  /// waits for it, so none offers a clip answered before a restart.
  static Future<void>? _restoring;

  /// The content of the last clip read. Another room, or a return from a
  /// lost focus, offers it again without reading it again, which on Android
  /// would raise the system's paste notice each time.
  static ({String id, Uint8List raw})? _lastRead;

  /// The read under way, which a second pane looking at the same clip joins
  /// instead of copying the whole bitmap once more.
  static ({String id, Future<Uint8List?> bytes})? _inFlight;
  static final _claimed = <String>{};

  ClipboardImageSource? _source;
  _Offer? _offer;
  int _peekRound = 0;
  int _round = 0;

  /// The clip being read right now and the round reading it. A check that
  /// finds the same clip leaves that read alone instead of starting over.
  ({String id, int round})? _reading;

  /// The clip being taken: while the system asks the person, the app goes
  /// inactive and back, and that must not offer the same clip again.
  bool _taking = false;
  bool _foreground = true;
  bool _listening = false;

  /// Logical pixels between the top bar and the composer, measured after
  /// layout. The tile is fitted into them, and left out where it does not
  /// fit, such as a phone held sideways with the keyboard open.
  double? _spaceAbove;

  static void _answer(
    String id,
    ClipboardImageSource source,
    ClipboardOfferMemory memory,
  ) {
    _handledClip.value = id;
    if (_lastRead?.id == id) {
      _lastRead = null;
    }
    if (source.survivesRestart(id)) {
      unawaited(memory.write(id));
    }
    source.forget();
  }

  @override
  void initState() {
    super.initState();
    _source = ref.read(clipboardImageSourceProvider);
    _portal.show();
    _foreground = _visible(WidgetsBinding.instance.lifecycleState);
    WidgetsBinding.instance.addObserver(this);
    widget.focusNode.addListener(_check);
    widget.refresh.addListener(_handleRefresh);
    _handledClip.addListener(_handleAnswered);
    _listen(_foreground);
    // The field can already hold the focus when a room opens on desktop.
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_check()));
  }

  @override
  void didUpdateWidget(covariant ClipboardImageOffer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._dismiss = null;
    }
    if (!identical(oldWidget.focusNode, widget.focusNode)) {
      oldWidget.focusNode.removeListener(_check);
      widget.focusNode.addListener(_check);
    }
    if (!identical(oldWidget.refresh, widget.refresh)) {
      oldWidget.refresh.removeListener(_handleRefresh);
      widget.refresh.addListener(_handleRefresh);
    }
    if (oldWidget.sending && !widget.sending) {
      // A screenshot taken while the last message went out was skipped.
      WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_check()));
    }
  }

  @override
  void dispose() {
    widget.controller?._dismiss = null;
    WidgetsBinding.instance.removeObserver(this);
    widget.focusNode.removeListener(_check);
    widget.refresh.removeListener(_handleRefresh);
    _handledClip.removeListener(_handleAnswered);
    _listen(false);
    _round++;
    _offer?.thumbnail?.dispose();
    _offer = null;
    super.dispose();
  }

  /// Follows the clipboard's change signal only while the app is on screen;
  /// on Windows that signal is a timer.
  void _listen(bool on) {
    final changes = _source?.changes;
    if (changes == null || on == _listening) {
      return;
    }
    _listening = on;
    if (on) {
      changes.addListener(_check);
    } else {
      changes.removeListener(_check);
    }
  }

  /// Resumed, and on a desktop also inactive: a window that lost the focus
  /// to the screenshot tool is still on screen.
  bool _visible(AppLifecycleState? state) =>
      state == null ||
      state == AppLifecycleState.resumed ||
      (state == AppLifecycleState.inactive &&
          (_source?.offersWhileVisible ?? false));

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = _visible(state);
    _listen(_foreground);
    if (_foreground) {
      unawaited(_check());
    } else if (state != AppLifecycleState.inactive) {
      // Inactive is also a desktop window that merely lost focus, or a
      // permission dialog; the image only has to go once the app is hidden.
      _round++;
      _reading = null;
      _lastRead = null;
      if (_offer != null) {
        _drop();
        // A hidden app gets no frames on its own, and the card on screen
        // still holds the picture until one is built.
        WidgetsBinding.instance.scheduleForcedFrame();
      }
    }
  }

  @override
  void didChangeMetrics() {
    // The keyboard or a resize moved the composer.
    if (_offer != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _measureSpace());
    }
  }

  void _handleRefresh() {
    if (widget.blocked()) {
      _drop();
    } else {
      // A screenshot taken while the composer was busy was skipped.
      unawaited(_check());
    }
  }

  void _handleAnswered() {
    final offer = _offer;
    if (offer != null && offer.id == _handledClip.value) {
      _drop();
    }
  }

  void _measureSpace() {
    final box = mounted ? context.findRenderObject() : null;
    if (box is! RenderBox || !box.attached || !box.hasSize) {
      return;
    }
    final view = View.of(context);
    final top = view.padding.top / view.devicePixelRatio + kToolbarHeight;
    final space = box.localToGlobal(Offset.zero).dy - top;
    if (_spaceAbove == null || (space - _spaceAbove!).abs() >= 1) {
      setState(() => _spaceAbove = space);
    }
  }

  Future<void> _check() async {
    final source = _source;
    bool unavailable() =>
        !mounted || !_foreground || _taking || widget.blocked();
    if (source == null || unavailable()) {
      return;
    }
    final peekRound = ++_peekRound;
    bool superseded() => unavailable() || peekRound != _peekRound;
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    final id = await ClipboardImageOffer.currentClip(source);
    if (superseded()) {
      return;
    }
    if (id == null) {
      // A read still running is for an image that is no longer there.
      _round++;
      _reading = null;
      _lastRead = null;
      _drop();
      return;
    }
    await (_restoring ??= () async {
      final stored = await ref.read(clipboardOfferMemoryProvider).read();
      _handledClip.value ??= stored;
    }());
    if (superseded()) {
      return;
    }
    if (id == _handledClip.value || id == _unreadable) {
      _drop();
      return;
    }
    if (id == _offer?.id || id == _reading?.id) {
      return;
    }
    final round = ++_round;
    bool stale() => unavailable() || round != _round;
    // The tile must not keep showing, and sending, the picture before this
    // one while the new one is read, or when reading it fails.
    _drop();
    if (source.readNeedsConsent) {
      setState(() => _offer = _Offer(id));
      return;
    }
    _reading = (id: id, round: round);
    try {
      await _readAndOffer(source, id, pixelRatio, stale);
    } finally {
      if (_reading?.round == round) {
        _reading = null;
      }
    }
  }

  Future<void> _readAndOffer(
    ClipboardImageSource source,
    String id,
    double pixelRatio,
    bool Function() stale,
  ) async {
    var raw = _lastRead?.id == id ? _lastRead!.raw : null;
    if (raw == null) {
      // Null is a clipboard another program still holds open, or one that
      // changed in the meantime; neither says anything about this clip, so
      // it is asked again on a later look. No time limit: an owner that
      // renders on demand may take a while, and a newer clip makes this
      // read stale anyway.
      for (var attempt = 0; attempt < 3 && raw == null; attempt++) {
        if (attempt > 0) {
          await Future<void>.delayed(const Duration(milliseconds: 300));
          if (stale()) {
            return;
          }
        }
        try {
          raw = await _readOnce(source, id);
        } on Object {
          raw = null;
        }
      }
      if (stale() || id == _handledClip.value) {
        return;
      }
      if (raw == null) {
        // The owner still advertises an image. Let the user retry without
        // changing rooms, and keep direct send disabled until a preview exists.
        setState(() => _offer = _Offer(id));
        return;
      }
      // The identity was taken before the content. A tool that writes in
      // steps may have moved on in between; that newer clip is read anew.
      if (await ClipboardImageOffer.currentClip(source) != id) {
        if (!stale()) {
          unawaited(_check());
        }
        return;
      }
      if (stale()) {
        return;
      }
      _lastRead = (id: id, raw: raw);
    }
    ui.Image? thumbnail;
    try {
      thumbnail = await _decodeThumbnail(
        raw,
        (ClipboardImageOfferCard.thumbnailSize * pixelRatio).round(),
      );
    } on Object {
      thumbnail = null;
    }
    if (thumbnail == null) {
      _unreadable = id;
      if (_lastRead?.id == id) {
        _lastRead = null;
      }
      return;
    }
    if (stale() || id == _handledClip.value) {
      thumbnail.dispose();
      return;
    }
    final offer = _Offer(id, raw: raw, thumbnail: thumbnail);
    setState(() => _offer = offer);
  }

  static Future<Uint8List?> _readOnce(ClipboardImageSource source, String id) {
    final running = _inFlight;
    if (running != null && running.id == id) {
      return running.bytes;
    }
    final bytes = source.read();
    _inFlight = (id: id, bytes: bytes);
    void done() {
      if (identical(_inFlight?.bytes, bytes)) {
        _inFlight = null;
      }
    }

    unawaited(bytes.then<void>((_) => done(), onError: (Object _) => done()));
    return bytes;
  }

  /// The picture at the size it is shown, decoded by the engine off the UI
  /// thread. Limit the long side too, including for panoramic screenshots.
  static Future<ui.Image> _decodeThumbnail(Uint8List bytes, int extent) async {
    final codec = await ui.instantiateImageCodecWithSize(
      await ui.ImmutableBuffer.fromUint8List(bytes),
      getTargetSize: (width, height) {
        final scale = math.min(1.0, extent / math.max(width, height));
        return ui.TargetImageSize(
          width: math.max(1, (width * scale).round()),
          height: math.max(1, (height * scale).round()),
        );
      },
    );
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  void _drop() {
    final offer = _offer;
    if (offer == null) {
      return;
    }
    _offer = null;
    offer.thumbnail?.dispose();
    if (!mounted) {
      return;
    }
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {});
        }
      });
    } else {
      setState(() {});
    }
  }

  void _answered(String id) {
    final source = _source;
    if (source != null) {
      _answer(id, source, ref.read(clipboardOfferMemoryProvider));
    }
  }

  bool _dismiss(_Offer offer) {
    if (!identical(_offer, offer)) {
      return false;
    }
    _answered(offer.id);
    _drop();
    return true;
  }

  Future<void> _take(_Offer offer, {required bool send}) async {
    final source = _source;
    if (!identical(_offer, offer) ||
        source == null ||
        !_foreground ||
        _taking ||
        widget.blocked() ||
        !_claimed.add(offer.id)) {
      return;
    }
    // Cleared before the first await, so a second tap finds nothing to send.
    _drop();
    _taking = true;
    final round = _round;
    try {
      // Only what the tile showed: the clipboard may hold something newer by
      // now, and the tile for that is on its way.
      if (await ClipboardImageOffer.currentClip(source) != offer.id ||
          !mounted ||
          round != _round ||
          widget.blocked()) {
        return;
      }
      var raw = offer.raw;
      if (raw == null) {
        // The system asks the person here and waits for the answer. A
        // refusal leaves the clip unanswered, for the next look to offer.
        try {
          raw = await source.read().timeout(const Duration(minutes: 1));
        } on Object {
          raw = null;
        }
        if (raw == null ||
            await ClipboardImageOffer.currentClip(source) != offer.id) {
          return;
        }
      }
      final image = await normalizePastedImage(raw);
      if (image == null ||
          !mounted ||
          round != _round ||
          widget.blocked() ||
          _handledClip.value == offer.id) {
        return;
      }
      final attached = await widget.onAttach(image);
      if (!attached || !mounted) {
        return;
      }
      _answered(offer.id);
      if (send && _foreground && round == _round) {
        widget.onSend();
      }
    } finally {
      _claimed.remove(offer.id);
      _taking = false;
      if (mounted) {
        unawaited(_check());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Nothing of the offer takes part in the composer's layout: this is a
    // point at the composer's top edge, and the tile hangs above it in the
    // overlay, over the end of the message list.
    return LayoutBuilder(
      builder: (context, constraints) => CompositedTransformTarget(
        link: _anchor,
        child: OverlayPortal(
          controller: _portal,
          overlayChildBuilder: (context) =>
              _buildOverlay(context, constraints.maxWidth),
          child: const SizedBox(width: double.infinity),
        ),
      ),
    );
  }

  Widget _buildOverlay(BuildContext context, double paneWidth) {
    final offer = _offer;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    if (offer != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _measureSpace());
    }
    final space = _spaceAbove;
    final maxHeight = space == null
        ? 0.0
        : math.min(ClipboardImageOfferCard.maximumHeight, space - 12);
    // A clip can be ready but hidden when the pane is too small. Escape
    // should then stay available to the rest of the composer.
    final visible = offer != null && maxHeight >= 48 && paneWidth >= 96;
    widget.controller?._dismiss = visible ? () => _dismiss(offer) : null;
    final child = !visible
        ? const SizedBox.shrink()
        // Part of the field's own tap region, so a tap on the tile does not
        // take the focus, and with it the soft keyboard, away.
        : TextFieldTapRegion(
            key: ValueKey<String>(offer.id),
            child: ClipboardImageOfferCard(
              thumbnail: offer.thumbnail,
              maxWidth: math.min(
                ClipboardImageOfferCard.maximumWidth,
                paneWidth,
              ),
              maxHeight: maxHeight,
              onAttach: () => unawaited(_take(offer, send: false)),
              onDismiss: () => _dismiss(offer),
              // Without a preview the person has not seen the picture yet:
              // it goes into the composer first, where they do.
              offersSend: offer.raw != null,
              onSend: widget.sending
                  ? null
                  : () => unawaited(_take(offer, send: true)),
            ),
          );
    return Positioned(
      left: 0,
      top: 0,
      child: CompositedTransformFollower(
        link: _anchor,
        showWhenUnlinked: false,
        targetAnchor: rtl ? Alignment.topLeft : Alignment.topRight,
        followerAnchor: rtl ? Alignment.bottomLeft : Alignment.bottomRight,
        // Leave the field and the last line of the message list easy to tap.
        offset: const Offset(0, -12),
        child: AnimatedSwitcher(
          // A hidden app gets no frames to play an exit in, so a new switcher
          // drops the card at once. A change of the motion setting keeps
          // this one, and with it the card and its picture.
          key: ValueKey<bool>(offer == null && !_foreground),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 180),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          layoutBuilder: (current, previous) => Stack(
            alignment: AlignmentDirectional.bottomEnd,
            children: [...previous, ?current],
          ),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.94, end: 1).animate(animation),
              alignment: rtl ? Alignment.bottomLeft : Alignment.bottomRight,
              child: child,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A preview with separate controls for adding, sending and dismissing.
final class ClipboardImageOfferCard extends StatefulWidget {
  const ClipboardImageOfferCard({
    required this.thumbnail,
    required this.onAttach,
    required this.onDismiss,
    required this.onSend,
    this.maxWidth = maximumWidth,
    this.maxHeight = maximumHeight,
    this.offersSend = true,
    super.key,
  });

  static const double maximumWidth = 308;
  static const double maximumHeight = 76;
  static const double thumbnailSize = 56;

  final ui.Image? thumbnail;
  final double maxWidth;
  final double maxHeight;
  final VoidCallback onAttach;
  final VoidCallback onDismiss;
  final bool offersSend;
  final VoidCallback? onSend;

  @override
  State<ClipboardImageOfferCard> createState() =>
      _ClipboardImageOfferCardState();
}

final class _ClipboardImageOfferCardState
    extends State<ClipboardImageOfferCard> {
  // The offer and the exit animation can end in different frames.
  late ui.Image? _thumbnail = widget.thumbnail?.clone();

  @override
  void didUpdateWidget(covariant ClipboardImageOfferCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.thumbnail != widget.thumbnail) {
      _thumbnail?.dispose();
      _thumbnail = widget.thumbnail?.clone();
    }
  }

  @override
  void dispose() {
    _thumbnail?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final image = _thumbnail;
    final send = widget.offersSend && widget.maxWidth >= 144;
    final actionWidth = widget.maxWidth - (send ? 96 : 48);
    final showLabel = actionWidth >= 142;
    final textScale = MediaQuery.textScalerOf(context);
    final showHint =
        textScale.scale(14) + textScale.scale(12) <
        (widget.maxHeight - 14) / 1.5;
    final thumbnailSize = math.min(
      ClipboardImageOfferCard.thumbnailSize,
      math.min(widget.maxHeight - 12, actionWidth - 12),
    );
    final preview = ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: ColoredBox(
        color: scheme.secondaryContainer,
        child: SizedBox.square(
          dimension: thumbnailSize,
          child: image == null
              ? Icon(
                  Icons.content_paste_rounded,
                  color: scheme.onSecondaryContainer,
                )
              : RawImage(image: image, fit: BoxFit.contain),
        ),
      ),
    );
    final content = ExcludeSemantics(
      child: Row(
        mainAxisAlignment: showLabel
            ? MainAxisAlignment.start
            : MainAxisAlignment.center,
        children: [
          if (showLabel) const SizedBox(width: 8),
          preview,
          if (showLabel) ...[
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      strings.clipboardImageLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  if (showHint)
                    Text(
                      strings.clipboardAddToMessage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      liveRegion: true,
      label: strings.clipboardImageOfferTitle,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): widget.onDismiss,
        },
        child: FocusTraversalGroup(
          child: Material(
            key: const Key('clipboard-image-offer'),
            color: scheme.surfaceContainerHigh,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(color: scheme.outlineVariant),
            ),
            clipBehavior: Clip.antiAlias,
            child: SizedBox(
              width: widget.maxWidth,
              height: widget.maxHeight,
              child: Row(
                children: [
                  Expanded(
                    child: Tooltip(
                      message: strings.clipboardImageOfferAttach,
                      child: Semantics(
                        button: true,
                        child: InkWell(
                          key: const Key('clipboard-image-offer-attach'),
                          onTap: widget.onAttach,
                          child: SizedBox.expand(child: content),
                        ),
                      ),
                    ),
                  ),
                  if (send)
                    IconButton.filled(
                      key: const Key('clipboard-image-offer-send'),
                      tooltip: strings.clipboardImageOfferSend,
                      onPressed: widget.onSend,
                      style: IconButton.styleFrom(
                        visualDensity: VisualDensity.standard,
                        tapTargetSize: MaterialTapTargetSize.padded,
                        minimumSize: const Size.square(36),
                        fixedSize: const Size.square(36),
                        padding: EdgeInsets.zero,
                      ),
                      icon: const Icon(Icons.arrow_upward_rounded, size: 20),
                    ),
                  IconButton(
                    key: const Key('clipboard-image-offer-dismiss'),
                    tooltip: strings.clipboardImageOfferDismiss,
                    onPressed: widget.onDismiss,
                    style: IconButton.styleFrom(
                      minimumSize: const Size.square(48),
                      visualDensity: VisualDensity.standard,
                    ),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
