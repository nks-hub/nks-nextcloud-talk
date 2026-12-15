import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nextcloudtalk/data/credential_vault.dart';
import 'package:nextcloudtalk/features/chat/media/photo_note_signals.dart';
import 'package:nextcloudtalk/features/push/client_push_coordinator.dart';
import 'package:nextcloudtalk/features/push/client_push_session.dart';
import 'package:nextcloudtalk/network/nextcloud_api.dart';
import 'package:talk_protocol/talk_protocol.dart';

final class _FakeSocket implements ClientPushSocket {
  final _controller = StreamController<String>.broadcast();
  bool closed = false;

  @override
  Stream<String> get frames => _controller.stream;

  @override
  void send(String frame) {}

  @override
  Future<void> close() async {
    closed = true;
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }

  void emit(String frame) {
    if (!_controller.isClosed) {
      _controller.add(frame);
    }
  }
}

final class _Connector implements ClientPushConnector {
  final sockets = <_FakeSocket>[];

  @override
  Future<ClientPushSocket> connect(Uri endpoint) async {
    final socket = _FakeSocket();
    sockets.add(socket);
    // The server accepts once the session has attached its listener; a
    // microtask would race that subscription.
    Timer(const Duration(milliseconds: 1), () => socket.emit('authenticated'));
    return socket;
  }
}

final class _BlockingSocket implements ClientPushSocket {
  final controller = StreamController<String>.broadcast();
  final closeStarted = Completer<void>();
  final releaseClose = Completer<void>();

  @override
  Stream<String> get frames => controller.stream;

  @override
  void send(String frame) {}

  @override
  Future<void> close() async {
    if (!closeStarted.isCompleted) {
      closeStarted.complete();
    }
    await releaseClose.future;
    if (!controller.isClosed) {
      await controller.close();
    }
  }

  void emit(String frame) {
    if (!controller.isClosed) {
      controller.add(frame);
    }
  }
}

final class _TwoAccountConnector implements ClientPushConnector {
  final first = _BlockingSocket();
  final second = _FakeSocket();

  @override
  Future<ClientPushSocket> connect(Uri endpoint) async {
    if (endpoint.path.endsWith('/account-a')) {
      Timer(const Duration(milliseconds: 1), () => first.emit('authenticated'));
      return first;
    }
    Timer(const Duration(milliseconds: 1), () => second.emit('authenticated'));
    return second;
  }
}

final class _SequenceConnector implements ClientPushConnector {
  _SequenceConnector(this._sockets);

  final List<ClientPushSocket> _sockets;
  var connects = 0;

  @override
  Future<ClientPushSocket> connect(Uri endpoint) async {
    final socket = _sockets[connects++];
    Timer(const Duration(milliseconds: 1), () {
      if (socket is _BlockingSocket) {
        socket.emit('authenticated');
      } else if (socket is _FakeSocket) {
        socket.emit('authenticated');
      }
    });
    return socket;
  }
}

ClientPushEndpoints _endpoints({bool notifications = true}) =>
    ClientPushEndpoints(
      websocket: Uri.parse('wss://cloud.example.invalid/push/ws'),
      preAuth: Uri.parse('https://cloud.example.invalid/push/pre_auth'),
      carriesNotifications: notifications,
    );

Future<void> _settle() async {
  for (var i = 0; i < 12; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 2));
  }
}

