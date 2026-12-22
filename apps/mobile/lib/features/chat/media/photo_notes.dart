import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talk_protocol/talk_protocol.dart' show AccountId, ChatMessage;
import 'package:uuid/uuid.dart';

import '../../../app_providers.dart';
import '../../../core/closable_text_menu.dart';
import '../../../core/desktop_metrics.dart';
import '../../../core/window_activity.dart';
import '../../../data/app_database.dart';
import '../../../data/chat_media_repository.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../calls/call_participants_sheet.dart'
    show callParticipantNamesProvider;
import '../../owntalk_extensions/owntalk_extensions_service.dart';
import '../composer/account_collection_store.dart';
import '../composer/composer_text_editing.dart';
import 'photo_note_message.dart';
import 'photo_note_signals.dart';

part 'photo_notes_canvas.dart';
part 'photo_notes_panel.dart';
part 'photo_notes_sync.dart';
part 'photo_notes_overlay.dart';
part 'photo_notes_summary.dart';

typedef PhotoNoteTarget = ({String room, int message, int file});
const _feature = 'chat.photoNotes';
final _support = FutureProvider.autoDispose.family<bool, String>(
  (ref, account) =>
      ref.watch(ownTalkExtensionsServiceProvider).supports(account, _feature),
);

/// A shared photo and what is needed to open its original.
typedef NotedPhoto = ({
  StoredAccount account,
  PhotoNoteTarget target,
  ChatMediaRepository repository,
  Uri uri,
  String contentType,
  String name,
});

/// Opens the discussion on [photo], at [pin] when it still exists.
Future<void> openPhotoNotes(
  BuildContext context,
  NotedPhoto photo, {
  String? pin,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final viewer = _discussion(_viewerKey(photo));
  if (container.exists(viewer)) container.read(viewer).covered = true;
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      settings: const RouteSettings(name: '/chat/image/notes'),
      builder: (_) => _PhotoNotesScreen(photo: photo, pin: pin),
    ),
  );
  if (container.exists(viewer)) {
    final feed = container.read(viewer);
    // A feed that lost its photo never asks again, and the photo may be back.
    feed.stopped ? container.invalidate(viewer) : feed.covered = false;
  }
  final room = (accountId: photo.account.id, roomToken: photo.target.room);
  if (container.exists(photoNoteSummariesProvider(room))) {
    container.read(photoNoteSummariesProvider(room)).refresh();
  }
}

class PhotoNotesButton extends ConsumerWidget {
  const PhotoNotesButton({super.key, required this.photo});
  final NotedPhoto photo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(_support(photo.account.id)).valueOrNull != true) {
      return const SizedBox.shrink();
    }
    final pins = _viewerPins(ref, photo).length;
    return IconButton(
      key: const Key('open-photo-notes'),
      color: Colors.white,
      tooltip: AppLocalizations.of(context).photoNotes,
      icon: Badge.count(
        count: pins,
        isLabelVisible: pins > 0,
        child: const Icon(Icons.add_location_alt_outlined),
      ),
      onPressed: () => unawaited(openPhotoNotes(context, photo)),
    );
  }
}

typedef _PhotoEntry = ({String id, String author, String body, int? createdAt});

_PhotoEntry _entry(Map data) => (
  id: data['id'] as String,
  author: data['author'] as String,
  body: data['body'] as String,
  // Posts written before OwnTalk Extensions 0.11 have no timestamp.
  createdAt: data['createdAt'] as int?,
);

class _Pin {
  const _Pin(this.entry, this.point, this.replies);
  final _PhotoEntry entry;
  final Offset point;
  final List<_PhotoEntry> replies;
  @override
  bool operator ==(Object other) =>
      other is _Pin &&
      entry == other.entry &&
      point == other.point &&
      listEquals(replies, other.replies);

  @override
  int get hashCode => Object.hash(entry, point, Object.hashAll(replies));

  factory _Pin.fromJson(Map data) {
    double coordinate(String key) {
      final value = (data[key] as num).toDouble();
      if (!value.isFinite || value < 0 || value > 1) {
        throw const FormatException();
      }
      return value;
    }

    return _Pin(_entry(data), Offset(coordinate('x'), coordinate('y')), [
      for (final reply in data['replies'] as List) _entry(reply as Map),
    ]);
  }
}

class _PhotoNotesScreen extends ConsumerStatefulWidget {
  const _PhotoNotesScreen({required this.photo, this.pin});
  final NotedPhoto photo;

  /// Selected once the pins arrive.
  final String? pin;
  @override
  ConsumerState<_PhotoNotesScreen> createState() => _PhotoNotesScreenState();
}

/// `request` is the ID the text goes out under, null once it was edited.
/// `lost` is the last ID the server never answered, so it may have saved it.
typedef _ReplyDraft = ({
  TextEditingValue value,
  String? request,
  String? lost,
  int? error,
});

