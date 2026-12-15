import 'dart:async';

import 'package:talk_protocol/talk_protocol.dart';

import 'client_push_session.dart';

// ignore_for_file: prefer_initializing_formals

/// Keeps one Client Push socket per account and turns every notification the
/// server pushes into a wake-up.
///
/// This is Nextcloud's own live channel, so it needs nothing beyond the server
/// the account already talks to, and it reaches every platform the app runs
/// on. It is an accelerator, never the source of truth: a wake-up only tells
/// the caller to sync, and the sync decides what actually changed.
final class ClientPushCoordinator {
  ClientPushCoordinator({
    required Future<ClientPushEndpoints?> Function(
      String accountId,
      Future<void> cancellation,
    )
    resolve,
    required Future<String> Function(
      String accountId,
      ClientPushEndpoints endpoints,
      Future<void> cancellation,
    )
    fetchToken,
    required ClientPushConnector connector,
    required void Function(String accountId) onWakeUp,
    void Function(String accountId, OwnTalkRoomSettingsSignal signal)?
    onRoomSettings,
    void Function(String accountId, ConversationToken roomToken)? onPhotoNotes,
    Duration firstRetry = const Duration(seconds: 2),
    Duration maximumRetry = const Duration(minutes: 5),
    Duration minimumSessionAge = const Duration(seconds: 5),
    Future<void> Function(Duration)? delay,
  }) : _resolve = resolve,
       _fetchToken = fetchToken,
       _connector = connector,
       _onWakeUp = onWakeUp,
       _onRoomSettings = onRoomSettings,
       _onPhotoNotes = onPhotoNotes,
       _firstRetry = firstRetry,
       _maximumRetry = maximumRetry,
       _minimumSessionAge = minimumSessionAge,
       _delay = delay ?? _sleep;

  static Future<void> _sleep(Duration duration) =>
      Future<void>.delayed(duration);

  final Future<ClientPushEndpoints?> Function(
    String accountId,
    Future<void> cancellation,
  )
  _resolve;
  final Future<String> Function(
    String accountId,
    ClientPushEndpoints endpoints,
    Future<void> cancellation,
  )
  _fetchToken;
  final ClientPushConnector _connector;
  final void Function(String accountId) _onWakeUp;
  final void Function(String accountId, OwnTalkRoomSettingsSignal signal)?
  _onRoomSettings;
  final void Function(String accountId, ConversationToken roomToken)?
  _onPhotoNotes;
  final Duration _firstRetry;
  final Duration _maximumRetry;
  final Duration _minimumSessionAge;
  final Future<void> Function(Duration) _delay;

  final Map<String, _AccountChannel> _channels = <String, _AccountChannel>{};

  /// Starts, or keeps, the channel for [accountId].
  void follow(String accountId) {
    if (_channels.containsKey(accountId)) {
      return;
    }
    final channel = _AccountChannel();
    _channels[accountId] = channel;
    // Nobody awaits this future until `stop()`, which may never be called, so
    // anything escaping `_run` would sit on it with no listener and reach the
    // platform handler as a FATAL crash. That is the wrong end for a
    // background accelerator: a channel that failed has already lost nothing
    // but itself, polling still carries the app, and the retry loop inside
    // covers everything it knows about. The same rule the wake-up path
    // follows, for the same reason.
    channel.runner = _run(
      accountId,
      channel,
    ).catchError((Object _, StackTrace _) {});
  }

  /// Drops the channel for [accountId]; a removed account must not keep a
  /// socket open against a server it no longer has credentials for.
  Future<void> unfollow(String accountId) async {
    final channel = _channels.remove(accountId);
    await channel?.stop();
  }

  /// Reconnects every channel that is waiting out a retry delay, starting
  /// again from the first delay. Meant for "the network is back": without it
  /// a dropped socket stays down for up to the maximum delay.
  void wake() {
    for (final channel in _channels.values) {
      channel.wake();
    }
  }

  /// For "the network changed": like [wake], and a channel that holds a
  /// socket drops it and connects again at once. A socket opened over the old
  /// network can be dead without a close frame, and the ping would only
  /// notice after 30 to 60 seconds.
  ///
  /// A socket younger than the minimum session age is kept: connectivity
  /// events arrive in bursts, and it was opened over the network they
  /// announce.
  void reconnect() {
    for (final channel in _channels.values) {
      channel.reconnect(_minimumSessionAge);
    }
  }

  /// For "the app is in front again": ends retry waits and syncs every
  /// followed account, since nothing was listening reliably in between.
  void resumed() {
    wake();
    for (final accountId in _channels.keys.toList(growable: false)) {
      _onWakeUp(accountId);
    }
  }

