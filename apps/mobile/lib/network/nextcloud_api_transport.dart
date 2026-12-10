part of 'nextcloud_api.dart';

const _statusMaximumBytes = 64 * 1024;
const _loginMaximumBytes = 128 * 1024;
const _capabilitiesMaximumBytes = 2 * 1024 * 1024;
const _conversationMaximumBytes = 16 * 1024 * 1024;
const _recipientSearchMaximumBytes = 1 * 1024 * 1024;
const _messageSearchMaximumBytes = 1 * 1024 * 1024;
const _messageSearchAllowedStatusCodes = {200, 400, 401, 404, 429, 503};
const _createConversationMaximumBytes = 1 * 1024 * 1024;
const _avatarMaximumBytes = 2 * 1024 * 1024;
const _webPushMaximumBytes = 64 * 1024;
const _appPasswordMaximumBytes = 64 * 1024;
const _participantsMaximumBytes = 2 * 1024 * 1024;
const _mentionsMaximumBytes = 1 * 1024 * 1024;
const _mentionsAllowedStatusCodes = {200, 401, 404, 429, 503};
final Set<int> _richChatAllowedStatusCodes = Set.unmodifiable({
  200,
  201,
  202,
  ...Iterable<int>.generate(200, (index) => 400 + index),
});

const _chatGetAllowedStatusCodes = {200, 304, 401, 404, 412, 429, 503};
const _sharedItemsAllowedStatusCodes = {200, 401, 404, 412, 429, 503};
const _signalingSettingsAllowedStatusCodes = {200, 401, 404, 500, 503};
const _participantsAllowedStatusCodes = {200, 401, 403, 404, 429, 503};
const _participantModerationAllowedStatusCodes = {
  200,
  400,
  401,
  403,
  404,
  429,
  503,
};
const _roomSettingsMaximumBytes = 2 * 1024 * 1024;
const _roomDetailUpdateAllowedStatusCodes = {200, 401, 403, 404, 429, 503};
const _roomSettingsMutationAllowedStatusCodes = {200, 401, 404, 429, 503};
const _roomSensitivityAllowedStatusCodes = {200, 400, 401, 404, 429, 503};
const _callNotificationAllowedStatusCodes = {200, 400, 401, 404, 429, 503};
const _clearHistoryAllowedStatusCodes = {200, 202, 401, 403, 404, 429, 503};

/// Shared by leaving and deleting a conversation: both answer `400` for a
/// refusal the caller has to explain and `403` when the participant lacks
/// the required role.
const _roomRemovalAllowedStatusCodes = {200, 400, 401, 403, 404, 429, 503};

/// Shared by moderator-only room administration endpoints.
const _roomAdministrationAllowedStatusCodes = {
  200,
  201,
  400,
  401,
  403,
  404,
  429,
  503,
};
const _sipAdministrationAllowedStatusCodes = {
  ..._roomAdministrationAllowedStatusCodes,
  412,
};
const _banAllowedStatusCodes = {200, 400, 401, 403, 404, 429, 503};
const _chatReadAllowedStatusCodes = {200, 401, 404, 429, 503};
const _discardedBodyLimitBytes = 64 * 1024;
const _discardedBodyTimeout = Duration(seconds: 5);

final Set<int> _chatSendAllowedStatusCodes = Set.unmodifiable({
  200,
  201,
  ...Iterable<int>.generate(200, (index) => 400 + index),
});

abstract class _HttpNextcloudApiBase {
  _HttpNextcloudApiBase({
    http.Client? client,
    this.originPolicy = ServerOriginPolicy.production,
    this.requestTimeout = const Duration(seconds: 20),
    this.capabilityCacheTtl = const Duration(minutes: 5),
    DateTime Function()? clock,
  }) : _client = client ?? http.Client(),
       _clock = clock ?? DateTime.now;

  final http.Client _client;
  final ServerOriginPolicy originPolicy;
  final Duration requestTimeout;
  final Duration capabilityCacheTtl;
  final DateTime Function() _clock;