/// Holds the text of a pin that has no ID yet among the reply drafts.
const _newPin = '';

class _PhotoNotesScreenState extends ConsumerState<_PhotoNotesScreen> {
  final _editor = TextEditingController();
  final _focus = FocusNode();
  final _positionFocus = FocusNode();
  final _transform = TransformationController();
  final _drafts = <String, _ReplyDraft>{};
  final _unread = <String>{};
  ProviderSubscription<_PhotoDiscussion>? _subscription;
  _PhotoDiscussion? _feed;
  ui.Image? _image;
  String? _selected, _requestId, _lostId, _seen, _lastSent;
  List<_Pin> _pins = const [];
  Offset? _draft;
  bool _placing = false, _saving = false, _opening = true;
  int? _error, _writeError;
  bool get _canEdit => _feed?.canEdit == true;
  bool get _adding => _placing || _draft != null;
  _Pin? get _pin => _pins.where((p) => p.entry.id == _selected).firstOrNull;
  PhotoNoteRoom get _room =>
      (accountId: widget.photo.account.id, roomToken: widget.photo.target.room);

  @override
  void initState() {
    super.initState();
    ref.listenManual(windowActiveProvider, (_, active) {
      if (active) unawaited(_markSeen(_pins));
    });
    unawaited(_load());
  }