  Future<void> dispose() async {
    final channels = _channels.values.toList(growable: false);
    _channels.clear();
    await Future.wait(channels.map((channel) => channel.stop()));
  }

  Future<void> _run(String accountId, _AccountChannel channel) async {
    var backoff = _firstRetry;
    while (!channel.stopped) {
      try {
        final endpoints = await _resolve(accountId, channel.cancellation);
        if (endpoints == null || !endpoints.carriesNotifications) {
          // The server offers no live channel. Polling stays in charge, and
          // retrying a capability that will not appear on its own is waste.
          return;
        }
        final token = await _fetchToken(
          accountId,
          endpoints,
          channel.cancellation,
        );
        final session = await ClientPushSession.open(
          connector: _connector,
          endpoints: endpoints,
          preAuthToken: token,
          cancellation: channel.cancellation,
        );
        channel.session = session;
        if (channel.stopped) {
          await session.close();
          return;
        }
        // A reconnect can only have happened because the socket was down, and
        // anything missed while it was down is caught by syncing right away.
        _onWakeUp(accountId);
        backoff = _firstRetry;
        final events = StreamIterator<ClientPushEvent>(session.events);
        final drop = channel.sessionDrop = Completer<void>();
        channel.sessionAge = Stopwatch()..start();
        // Bound to this session's account, so a signal can only ever reach a
        // room of the account whose socket carried it.
        StreamSubscription<T> listenForHints<T>(
          Stream<T> hints,
          void Function(String, T)? deliver,
        ) => hints.listen((signal) {
          if (channel.stopped || drop.isCompleted) return;
          try {
            deliver?.call(accountId, signal);
          } on Object {
            // A hint that could not be applied is not worth the channel.
          }
        });

        final settings = listenForHints(
          session.roomSettingsSignals,
          _onRoomSettings,
        );
        final photoNotes = listenForHints(
          session.photoNotesSignals,
          _onPhotoNotes,
        );
        try {
          while (!channel.stopped) {
            final hasEvent = await Future.any<bool>([
              events.moveNext(),
              channel.cancellation.then((_) => false),
              drop.future.then((_) => false),
            ]);
            if (!hasEvent || channel.stopped) {
              break;
            }
            if (events.current == ClientPushEvent.notification) {
              _onWakeUp(accountId);
            }
          }
        } finally {
          channel.sessionDrop = null;
          await settings.cancel();
          await photoNotes.cancel();
          await events.cancel();
          if (drop.isCompleted) {
            channel.session = null;
            // Not awaited: a close handshake with a peer that is gone can
            // take seconds, and the new socket should not wait for it.
            unawaited(session.close().catchError((Object _) {}));
          }
        }
      } on Object {
        // Transport, token and temporary local-credential failures all become
        // recoverable when the device or network state changes.
      }
      channel.session = null;
      if (channel.stopped) {
        return;
      }
      if (channel.reconnectNow) {
        channel.reconnectNow = false;
        backoff = _firstRetry;
        continue;
      }
      final woken = channel.retryWake = Completer<void>();
      await Future.any<void>([
        _delay(backoff),
        channel.cancellation,
        woken.future,
      ]);
      channel.retryWake = null;
      if (channel.stopped) {
        return;
      }
      final doubled = backoff * 2;
      backoff = woken.isCompleted
          ? _firstRetry
          : (doubled > _maximumRetry ? _maximumRetry : doubled);
    }
  }
}

final class _AccountChannel {
  final _cancellation = Completer<void>();
  Future<void>? runner;
  ClientPushSession? session;

  /// Set only while the channel waits before its next connection attempt.
  Completer<void>? retryWake;

  void wake() {
    final waiting = retryWake;
    if (waiting != null && !waiting.isCompleted) {
      waiting.complete();
    }
  }

  /// Set only while a session is open; completing it drops that session.
  Completer<void>? sessionDrop;

  /// One connection attempt without the retry wait, granted by [reconnect].
  bool reconnectNow = false;

  /// Running since the open session was established.
  Stopwatch? sessionAge;

  void reconnect(Duration minimumSessionAge) {
    wake();
    final drop = sessionDrop;
    final age = sessionAge;
    if (drop != null &&
        !drop.isCompleted &&
        age != null &&
        age.elapsed >= minimumSessionAge) {
      reconnectNow = true;
      drop.complete();
    }
  }

  bool get stopped => _cancellation.isCompleted;
  Future<void> get cancellation => _cancellation.future;

  Future<void> stop() async {
    if (!_cancellation.isCompleted) {
      _cancellation.complete();
    }
    final open = session;
    session = null;
    await open?.close();
    await runner;
  }
}