  /// In-memory only: a capability snapshot is server truth that must never
  /// outlive the process that verified the credentials behind it, and the part
  /// the app needs across restarts is already persisted as Talk features in
  /// `chat_capabilities`.
  ///
  /// Keyed by server plus login name so two accounts — or the same login on two
  /// servers — can never read each other's snapshot. Each entry also carries a
  /// fingerprint of the Authorization header, so a rotated app password misses
  /// the cache instead of reusing the snapshot of the revoked session.
  final Map<String, _CachedCapabilities> _capabilityCache = {};
  late final _AccountCookieStore _accountCookies = _AccountCookieStore(_clock);
  final Map<AccountId, Future<void>> _accountSessionTails = {};
  final Map<AccountId, int> _accountSessionGenerations = {};
  final Map<AccountId, ActiveRoomSessionLease> _activeRoomSessions = {};

  /// The room the live lease was activated for, and how many holders share it.
  ///
  /// Activating is exclusive — a second activation deactivates whatever the
  /// account held — so re-activating the SAME room is pure churn, and churn is
  /// what broke calls: a rebuild of the provider that owns the lease sent
  /// DELETE, POST, DELETE inside one second, the signalling pull that followed
  /// was answered 409, and 409 terminates the lane for good. A session belongs
  /// to the room, not to whichever holder happens to ask first, so holders are
  /// counted and only the last one releases it.
  final Map<AccountId, ActiveRoomSessionSuccess> _activeRoomSessionRooms = {};
  final Map<AccountId, int> _activeRoomSessionHolders = {};
  final Set<AccountId> _suspendedAccountSessions = {};
  bool _closed = false;

  Future<T> _serializeAccountSession<T>(
    AccountId accountId,
    Future<T> Function() operation,
  ) {
    final previous = _accountSessionTails[accountId] ?? Future<void>.value();
    final completer = Completer<T>();
    final next = previous.catchError((_) {}).then((_) async {
      try {
        completer.complete(await operation());
      } on Object catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    late final Future<void> stored;
    stored = next.whenComplete(() {
      if (identical(_accountSessionTails[accountId], stored)) {
        _accountSessionTails.remove(accountId);
      }
    });
    _accountSessionTails[accountId] = stored;
    return completer.future;
  }

  ActiveRoomSessionLease _newRoomSessionLease(
    ActiveRoomSessionRequest request,
  ) {
    final generation = (_accountSessionGenerations[request.accountId] ?? 0) + 1;
    _accountSessionGenerations[request.accountId] = generation;
    final lease = ActiveRoomSessionLease._(
      accountId: request.accountId,
      server: request.server,
      roomToken: request.roomToken,
      generation: generation,
    );
    _activeRoomSessions[request.accountId] = lease;
    return lease;
  }

  bool _ownsRoomSession(ActiveRoomSessionLease lease) =>
      identical(_activeRoomSessions[lease.accountId], lease);

  bool _roomSessionBlocked(AccountId accountId) =>
      _closed || _suspendedAccountSessions.contains(accountId);

  /// Any authenticated request answered with 401 means the session behind those
  /// credentials no longer holds the authority the snapshot was read under, so
  /// the snapshot is dropped before the caller can gate a feature on it. Basic
  /// auth can be byte-identical on multiple servers, so the fingerprint alone
  /// is never an invalidation scope.
  /// The origin refused everything the last time capabilities were read, and
  /// the pause has not run out. Every request is held back, not just the path
  /// that happened to discover it: a blocked IP blocks the whole server, and
  /// rediscovering that once per endpoint is what made this expensive.
  bool _serverRateLimited(Uri requestUri) {
    final now = _clock();
    return _capabilityCache.values.any(
      (entry) =>
          entry.rateLimited &&
          now.isBefore(entry.expiresAt) &&
          entry.server.hasSameOrigin(requestUri) &&
          _requestIsWithinServer(entry.server, requestUri),
    );
  }

  void _invalidateCapabilitiesForRequest(
    String? authorization,
    Uri requestUri,
  ) {
    if (authorization == null) {
      return;
    }
    final fingerprint = _credentialFingerprint(authorization);
    final matchingKeys = _capabilityCache.entries
        .where(
          (entry) =>
              entry.value.credentialFingerprint == fingerprint &&
              entry.value.server.hasSameOrigin(requestUri) &&
              _requestIsWithinServer(entry.value.server, requestUri),
        )
        .toList(growable: false);
    if (matchingKeys.isEmpty) {
      return;
    }
    final mostSpecificPathLength = matchingKeys.fold<int>(
      0,
      (length, entry) => entry.value.server.basePath.length > length
          ? entry.value.server.basePath.length
          : length,
    );
    for (final entry in matchingKeys) {
      if (entry.value.server.basePath.length == mostSpecificPathLength) {
        _capabilityCache.remove(entry.key);
      }
    }
  }

  Future<_JsonPayload> _sendJson(
    http.Request request, {
    required Set<int> allowedStatusCodes,
    required int maximumBytes,
    Set<int>? parseBodyForStatusCodes,
    Duration? oneShotTransportLimit,
    AccountId? sessionAccountId,
    ServerBase? sessionServer,
  }) async {
    final payload = await _sendBody(
      request,
      allowedStatusCodes: allowedStatusCodes,
      maximumBytes: maximumBytes,
      readBodyForStatusCodes: parseBodyForStatusCodes,
      oneShotTransportLimit: oneShotTransportLimit,
      sessionAccountId: sessionAccountId,
      sessionServer: sessionServer,
    );
    final shouldParse =
        parseBodyForStatusCodes?.contains(payload.statusCode) ?? true;
    if (!shouldParse) {
      return _JsonPayload(
        statusCode: payload.statusCode,
        json: null,
        headers: payload.headers,
      );
    }
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(payload.body));
    } on FormatException {
      throw const NextcloudApiException(NextcloudApiError.invalidJson);
    }
    return _JsonPayload(
      statusCode: payload.statusCode,
      json: json,
      headers: payload.headers,
    );
  }