  @override
  void dispose() {
    _image?.dispose();
    _editor.dispose();
    _focus.dispose();
    _positionFocus.dispose();
    _transform.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    _subscription?.close();
    setState(() {
      _opening = true;
      _error = null;
    });
    try {
      final photo = widget.photo;
      final file = await photo.repository.loadOriginalFile(
        account: photo.account,
        uri: photo.uri,
        expectedContentType: photo.contentType,
      );
      var version = file.etag?.trim();
      if (version == null || version.isEmpty || version.startsWith('W/')) {
        throw const FormatException();
      }
      if (version.length >= 2 &&
          version.startsWith('"') &&
          version.endsWith('"')) {
        version = version.substring(1, version.length - 1);
      }
      if (version.isEmpty) throw const FormatException();
      final codec = await ui.instantiateImageCodecWithSize(
        await ui.ImmutableBuffer.fromUint8List(file.body),
        getTargetSize: (w, h) {
          const maximum = 2048;
          if (w <= maximum && h <= maximum) {
            return ui.TargetImageSize(width: w, height: h);
          }
          return w >= h
              ? ui.TargetImageSize(width: maximum)
              : ui.TargetImageSize(height: maximum);
        },
      );
      late final ui.Image image;
      try {
        image = (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
      if (!mounted) {
        image.dispose();
        return;
      }

      _image = image;
      _transform.value = Matrix4.identity();
      final provider = _discussion((
        account: photo.account.id,
        photo: photo.target,
        version: version,
      ));
      if (ref.exists(provider) && ref.read(provider).stopped) {
        ref.invalidate(provider);
      }
      _subscription = ref.listenManual(
        provider,
        (_, feed) => _updated(feed),
        fireImmediately: true,
      );
    } on Object {
      if (mounted) setState(() => _error = 0);
    }
  }

  void _updated(_PhotoDiscussion feed) {
    final pins = feed.pins;
    if (feed.unavailable) ref.invalidate(_support(widget.photo.account.id));
    setState(() {
      _feed = feed;
      _error = feed.error;
      if (feed.stopped) {
        _image?.dispose();
        _image = null;
        _pins = const [];
        _unread.clear();
        // The photo and what others wrote go, the reader's own text does not.
        _keepText();
        _show(null);
        return;
      }
      if (pins == null) return;
      // Being read-only explains a refused send better than the failure does.
      if (!feed.canEdit && !_saving) _writeError = null;
      if (!_opening) {
        final previous = {for (final p in _pins) p.entry.id: p.replies.length};
        for (final p in pins) {
          final own = _drafts[p.entry.id]?.lost;
          if (p.entry.id != _selected &&
              p.entry.id != _lostId &&
              previous[p.entry.id] !=
                  p.replies.where((r) => own == null || r.id != own).length) {
            _unread.add(p.entry.id);
          }
        }
      }
      _pins = pins;
      if (_opening) {
        _opening = false;
        if (pins.any((p) => p.entry.id == widget.pin)) _show(widget.pin);
      } else if (_selected != null && _pin == null) {
        _keepText();
        _show(null);
      }
      // A retry can find the original post after its HTTP response was lost.
      if (!_saving && _lostId != null && _posted(_lostId) != null) {
        _sent(_lostId!);
      }
      for (final MapEntry(:key, value: draft) in _drafts.entries.toList()) {
        final post = _posted(draft.lost);
        if (post == null) continue;
        if (draft.request != null || draft.value.text.trim() == post.body) {
          _drafts.remove(key);
        } else {
          _drafts[key] = (
            value: draft.value,
            request: null,
            lost: null,
            error: null,
          );
        }
      }
    });
    if (pins != null) unawaited(_markSeen(pins));
  }

  _PhotoEntry? _posted(String? id) => _pins
      .expand((p) => [p.entry, ...p.replies])
      .where((entry) => entry.id == id)
      .firstOrNull;

  Future<void> _markSeen(List<_Pin> pins) async {
    if (_adding || !ref.read(windowActiveProvider)) return;
    _PhotoEntry? last;
    String? thread;
    for (final pin in pins) {
      for (final entry in [pin.entry, ...pin.replies]) {
        if ((entry.createdAt ?? 0) >= (last?.createdAt ?? 0)) {
          last = entry;
          thread = pin.entry.id;
        }
      }
    }
    if (last == null || last.id == _seen) return;
    if (_selected != null && _selected != thread) return;
    _seen = last.id;
    try {
      await ref
          .read(photoNoteSeenStoreProvider)
          .mark(
            AccountId.parse(widget.photo.account.id),
            widget.photo.target,
            last.id,
          );
    } on Object {
      // The dot in the conversation stays; the discussion itself is fine.
    }
  }

  void _show(String? id) {
    _selected = id;
    _unread.remove(id);
    _draft = null;
    _placing = false;
    final draft = _drafts.remove(id);
    _requestId = draft?.request;
    _lostId = draft?.lost;
    _writeError = draft?.error;
    _editor.value = draft?.value ?? TextEditingValue.empty;
  }

  void _select(String? id) {
    if (_saving || _adding || id == _selected) return;
    if (id == null) _focus.unfocus();
    setState(() {
      _keepText();
      _show(id);
    });
    unawaited(_markSeen(_pins));
  }

  void _keepText() {
    if (_editor.text.trim().isEmpty) return;
    _drafts[_selected ?? _newPin] = (
      value: _editor.value.copyWith(composing: TextRange.empty),
      request: _requestId,
      lost: _lostId,
      error: _writeError,
    );
  }

  void _startPin() {
    setState(() => _placing = true);
    _positionFocus.requestFocus();
  }

  void _position(Offset point) {
    setState(() {
      _draft = point;
      _placing = false;
      if (_drafts.remove(_newPin) case final kept?) {
        _editor.value = kept.value;
        _lostId = kept.lost;
      }
      _requestId = null;
      _writeError = null;
    });
    _focus.requestFocus();
  }

  Future<bool> _discard() async {
    final s = AppLocalizations.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(s.photoDiscardTitle),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(s.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(s.photoDiscard),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _back() async {
    if (_saving) return;
    if (_selected != null) {
      _select(null);
    } else if (_adding) {
      if (_editor.text.trim().isNotEmpty && !await _discard()) return;
      if (!mounted || !_adding) return;
      _focus.unfocus();
      setState(() => _show(null));
    } else if (_drafts.isEmpty || await _discard()) {
      if (mounted) Navigator.of(context).pop();
    }
  }

  void _sent(String request) {
    _lastSent = request;
    final target = _selected ?? request;
    _drafts.remove(target);
    // Text changed after its response was lost is not what the server saved.
    if (_requestId != request &&
        _editor.text.trim() != _posted(request)?.body) {
      _drafts[target] = (
        value: _editor.value,
        request: null,
        lost: null,
        error: null,
      );
    }
    _show(target);
    unawaited(_markSeen(_pins));
    final summaries = photoNoteSummariesProvider(_room);
    if (ref.exists(summaries)) ref.read(summaries).refresh();
  }

  Future<void> _save() async {
    final body = _editor.text.trim(), draft = _draft;
    if (!_canEdit ||
        _saving ||
        body.isEmpty ||
        (draft == null && _selected == null)) {
      return;
    }
    final repeated = _requestId != null && _requestId == _lostId;
    setState(() {
      _saving = true;
      _writeError = null;
    });
    try {
      // The earlier wording or spot may have been saved. Under a new ID the
      // server could not tell, and would keep both.
      if (_lostId case final lost? when lost != _requestId) {
        await _feed!.reread();
        if (!mounted || _feed!.stopped || !_canEdit) return;
        if (_posted(lost) != null) {
          setState(() => _sent(lost));
          return;
        }
      }
      final id = _lostId = _requestId ??= const Uuid().v4();
      await _feed!.post(_selected, {
        'requestId': id,
        'body': body,
        if (draft != null) ...{'x': draft.dx, 'y': draft.dy},
      });
      if (!mounted || _feed!.stopped) return;
      if (_posted(id) == null) throw const FormatException();
      setState(() => _sent(id));
    } on Object catch (e) {
      if (!mounted || _feed!.stopped) return;
      final status = e is OwnTalkExtensionsException ? e.statusCode ?? 0 : 0;
      setState(() {
        _writeError = status;
        // A refused first attempt was not saved. A refused repeat says
        // nothing about the attempt before it.
        if (!repeated &&
            status >= 400 &&
            status < 500 &&
            _lostId == _requestId) {
          _lostId = null;
        }
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final names = ref.watch(callParticipantNamesProvider(_room)).valueOrNull;
    final image = _image, pin = _pin;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    // Measured without the keyboard: a layout that changed when it opened
    // would rebuild the field being typed into and close it again.
    final short =
        MediaQuery.sizeOf(context).height -
            MediaQuery.viewPaddingOf(context).vertical -
            kToolbarHeight <
        360;
    final editing = _draft != null || pin != null;
    final title = pin != null
        ? '${s.photoPin} ${_pins.indexOf(pin) + 1}'
        : _adding
        ? s.photoAddPin
        : s.photoNotes;
    // The iOS edge swipe is the whole-page gesture, and a route that vetoes
    // the pop has none. The other platforms step back through [_back].
    final leavesOpenPin = Theme.of(context).platform == TargetPlatform.iOS;
    final canLeave =
        !_saving &&
        _drafts.isEmpty &&
        (leavesOpenPin || (!_adding && pin == null));
    final canvas = image == null
        ? null
        : _PhotoCanvas(
            image: image,
            showZoom: !keyboard,
            pins: _pins,
            selected: _selected,
            draft: _draft,
            placing: _placing,
            focusNode: _positionFocus,
            transform: _transform,
            onPick: !_saving && _canEdit && pin == null ? _position : null,
            onSelect: _saving || _adding ? null : _select,
          );
    final panel = _panel(
      context,
      names ?? const {},
      editing && (_canEdit || _editor.text.isNotEmpty)
          ? _PhotoComposer(
              controller: _editor,
              focus: _focus,
              adding: _adding,
              enabled: _canEdit,
              sending: _saving,
              onChanged: () {
                ref.read(windowActivityProvider)?.recordInteraction();
                _requestId = null;
                if (_writeError != null) setState(() => _writeError = null);
              },
              onSend: _save,
            )
          : null,
    );
    return ValueListenableBuilder(
      valueListenable: _editor,
      builder: (_, typed, page) => PopScope<void>(
        canPop: canLeave && typed.text.trim().isEmpty,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_back());
        },
        child: page!,
      ),
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(
            LogicalKeyboardKey.escape,
            includeRepeats: false,
          ): () {
            if (!ClosableTextMenu.close()) unawaited(_back());
          },
        },
        // Its own scope: focus dropped by a field stays below the shortcut.
        child: FocusScope(
          autofocus: true,
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                tooltip: pin != null
                    ? s.photoBackToPins
                    : MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: _saving ? null : _back,
                icon: Badge(
                  isLabelVisible: pin != null && _unread.isNotEmpty,
                  child: const BackButtonIcon(),
                ),
              ),
              title: Tooltip(
                message: widget.photo.name,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title),
                    if (pin != null &&
                        pin.replies.isNotEmpty &&
                        MediaQuery.textScalerOf(context).scale(14) < 18)
                      Text(
                        s.photoPinRepliesCount(pin.replies.length),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              actions: [
                if (_adding)
                  TextButton(
                    onPressed: _saving ? null : _back,
                    child: Text(s.cancel),
                  )
                else if (image != null)
                  IconButton(
                    onPressed: _feed?.refresh,
                    tooltip: s.refresh,
                    icon: const Icon(Icons.refresh),
                  ),
              ],
            ),
            body: SafeArea(
              child: canvas == null
                  ? panel
                  : LayoutBuilder(
                      builder: (context, box) {
                        if (box.maxWidth >= 700 ||
                            (box.maxWidth >= 560 && short)) {
                          return Row(
                            children: [
                              Expanded(child: canvas),
                              const VerticalDivider(width: 1),
                              SizedBox(
                                width: (box.maxWidth * .36).clamp(300, 440),
                                child: panel,
                              ),
                            ],
                          );
                        }
                        final height = box.maxHeight;
                        final share = keyboard ? (_adding ? .5 : .34) : .50;
                        // Three lines and the counter, just below the text
                        // size at which the field shrinks to a single line.
                        final limit = (height - 168).clamp(0.0, height);
                        final naturalHeight =
                            box.maxWidth * image!.height / image.width;
                        final preferred = naturalHeight + (keyboard ? 0 : 56);
                        final pictureHeight = preferred.clamp(
                          (height * .30).clamp(0.0, limit),
                          (height * share).clamp(0.0, limit),
                        );
                        return Column(
                          children: [
                            SizedBox(height: pictureHeight, child: canvas),
                            Expanded(child: panel),
                          ],
                        );
                      },
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