void main() {
  test('every pushed notification wakes the account up', () async {
    final connector = _Connector();
    final woken = <String>[];
    final coordinator = ClientPushCoordinator(
      resolve: (_, _) async => _endpoints(),
      fetchToken: (_, _, _) async => 'token',
      connector: connector,
      onWakeUp: woken.add,
    );

    coordinator.follow('account-a');
    await _settle();
    // Connecting itself wakes once: anything missed while the socket was down
    // is only caught by syncing.
    expect(woken, <String>['account-a']);

    connector.sockets.single.emit('notify_notification');
    connector.sockets.single.emit('notify_file');
    await _settle();
    expect(woken, <String>['account-a', 'account-a']);

    await coordinator.dispose();
  });

  test('a room settings signal reaches the callback with the account whose '
      'socket carried it', () async {
    final connector = _Connector();
    final received = <String>[];
    final coordinator = ClientPushCoordinator(
      resolve: (_, _) async => _endpoints(),
      fetchToken: (_, _, _) async => 'token',
      connector: connector,
      onWakeUp: (_) {},
      onRoomSettings: (accountId, signal) =>
          received.add('$accountId:${signal.roomToken.value}:${signal.revision}'),
    );

    coordinator.follow('account-a');
    await _settle();
    coordinator.follow('account-b');
    await _settle();
    expect(connector.sockets, hasLength(2));

    connector.sockets[1].emit(
      'owntalk_room_settings {"token":"abc123xy","revision":3}',
    );
    connector.sockets[0].emit(
      'owntalk_room_settings {"token":"zzz999yy","revision":9}',
    );
    connector.sockets[0].emit('owntalk_room_settings garbage');
    await _settle();
    expect(received, <String>['account-b:abc123xy:3', 'account-a:zzz999yy:9']);

    await coordinator.unfollow('account-b');
    connector.sockets[1].emit(
      'owntalk_room_settings {"token":"abc123xy","revision":4}',
    );
    await _settle();
    expect(received, hasLength(2));
    await coordinator.dispose();
  });

  test('photo hints reach only active listeners of the originating account '
      'and room without a wake-up or replay', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final ref = container.read(Provider<Ref>((ref) => ref));
    final received = <String>[];
    ProviderSubscription<PhotoNoteSignals> watch(String account, String token) {
      final subscription = container.listen(
        photoNoteSignalsProvider((accountId: account, roomToken: token)),
        (_, _) {},
      );
      subscription.read().addListener(() => received.add('$account:$token'));
      return subscription;
    }

    final connector = _Connector();
    final woken = <String>[];
    final coordinator = ClientPushCoordinator(
      resolve: (_, _) async => _endpoints(),
      fetchToken: (_, _, _) async => 'token',
      connector: connector,
      onWakeUp: woken.add,
      onPhotoNotes: (account, room) =>
          deliverPhotoNoteSignal(ref, account, room),
    );
    addTearDown(coordinator.dispose);
    coordinator.follow('account-a');
    await _settle();
    coordinator.follow('account-b');
    await _settle();
    expect(woken, ['account-a', 'account-b']);
    woken.clear();

    watch('account-a', 'abc123xy');
    watch('account-b', 'zzz999yy');
    const target = (accountId: 'account-b', roomToken: 'abc123xy');
    const frame = 'owntalk_photo_notes {"token":"abc123xy"}';
    connector.sockets[1].emit(frame);
    await _settle();
    expect(container.exists(photoNoteSignalsProvider(target)), isFalse);
    final active = watch(target.accountId, target.roomToken);
    await _settle();
    expect(received, isEmpty);

    connector.sockets[1].emit(frame);
    await _settle();
    expect(received, ['account-b:abc123xy']);
    final second = watch(target.accountId, target.roomToken);
    active.read().emit();
    expect(received, List.filled(3, 'account-b:abc123xy'));
    expect(woken, isEmpty);

    await coordinator.unfollow('account-b');
    connector.sockets[1].emit(frame);
    connector.sockets[0].emit(frame);
    await _settle();
    expect(received, hasLength(4));
    expect(received.last, 'account-a:abc123xy');

    active.close();
    second.close();
    await container.pump();
    expect(container.exists(photoNoteSignalsProvider(target)), isFalse);
  });

  test('a failing room settings callback does not take the channel down',
      () async {
    final connector = _Connector();
    var calls = 0;
    final woken = <String>[];
    final coordinator = ClientPushCoordinator(
      resolve: (_, _) async => _endpoints(),
      fetchToken: (_, _, _) async => 'token',
      connector: connector,
      onWakeUp: woken.add,
      onRoomSettings: (_, _) {
        calls++;
        throw StateError('no provider');
      },
    );

    coordinator.follow('account-a');
    await _settle();
    connector.sockets.single.emit(
      'owntalk_room_settings {"token":"abc123xy","revision":3}',
    );
    connector.sockets.single.emit('notify_notification');
    await _settle();

    expect(calls, 1);
    expect(connector.sockets, hasLength(1));
    expect(woken, <String>['account-a', 'account-a']);
    await coordinator.dispose();
  });

  test('a server without the live channel is left alone', () async {
    final connector = _Connector();
    final woken = <String>[];
    final coordinator = ClientPushCoordinator(
      resolve: (_, _) async => null,
      fetchToken: (_, _, _) async => 'token',
      connector: connector,
      onWakeUp: woken.add,
    );

    coordinator.follow('account-a');
    await _settle();

    expect(connector.sockets, isEmpty);
    expect(woken, isEmpty);
    await coordinator.dispose();
  });

  test('a capability timeout stays inside the retry loop', () async {
    final connector = _Connector();
    final secondRetryStarted = Completer<void>();
    final blockedRetry = Completer<void>();
    final uncaught = <Object>[];
    var resolves = 0;
    var delays = 0;
    final coordinator = ClientPushCoordinator(
      resolve: (_, _) async {
        resolves++;
        throw const NextcloudApiException(NextcloudApiError.timeout);
      },
      fetchToken: (_, _, _) async => 'token',
      connector: connector,
      onWakeUp: (_) {},
      delay: (_) async {
        delays++;
        if (delays == 2) {
          secondRetryStarted.complete();
          await blockedRetry.future;
        }
      },
    );

    runZonedGuarded(
      () => coordinator.follow('account-a'),
      (error, _) => uncaught.add(error),
    );
    await secondRetryStarted.future.timeout(const Duration(seconds: 1));

    expect(connector.sockets, isEmpty);
    expect(uncaught, isEmpty);
    expect(resolves, 2);
    await coordinator.dispose().timeout(const Duration(seconds: 1));
    await _settle();
    expect(resolves, 2);
    expect(uncaught, isEmpty);
  });

  test('dispose waits for an in-flight capability resolve', () async {
    final resolveStarted = Completer<void>();
    final resolveCancelled = Completer<void>();
    final uncaught = <Object>[];
    final coordinator = ClientPushCoordinator(
      resolve: (_, cancellation) async {
        resolveStarted.complete();
        await cancellation;
        resolveCancelled.complete();
        throw const NextcloudApiException(NextcloudApiError.cancelled);
      },
      fetchToken: (_, _, _) async => 'unused',
      connector: _Connector(),
      onWakeUp: (_) {},
    );

    await runZonedGuarded(() async {
      coordinator.follow('account-a');
      await resolveStarted.future;
      await coordinator.dispose();
    }, (error, stack) => uncaught.add(error));
    await Future<void>.delayed(Duration.zero);

    expect(resolveCancelled.isCompleted, isTrue);
    expect(uncaught, isEmpty);
  });

  test('a temporary credential lock stays inside the retry loop', () async {
    final connector = _Connector();
    final uncaught = <Object>[];
    var resolves = 0;
    final coordinator = ClientPushCoordinator(
      resolve: (_, _) async {
        resolves++;
        if (resolves == 1) {
          throw const CredentialVaultTemporarilyUnavailable();
        }
        return _endpoints();
      },
      fetchToken: (_, _, _) async => 'token',
      connector: connector,
      onWakeUp: (_) {},
      delay: (_) async {},
    );

    runZonedGuarded(
      () => coordinator.follow('account-a'),
      (error, _) => uncaught.add(error),
    );
    await _settle();

    expect(resolves, greaterThanOrEqualTo(2));
    expect(connector.sockets, hasLength(1));
    expect(uncaught, isEmpty);
    await coordinator.dispose();
  });

  test('a dropped socket is reconnected', () async {
    final connector = _Connector();
    final woken = <String>[];
    final coordinator = ClientPushCoordinator(
      resolve: (_, _) async => _endpoints(),
      fetchToken: (_, _, _) async => 'token',
      connector: connector,
      onWakeUp: woken.add,
      delay: (_) async {},
    );

    coordinator.follow('account-a');
    await _settle();
    expect(connector.sockets, hasLength(1));

    await connector.sockets.first.close();
    await _settle();

    expect(
      connector.sockets.length,
      greaterThan(1),
      reason: 'the coordinator has to come back after a drop',
    );
    await coordinator.dispose();
  });

  test('wake reconnects a waiting channel and restarts the backoff', () async {
    final connector = _Connector();
    final delays = <Duration>[];
    var failing = true;
    final coordinator = ClientPushCoordinator(
      resolve: (_, _) async {
        if (failing) {
          throw const ClientPushException(ClientPushFailure.rejected);
        }
        return _endpoints();
      },
      fetchToken: (_, _, _) async => 'token',
      connector: connector,
      onWakeUp: (_) {},
      firstRetry: const Duration(seconds: 2),
      maximumRetry: const Duration(minutes: 5),
      // The first two retries elapse at once, every later one never does.
      delay: (duration) {
        delays.add(duration);
        return delays.length <= 2
            ? Future<void>.value()
            : Completer<void>().future;
      },
    );

    coordinator.follow('account-a');
    await _settle();
    expect(delays, const [
      Duration(seconds: 2),
      Duration(seconds: 4),
      Duration(seconds: 8),
    ]);
    expect(connector.sockets, isEmpty);

    coordinator.wake();
    await _settle();
    expect(delays.last, const Duration(seconds: 2));
    expect(delays, hasLength(4));

    failing = false;
    coordinator.wake();
    await _settle();
    expect(connector.sockets, hasLength(1));

    // Connected: there is no retry wait to end, so nothing reconnects.
    coordinator.wake();
    await _settle();
    expect(connector.sockets, hasLength(1));

    await coordinator.dispose();
    coordinator.wake();
  });

  test('reconnect replaces an open socket at once', () async {
    final connector = _Connector();
    final delays = <Duration>[];
    final woken = <String>[];
    final coordinator = ClientPushCoordinator(
      resolve: (_, _) async => _endpoints(),
      fetchToken: (_, _, _) async => 'token',
      connector: connector,
      onWakeUp: woken.add,
      minimumSessionAge: Duration.zero,
      delay: (duration) {
        delays.add(duration);
        return Completer<void>().future;
      },
    );

    coordinator.follow('account-a');
    await _settle();
    expect(connector.sockets, hasLength(1));

    coordinator.reconnect();
    await _settle();
    expect(connector.sockets, hasLength(2));
    expect(connector.sockets.first.closed, isTrue);
    expect(connector.sockets.last.closed, isFalse);
    expect(delays, isEmpty, reason: 'no retry wait before the new socket');
    expect(woken, <String>['account-a', 'account-a']);

    await coordinator.dispose();
    coordinator.reconnect();
    expect(connector.sockets, hasLength(2));
  });

  test('reconnect keeps a socket that was only just opened', () async {
    final connector = _Connector();
    final woken = <String>[];
    final coordinator = ClientPushCoordinator(
      resolve: (_, _) async => _endpoints(),
      fetchToken: (_, _, _) async => 'token',
      connector: connector,
      onWakeUp: woken.add,
    );

    coordinator.follow('account-a');
    await _settle();
    // A burst of connectivity events right after connecting.
    coordinator.reconnect();
    coordinator.reconnect();
    await _settle();

    expect(connector.sockets, hasLength(1));
    expect(connector.sockets.single.closed, isFalse);
    expect(woken, <String>['account-a']);
    await coordinator.dispose();
  });

  test('reconnect does not wait for the old socket to finish closing', () async {
    final connector = _TwoAccountConnector();
    final coordinator = ClientPushCoordinator(
      resolve: (_, _) async => _endpoints(),
      fetchToken: (_, _, _) async => 'token',
      connector: _SequenceConnector([connector.first, connector.second]),
      onWakeUp: (_) {},
      minimumSessionAge: Duration.zero,
      delay: (_) => Completer<void>().future,
    );

    coordinator.follow('account-a');
    await _settle();
    coordinator.reconnect();
    await _settle();

    // The first socket's close never returns, the second is up regardless.
    expect(connector.first.closeStarted.isCompleted, isTrue);
    expect(connector.first.releaseClose.isCompleted, isFalse);
    expect(connector.second.closed, isFalse);
    await coordinator.dispose();
    connector.first.releaseClose.complete();
  });

  test('resume syncs every followed account and keeps the socket', () async {
    final connector = _Connector();
    final woken = <String>[];
    final coordinator = ClientPushCoordinator(
      resolve: (_, _) async => _endpoints(),
      fetchToken: (_, _, _) async => 'token',
      connector: connector,
      onWakeUp: woken.add,
    );

    coordinator.follow('account-a');
    coordinator.follow('account-b');
    await _settle();
    woken.clear();

    coordinator.resumed();
    await _settle();
    expect(woken, <String>['account-a', 'account-b']);
    expect(connector.sockets, hasLength(2));
    expect(connector.sockets.every((socket) => !socket.closed), isTrue);

    await coordinator.dispose();
  });

  test('a removed account stops holding a socket', () async {
    final connector = _Connector();
    final coordinator = ClientPushCoordinator(
      resolve: (_, _) async => _endpoints(),
      fetchToken: (_, _, _) async => 'token',
      connector: connector,
      onWakeUp: (_) {},
    );

    coordinator.follow('account-a');
    await _settle();
    await coordinator.unfollow('account-a');
    await _settle();

    expect(connector.sockets.first.closed, isTrue);
    await coordinator.dispose();
  });

  test(
    'dispose signals every account before awaiting socket teardown',
    () async {
      final connector = _TwoAccountConnector();
      final woken = <String>[];
      final coordinator = ClientPushCoordinator(
        resolve: (accountId, cancellation) async => ClientPushEndpoints(
          websocket: Uri.parse('wss://cloud.example.invalid/push/$accountId'),
          preAuth: Uri.parse(
            'https://cloud.example.invalid/preauth/$accountId',
          ),
          carriesNotifications: true,
        ),
        fetchToken: (accountId, endpoints, cancellation) async => 'token',
        connector: connector,
        onWakeUp: woken.add,
      );

      coordinator.follow('account-a');
      coordinator.follow('account-b');
      await _settle();
      expect(woken, containsAll(<String>['account-a', 'account-b']));

      final disposal = coordinator.dispose();
      await connector.first.closeStarted.future;
      await Future<void>.delayed(Duration.zero);
      expect(connector.second.closed, isTrue);

      connector.first.releaseClose.complete();
      await disposal;
    },
  );
}