  http.Request _authenticatedOcsRequest(
    String method,
    Uri uri, {
    required String loginName,
    required String appPassword,
    Future<void>? abortTrigger,
  }) {
    return _request(method, uri, abortTrigger)
      ..headers.addAll({
        'Accept': 'application/json',
        'OCS-APIRequest': 'true',
        'Authorization': _basicAuthorization(loginName, appPassword),
      });
  }

  Uri _webPushUri(ServerBase server, [String? suffix]) {
    final basePath = server.basePath;
    final tail = suffix == null ? '' : '/$suffix';
    return server.uri.replace(
      path: '$basePath/ocs/v2.php/apps/notifications/api/v2/webpush$tail',
      queryParameters: const {'format': 'json'},
    );
  }

  Uri _appPasswordUri(ServerBase server) {
    return server.uri.replace(
      path: '${server.basePath}/ocs/v2.php/core/apppassword',
      queryParameters: const {'format': 'json'},
    );
  }

  Uri _oneTimeAppPasswordUri(ServerBase server) {
    return server.uri.replace(
      path: '${server.basePath}/ocs/v2.php/core/getapppassword-onetime',
      queryParameters: const {'format': 'json'},
    );
  }

  Object? _webPushOcsData(
    _JsonPayload payload, {
    required Set<int> expectedStatusCodes,
  }) {
    final root = payload.json;
    if (root is! Map<String, Object?>) {
      throw const NextcloudApiException(
        NextcloudApiError.invalidWebPushResponse,
      );
    }
    final ocs = root['ocs'];
    if (ocs is! Map<String, Object?>) {
      throw const NextcloudApiException(
        NextcloudApiError.invalidWebPushResponse,
      );
    }
    final meta = ocs['meta'];
    if (meta is! Map<String, Object?> ||
        meta['status'] != 'ok' ||
        meta['statuscode'] is! int ||
        !expectedStatusCodes.contains(meta['statuscode'])) {
      throw const NextcloudApiException(
        NextcloudApiError.invalidWebPushResponse,
      );
    }
    return ocs['data'];
  }

