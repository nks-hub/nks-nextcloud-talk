part of 'photo_notes.dart';

typedef _PhotoKey = ({String account, PhotoNoteTarget photo, String? version});

final _discussion = ChangeNotifierProvider.autoDispose
    .family<_PhotoDiscussion, _PhotoKey>((ref, key) {
      final signals = ref.watch(
        photoNoteSignalsProvider((
          accountId: key.account,
          roomToken: key.photo.room,
        )),
      );
      final feed = _PhotoDiscussion(
        ref.watch(ownTalkExtensionsServiceProvider),
        key,
      );
      signals.addListener(feed.wake);
      ref.onDispose(() => signals.removeListener(feed.wake));
      return feed;
    });

/// One stream of snapshots per open photo. The viewer has no original ETag.
/// The editor always supplies one, including on every retry.
///
/// It runs for as long as the app is in front, with or without input: a
/// discussion can be followed without touching anything.
class _PhotoDiscussion extends ChangeNotifier with WidgetsBindingObserver {
  _PhotoDiscussion(this._service, this._key) {
    WidgetsBinding.instance.addObserver(this);
    refresh();
  }

  final OwnTalkExtensionsService _service;
  final _PhotoKey _key;
  List<_Pin>? pins;
  bool canEdit = false;
  int? error;
  bool unavailable = false;
  bool _covered = false;
  bool _reading = false, _writing = false, _again = false, _disposed = false;
  int _revision = 0, _failures = 0;
  Timer? _timer;
  DateTime? _retryAt;

  bool get stopped => error == 404 || error == 409;
  bool get _visible =>
      !_covered && isWindowActive(WidgetsBinding.instance.lifecycleState);

  /// Pauses the viewer's feed while the editor on top of it follows the photo.
  set covered(bool value) {
    if (_disposed || _covered == value) return;
    _covered = value;
    value ? _timer?.cancel() : refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    isWindowActive(state) ? refresh() : _timer?.cancel();
  }

  // A chat announcement, its edit and notify_push can describe one change.
  void wake() {
    if (!_visible || _disposed || stopped) return;
    if (_reading || _writing) {
      _again = true;
      return;
    }
    _schedule(const Duration(milliseconds: 150));
  }

  void _schedule([Duration? delay]) {
    if (_disposed || stopped || !_visible || _writing || _reading) return;
    _timer?.cancel();
    final minimum = _retryAt?.difference(DateTime.now()) ?? Duration.zero;
    final interval =
        delay ??
        (_again
            ? const Duration(milliseconds: 150)
            : _failures > 0
            ? Duration(seconds: 2 << _failures)
            : Duration(seconds: _key.version == null ? 10 : 4));
    _again = false;
    _timer = Timer(minimum > interval ? minimum : interval, refresh);
  }

  void refresh() {
    if (!_visible || _disposed || stopped) return;
    if (_reading || _writing) {
      _again = true;
      return;
    }
    if (_retryAt?.isAfter(DateTime.now()) == true) {
      _schedule(Duration.zero);
      return;
    }
    _timer?.cancel();
    unawaited(_read());
  }

  Future<void> _read() async {
    _reading = true;
    final revision = _revision;
    try {
      final response = await _request();
      if (!_disposed && revision == _revision) _accept(response);
    } on Object catch (e) {
      if (!_disposed && revision == _revision) _failed(e);
    } finally {
      _reading = false;
      _schedule();
    }
  }

  Future<void> post(String? parent, Map<String, Object> values) async {
    if (_disposed || _writing || !canEdit || _key.version == null) {
      throw StateError('Photo notes are not writable');
    }
    await _overtake(parent: parent, values: values);
  }

  /// Completes with a snapshot the server took after this call.
  Future<void> reread() => _overtake();

  Future<void> _overtake({String? parent, Map<String, Object>? values}) async {
    // Let a write overtake a slow GET. Its response must never undo the POST.
    _revision++;
    _writing = true;
    _timer?.cancel();
    try {
      final response = await _request(parent: parent, values: values);
      if (!_disposed) _accept(response);
    } on Object catch (e) {
      if (!_disposed) _failed(e, writing: true);
      rethrow;
    } finally {
      _writing = false;
      _schedule();
    }
  }

  Future<Map<String, dynamic>> _request({
    String? parent,
    Map<String, Object>? values,
  }) {
    final target = _key.photo, version = _key.version;
    return _service.featureRequest(
      accountId: _key.account,
      feature: _feature,
      path: [
        'room',
        target.room,
        'photo',
        '${target.message}',
        '${target.file}',
        'notes',
        if (parent != null) ...[parent, 'replies'],
      ],
      method: values == null ? 'GET' : 'POST',
      query: values == null && version != null ? {'version': version} : null,
      values: values == null ? null : {...values, 'version': version},
    );
  }

  void _accept(Map<String, dynamic> response) {
    if (_key.version != null && response['version'] != _key.version) {
      throw const OwnTalkExtensionsException(
        OwnTalkExtensionsError.invalidResponse,
        statusCode: 409,
      );
    }
    final next = [
      for (final p in response['notes'] as List) _Pin.fromJson(p as Map),
    ];
    final editable = response['canEdit'] as bool;
    _failures = 0;
    _retryAt = null;
    if (error == null && editable == canEdit && listEquals(pins, next)) return;
    pins = next;
    canEdit = editable;
    error = null;
    notifyListeners();
  }

  void _failed(Object e, {bool writing = false}) {
    final failure = e is OwnTalkExtensionsException ? e : null;
    final status = failure?.statusCode;
    unavailable = switch (failure?.code) {
      OwnTalkExtensionsError.accountMissing ||
      OwnTalkExtensionsError.credentialMissing ||
      OwnTalkExtensionsError.reauthenticationRequired ||
      OwnTalkExtensionsError.unavailable => true,
      _ => false,
    };
    if (unavailable || status == 401 || status == 404 || status == 409) {
      error = status == 409 ? 409 : 404;
      pins = null;
      canEdit = false;
    } else {
      if (failure?.retryAfter case final delay?) {
        _retryAt = DateTime.now().add(delay);
      }
      // The server also answers 403 when Talk is slow to confirm the caller's
      // role. It is not a lost photo, so what is shown stays; a refused write
      // asks at once whether the conversation became read-only.
      if (writing && status == 403) _again = true;
      // Keep send errors on the draft until the user edits or retries it.
      if (writing) return;
      if (_failures < 4) _failures++;
      error = status ?? 0;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
