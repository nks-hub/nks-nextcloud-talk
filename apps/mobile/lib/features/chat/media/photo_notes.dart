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
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      settings: const RouteSettings(name: '/chat/image/notes'),
      builder: (_) => _PhotoNotesScreen(photo: photo, pin: pin),
    ),
  );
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
    final pins = _viewerPins(context, ref, photo).length;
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

typedef _ReplyDraft = ({TextEditingValue value, String? request, int? error});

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
  String? _selected, _requestId, _seen, _lastSent;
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
        _drafts.clear();
        _unread.clear();
        _show(null);
        return;
      }
      if (pins == null) return;
      if (!_opening) {
        final previous = {for (final p in _pins) p.entry.id: p.replies.length};
        for (final p in pins) {
          if (p.entry.id != _selected &&
              p.entry.id != _requestId &&
              previous[p.entry.id] != p.replies.length) {
            _unread.add(p.entry.id);
          }
        }
      }
      _pins = pins;
      if (_opening) {
        _opening = false;
        if (pins.any((p) => p.entry.id == widget.pin)) _show(widget.pin);
      } else if (_selected != null && _pin == null) {
        _show(null);
      }
      // A retry can find the original post after its HTTP response was lost.
      if (!_saving && _requestId != null && _posted(_requestId!)) {
        _sent(_requestId!);
      }
      _drafts.removeWhere(
        (_, draft) => draft.request != null && _posted(draft.request!),
      );
    });
    if (pins != null) unawaited(_markSeen(pins));
  }

  bool _posted(String id) =>
      _pins.any((p) => p.entry.id == id || p.replies.any((r) => r.id == id));

  Future<void> _markSeen(List<_Pin> pins) async {
    if (_adding || !isWindowActive(WidgetsBinding.instance.lifecycleState)) {
      return;
    }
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
    _writeError = draft?.error;
    _editor.value = draft?.value ?? TextEditingValue.empty;
  }

  void _select(String? id) {
    if (_saving || _adding || id == _selected) return;
    if (id == null) _focus.unfocus();
    setState(() {
      if (_selected != null && _editor.text.trim().isNotEmpty) {
        _drafts[_selected!] = (
          value: _editor.value.copyWith(composing: TextRange.empty),
          request: _requestId,
          error: _writeError,
        );
      }
      _show(id);
    });
    unawaited(_markSeen(_pins));
  }

  void _startPin() {
    setState(() => _placing = true);
    _positionFocus.requestFocus();
  }

  void _position(Offset point) {
    setState(() {
      _draft = point;
      _placing = false;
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
    final id = _requestId ??= const Uuid().v4();
    setState(() {
      _saving = true;
      _writeError = null;
    });
    try {
      await _feed!.post(_selected, {
        'requestId': id,
        'body': body,
        if (draft != null) ...{'x': draft.dx, 'y': draft.dy},
      });
      if (!mounted || _feed!.stopped) return;
      if (!_posted(id)) throw const FormatException();
      setState(() => _sent(id));
    } on Object catch (e) {
      if (!mounted || _feed!.stopped) return;
      setState(
        () => _writeError = e is OwnTalkExtensionsException
            ? e.statusCode ?? 0
            : 0,
      );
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
    final editing = _draft != null || pin != null;
    final title = pin != null
        ? '${s.photoPin} ${_pins.indexOf(pin) + 1}'
        : _adding
        ? s.photoAddPin
        : s.photoNotes;
    final canLeave = !_saving && !_adding && pin == null && _drafts.isEmpty;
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
    return PopScope<void>(
      canPop: canLeave,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_back());
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              unawaited(_back()),
        },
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
                          (box.maxWidth >= 560 && box.maxHeight < 360)) {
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
                      final limit = (height - 150).clamp(0.0, height);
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
    );
  }
}