  /// Sends a request and reads its body. Typed as [http.BaseRequest] rather
  /// than [http.Request] so a multipart upload — the conversation avatar — can
  /// use the same status-code, size and timeout handling as everything else.
  Future<_BodyPayload> _sendBody(
    http.BaseRequest request, {
    required Set<int> allowedStatusCodes,
    required int maximumBytes,
    Set<int>? readBodyForStatusCodes,
    Duration? timeout,
    Duration? oneShotTransportLimit,
    AccountId? sessionAccountId,
    ServerBase? sessionServer,
    bool allowAfterClose = false,
    ActiveRoomSessionLease? cleanupCookieLease,
  }) async {
    final sessionGeneration = sessionAccountId == null
        ? null
        : _accountSessionGenerations[sessionAccountId] ?? 0;
    if (!allowAfterClose &&
        (_closed ||
            (sessionAccountId != null &&
                _roomSessionBlocked(sessionAccountId)))) {
      throw const NextcloudApiException(NextcloudApiError.cancelled);
    }
    if (_serverRateLimited(request.url)) {
      throw const NextcloudApiException(
        NextcloudApiError.unexpectedStatus,
        statusCode: 429,
      );
    }
    if (sessionAccountId != null && sessionServer != null) {
      _accountCookies.apply(request, sessionAccountId, sessionServer);
    }
    request
      ..followRedirects = false
      ..maxRedirects = 0;
    final effectiveTimeout = oneShotTransportLimit ?? timeout ?? requestTimeout;
    final budget = oneShotTransportLimit == null
        ? null
        : (Stopwatch()..start());
    try {
      // `Future.timeout` gives up waiting; it does not cancel what it waited
      // for. The send keeps running, and once this side has stopped listening
      // a late failure on it has nowhere to go but the zone — a FATAL crash
      // for a request already reported as a timeout. So it keeps a listener
      // of its own, which also drains a response that arrives too late
      // instead of leaving its socket held open.
      var abandoned = false;
      final sending = _client.send(request);
      unawaited(
        sending.then((late) {
          if (abandoned) {
            unawaited(_discardBody(late, effectiveTimeout));
          }
        }, onError: (Object _, StackTrace _) {}),
      );
      final response = await sending.timeout(
        effectiveTimeout,
        onTimeout: () {
          abandoned = true;
          throw TimeoutException('Nextcloud request timed out');
        },
      );
      bool sessionInvalidated() =>
          !allowAfterClose &&
          ((_closed) ||
              (sessionAccountId != null &&
                  (_roomSessionBlocked(sessionAccountId) ||
                      (_accountSessionGenerations[sessionAccountId] ?? 0) !=
                          sessionGeneration)));
      if (sessionInvalidated()) {
        if (cleanupCookieLease != null &&
            sessionServer != null &&
            _ownsRoomSession(cleanupCookieLease)) {
          _accountCookies.capture(
            response.headers,
            cleanupCookieLease.accountId,
            sessionServer,
            request.url,
          );
        }
        // The invalidated request must not hold its account cleanup tail.
        await _discardBody(response, effectiveTimeout);
        throw const NextcloudApiException(NextcloudApiError.cancelled);
      }
      if (!_closed && sessionAccountId != null && sessionServer != null) {
        _accountCookies.capture(
          response.headers,
          sessionAccountId,
          sessionServer,
          request.url,
        );
      }
      if (response.statusCode == 401) {
        if (sessionAccountId != null) {
          _accountCookies.clear(sessionAccountId);
        }
        _invalidateCapabilitiesForRequest(
          request.headers['Authorization'],
          request.url,
        );
      }
      if (!allowedStatusCodes.contains(response.statusCode)) {
        await _discardBody(response, effectiveTimeout);
        throw NextcloudApiException(
          NextcloudApiError.unexpectedStatus,
          statusCode: response.statusCode,
          retryAfter: _retryAfterDelay(response.headers['retry-after']),
        );
      }
      final shouldRead =
          readBodyForStatusCodes?.contains(response.statusCode) ?? true;
      if (!shouldRead) {
        await _discardBody(response, effectiveTimeout);
        if (sessionInvalidated()) {
          throw const NextcloudApiException(NextcloudApiError.cancelled);
        }
        return _BodyPayload(
          statusCode: response.statusCode,
          body: Uint8List(0),
          headers: response.headers,
        );
      }
      final contentLength = response.contentLength;
      if (contentLength != null && contentLength > maximumBytes) {
        await _discardBody(response, effectiveTimeout);
        throw const NextcloudApiException(NextcloudApiError.responseTooLarge);
      }
      final bytes = BytesBuilder(copy: false);
      var length = 0;
      final body = budget == null
          ? response.stream.timeout(effectiveTimeout)
          : _bodyUntil(
              response.stream,
              () => effectiveTimeout - budget.elapsed,
            );
      await for (final chunk in body) {
        length += chunk.length;
        if (length > maximumBytes) {
          throw const NextcloudApiException(NextcloudApiError.responseTooLarge);
        }
        bytes.add(chunk);
      }
      if (sessionInvalidated()) {
        throw const NextcloudApiException(NextcloudApiError.cancelled);
      }
      return _BodyPayload(
        statusCode: response.statusCode,
        body: bytes.takeBytes(),
        headers: response.headers,
      );
    } on http.RequestAbortedException {
      throw const NextcloudApiException(NextcloudApiError.cancelled);
    } on TimeoutException {
      throw const NextcloudApiException(NextcloudApiError.timeout);
    } on http.ClientException {
      throw const NextcloudApiException(NextcloudApiError.network);
    } on OSError {
      // Native connection setup can fail before IOClient wraps the socket error.
      throw const NextcloudApiException(NextcloudApiError.network);
    } on TlsException {
      // IOClient wraps only socket and HTTP errors, so a dropped or refused TLS
      // handshake would otherwise reach callers as a raw exception and, from the
      // fire-and-forget ones, the zone as a fatal crash.
      throw const NextcloudApiException(NextcloudApiError.network);
    }
  }

  /// Reads a body nobody wants to its end, so the connection can be reused,
  /// and drops the connection instead when the body is long or slow. The
  /// verdict on such a response is already known from its status line, and a
  /// peer that never finishes the body must not be able to withhold it.
  Future<void> _discardBody(
    http.StreamedResponse response,
    Duration timeout,
  ) async {
    final finished = Completer<void>();
    void finish([Object? _, StackTrace? _]) {
      if (!finished.isCompleted) finished.complete();
    }

    var length = 0;
    final subscription = response.stream.listen(
      (chunk) {
        length += chunk.length;
        if (length > _discardedBodyLimitBytes) finish();
      },
      onError: finish,
      onDone: finish,
      cancelOnError: true,
    );
    await finished.future.timeout(
      timeout < _discardedBodyTimeout ? timeout : _discardedBodyTimeout,
      onTimeout: finish,
    );
    unawaited(subscription.cancel().catchError((Object _, StackTrace _) {}));
  }

  Future<void> clearAccountSession(String accountId) {
    final parsed = AccountId.parse(accountId);
    return _serializeAccountSession(parsed, () async {
      _activeRoomSessions.remove(parsed);
      _accountSessionGenerations[parsed] =
          (_accountSessionGenerations[parsed] ?? 0) + 1;
      _accountCookies.clear(parsed);
    });
  }

  AccountId _suspendAccountSession(String accountId) {
    final parsed = AccountId.parse(accountId);
    _suspendedAccountSessions.add(parsed);
    _accountSessionGenerations[parsed] =
        (_accountSessionGenerations[parsed] ?? 0) + 1;
    return parsed;
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    final accounts = <AccountId>{
      ..._accountSessionTails.keys,
      ..._activeRoomSessions.keys,
    };
    _suspendedAccountSessions.addAll(accounts);
    for (final accountId in accounts) {
      _accountSessionGenerations[accountId] =
          (_accountSessionGenerations[accountId] ?? 0) + 1;
    }
    await Future.wait<void>(_accountSessionTails.values.toList());
    _accountCookies.clearAll();
    _activeRoomSessions.clear();
    _client.close();
  }

  Duration _chatRequestTimeout(int serverTimeoutSeconds) {
    if (serverTimeoutSeconds == 0) {
      return requestTimeout;
    }
    final longPollTimeout = Duration(seconds: serverTimeoutSeconds + 15);
    return requestTimeout > longPollTimeout ? requestTimeout : longPollTimeout;
  }
}

/// `Retry-After` in its delta-seconds form, clamped to a wait a foreground app
/// can plausibly sit out. The HTTP-date form is not read: no Nextcloud route
/// sends it, and a pause the app invents is better than one derived from a
/// clock the device may not share.
Duration? _retryAfterDelay(String? value) {
  final seconds = int.tryParse(value?.trim() ?? '');
  if (seconds == null || seconds <= 0) {
    return null;
  }
  return Duration(seconds: seconds > 600 ? 600 : seconds);
}

bool? _optionalBooleanHeader(String? value) {
  return switch (value?.trim()) {
    '0' => false,
    '1' => true,
    _ => null,
  };
}

final class _BodyPayload {
  const _BodyPayload({
    required this.statusCode,
    required this.body,
    required this.headers,
  });

  final int statusCode;
  final Uint8List body;
  final Map<String, String> headers;
}

final class _JsonPayload {
  const _JsonPayload({
    required this.statusCode,
    required this.json,
    required this.headers,
  });

  final int statusCode;
  final Object? json;
  final Map<String, String> headers;
}

String _basicAuthorization(String loginName, String appPassword) {
  final bytes = Uint8List.fromList(utf8.encode('$loginName:$appPassword'));
  return 'Basic ${base64Encode(bytes)}';
}

/// Digest of the Authorization header, so credential rotation can be detected
/// without the cache ever retaining the header, the login name or the password.
String _credentialFingerprint(String authorization) =>
    sha256.convert(utf8.encode(authorization)).toString();

final class _CachedCapabilities {
  _CachedCapabilities({
    required this.server,
    required this.credentialFingerprint,
    required this.snapshot,
    required this.expiresAt,
    this.rateLimited = false,
  });

  final ServerBase server;
  final String credentialFingerprint;
  final Future<CapabilitySnapshot> snapshot;
  final DateTime expiresAt;

  /// Whether [snapshot] has arrived. Until then reading it waits on the
  /// network like the request that is fetching it.
  bool settled = false;

  /// This entry is a `429`, not a snapshot. Capabilities carry no per-endpoint
  /// rate limit of their own, so a `429` there can only mean the whole origin
  /// is being refused — which makes it the one honest signal for holding every
  /// other request back too.
  final bool rateLimited;
}

bool _requestIsWithinServer(ServerBase server, Uri requestUri) {
  final basePath = server.basePath;
  return basePath.isEmpty ||
      requestUri.path == basePath ||
      requestUri.path.startsWith('$basePath/');
}

bool _isAllowedAvatarUri(ServerBase server, Uri avatarUri) {
  if (!server.hasSameOrigin(avatarUri) ||
      avatarUri.userInfo.isNotEmpty ||
      avatarUri.fragment.isNotEmpty) {
    return false;
  }
  final base = server.uri.pathSegments;
  final actual = avatarUri.pathSegments;
  final talkPrefix = <String>[
    ...base,
    'ocs',
    'v2.php',
    'apps',
    'spreed',
    'api',
    'v1',
    'room',
  ];
  if (_startsWithSegments(actual, talkPrefix)) {
    final suffix = actual.sublist(talkPrefix.length);
    final validSuffix =
        suffix.length >= 2 &&
        suffix[0].isNotEmpty &&
        suffix[1] == 'avatar' &&
        (suffix.length == 2 || (suffix.length == 3 && suffix[2] == 'dark'));
    return validSuffix &&
        avatarUri.queryParameters.keys.every((key) => key == 'avatarVersion');
  }

  final userPrefix = <String>[...base, 'index.php', 'avatar'];
  if (_startsWithSegments(actual, userPrefix)) {
    final suffix = actual.sublist(userPrefix.length);
    return avatarUri.query.isEmpty &&
        suffix.length >= 2 &&
        suffix[0].isNotEmpty &&
        suffix[1] == '64' &&
        (suffix.length == 2 || (suffix.length == 3 && suffix[2] == 'dark'));
  }
  return false;
}

bool _startsWithSegments(List<String> actual, List<String> prefix) {
  if (actual.length < prefix.length) {
    return false;
  }
  for (var index = 0; index < prefix.length; index++) {
    if (actual[index] != prefix[index]) {
      return false;
    }
  }
  return true;
}

Stream<List<int>> _bodyUntil(
  Stream<List<int>> stream,
  Duration Function() remaining,
) async* {
  final iterator = StreamIterator(stream);
  try {
    while (await iterator.moveNext().timeout(remaining())) {
      yield iterator.current;
    }
  } finally {
    unawaited(iterator.cancel().catchError((Object _) {}));
  }
}

http.Request _request(String method, Uri uri, Future<void>? abortTrigger) {
  return abortTrigger == null
      ? http.Request(method, uri)
      : http.AbortableRequest(method, uri, abortTrigger: abortTrigger);
}

String _richChatHttpMethod(RichChatHttpMethod method) => switch (method) {
  RichChatHttpMethod.get => 'GET',
  RichChatHttpMethod.post => 'POST',
  RichChatHttpMethod.put => 'PUT',
  RichChatHttpMethod.delete => 'DELETE',
};
