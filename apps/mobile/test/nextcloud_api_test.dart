import 'dart:async';
import 'dart:convert';
import 'dart:io' show HandshakeException;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nextcloudtalk/network/nextcloud_api.dart';
import 'package:talk_protocol/talk_protocol.dart';

import 'test_support.dart';

void main() {
  final server = ServerBase.parse('https://cloud.example.invalid');

  test('uses bounded no-redirect requests for server status', () async {
    late http.Request observed;
    final api = HttpNextcloudApi(
      client: MockClient((request) async {
        observed = request;
        return http.Response(jsonEncode(readyStatusJson()), 200);
      }),
    );
    addTearDown(api.close);

    final status = await api.getServerStatus(server);

    expect(status.isReady, isTrue);
    expect(observed.method, 'GET');
    expect(observed.url, server.statusUri);
    expect(observed.followRedirects, isFalse);
    expect(observed.maxRedirects, 0);
  });

  test('reports a dropped TLS handshake as a network failure', () async {
    final api = HttpNextcloudApi(
      client: MockClient(
        (_) => throw const HandshakeException(
          'Connection terminated during handshake',
        ),
      ),
    );
    addTearDown(api.close);

    await expectLater(
      api.getServerStatus(server),
      throwsA(
        isA<NextcloudApiException>().having(
          (error) => error.code,
          'code',
          NextcloudApiError.network,
        ),
      ),
    );
  });

  test('rejects redirects instead of following a new origin', () async {
    final api = HttpNextcloudApi(
      client: MockClient((_) async => http.Response('', 302)),
    );
    addTearDown(api.close);

    await expectLater(
      api.getServerStatus(server),
      throwsA(
        isA<NextcloudApiException>().having(
          (error) => error.code,
          'code',
          NextcloudApiError.unexpectedStatus,
        ),
      ),
    );
  });

  test('stops an unbounded stream once the status limit is exceeded', () async {
    final api = HttpNextcloudApi(client: _OversizedStreamingClient());
    addTearDown(api.close);

    await expectLater(
      api.getServerStatus(server),
      throwsA(
        isA<NextcloudApiException>().having(
          (error) => error.code,
          'code',
          NextcloudApiError.responseTooLarge,
        ),
      ),
    );
  });

  test('sends Login Flow v2 poll as form data without redirects', () async {
    final requests = <http.Request>[];
    final api = HttpNextcloudApi(
      client: MockClient((request) async {
        requests.add(request);
        if (request.url.path.endsWith('/login/v2')) {
          return http.Response(jsonEncode(loginInitializationJson()), 200);
        }
        return http.Response(jsonEncode(loginSuccessJson()), 200);
      }),
    );
    addTearDown(api.close);

    final initialization = await api.initializeLogin(server);
    final result = await api.pollLogin(
      PendingLogin(
        server: server,
        serverStatus: ServerStatus.fromJson(readyStatusJson()),
        initialization: initialization,
      ),
    );

    expect(result, isA<LoginPollSucceeded>());
    expect(requests, hasLength(2));
    expect(requests.last.followRedirects, isFalse);
    // Nextcloud names the stored app password after the User-Agent, so the
    // account owner has to be able to recognise this client later.
    for (final request in requests) {
      expect(request.headers['User-Agent'], loginFlowUserAgent);
      expect(request.headers['User-Agent'], isNot(startsWith('Dart/')));
    }
    expect(
      requests.last.headers['Content-Type'],
      startsWith('application/x-www-form-urlencoded'),
    );
    expect(requests.last.bodyFields.keys, ['token']);
  });

  test('loads a bounded same-origin avatar with authentication', () async {
    late http.Request observed;
    final api = HttpNextcloudApi(
      client: MockClient((request) async {
        observed = request;
        return http.Response.bytes(
          const [0x89, 0x50, 0x4e, 0x47],
          200,
          headers: const {
            'content-type': 'image/png',
            'cache-control': 'private, max-age=300',
            'etag': '"fixture-avatar"',
            'x-nc-iscustomavatar': '0',
          },
        );
      }),
    );
    addTearDown(api.close);
    final avatarUri = server.uri.replace(
      path: '/ocs/v2.php/apps/spreed/api/v1/room/room-a/avatar',
    );

    final response = await api.getAvatar(
      server: server,
      avatarUri: avatarUri,
      loginName: 'fixture-user',
      appPassword: 'fixture-password',
      ifNoneMatch: '"older-avatar"',
    );

    expect(response.status, AvatarResponseStatus.image);
    expect(response.body, const [0x89, 0x50, 0x4e, 0x47]);
    expect(response.contentType, 'image/png');
    expect(response.isCustomAvatar, isFalse);
    expect(response.cacheControl, 'private, max-age=300');
    expect(response.etag, '"fixture-avatar"');
    expect(observed.followRedirects, isFalse);
    expect(observed.maxRedirects, 0);
    expect(observed.headers['Authorization'], startsWith('Basic '));
    expect(observed.headers['If-None-Match'], '"older-avatar"');
  });

  test('avatar transport rejects a different origin before sending', () async {
    var sent = false;
    final api = HttpNextcloudApi(
      client: MockClient((_) async {
        sent = true;
        return http.Response('', 200);
      }),
    );
    addTearDown(api.close);

    await expectLater(
      api.getAvatar(
        server: server,
        avatarUri: Uri.parse(
          'https://other.example.invalid/index.php/avatar/user/64',
        ),
        loginName: 'fixture-user',
        appPassword: 'fixture-password',
      ),
      throwsA(
        isA<NextcloudApiException>().having(
          (error) => error.code,
          'code',
          NextcloudApiError.invalidAvatarUri,
        ),
      ),
    );
    expect(sent, isFalse);
  });

  test('maps an aborted authenticated request to cancellation', () async {
    final cancellation = Completer<void>();
    final api = HttpNextcloudApi(client: _AbortAwareClient());
    addTearDown(api.close);

    final request = api.getAuthenticatedCapabilities(
      server: server,
      loginName: 'fixture-user',
      appPassword: 'fixture-password',
      abortTrigger: cancellation.future,
    );
    cancellation.complete();

    await expectLater(
      request,
      throwsA(
        isA<NextcloudApiException>().having(
          (error) => error.code,
          'code',
          NextcloudApiError.cancelled,
        ),
      ),
    );
  });

  test(
    'bounds the whole capability response and allows a fresh read',
    () async {
      final snapshot = utf8.encode(jsonEncode(capabilitiesJson()));
      var reads = 0;
      final api = HttpNextcloudApi(
        requestTimeout: const Duration(milliseconds: 250),
        client: MockClient.streaming((request, _) async {
          if (++reads == 1) {
            return http.StreamedResponse(
              Stream<List<int>>.periodic(
                const Duration(milliseconds: 25),
                (index) => index == 0 ? snapshot : const [0x20],
              ).take(20),
              200,
            );
          }
          return http.StreamedResponse(Stream.value(snapshot), 200);
        }),
      );
      addTearDown(api.close);

      Future<CapabilitySnapshot> read() => api.getAuthenticatedCapabilities(
        server: server,
        loginName: 'fixture-user',
        appPassword: 'fixture-password',
      );

      await expectLater(
        read(),
        throwsA(
          isA<NextcloudApiException>().having(
            (error) => error.code,
            'code',
            NextcloudApiError.timeout,
          ),
        ),
      );
      expect((await read()).hasTalk, isTrue);
      expect(reads, 2);
    },
  );

  test(
    'reads the capability snapshot once per account and validity window',
    () async {
      var requests = 0;
      var now = DateTime.utc(2026, 8, 25, 12);
      final api = HttpNextcloudApi(
        client: MockClient((_) async {
          requests++;
          return http.Response(jsonEncode(capabilitiesJson()), 200);
        }),
        capabilityCacheTtl: const Duration(minutes: 5),
        clock: () => now,
      );
      addTearDown(api.close);

      Future<CapabilitySnapshot> read({
        ServerBase? target,
        String loginName = 'fixture-user',
        String appPassword = 'fixture-password',
      }) => api.getAuthenticatedCapabilities(
        server: target ?? server,
        loginName: loginName,
        appPassword: appPassword,
      );

      for (var step = 0; step < 6; step++) {
        expect((await read()).hasTalk, isTrue);
      }
      expect(requests, 1, reason: 'repeated steps reuse one snapshot');

      await read(loginName: 'other-user', appPassword: 'other-password');
      expect(
        requests,
        2,
        reason: 'a second account never reads the first cache',
      );

      await read(target: ServerBase.parse('https://other.example.invalid'));
      expect(
        requests,
        3,
        reason: 'a second server never reads the first cache',
      );

      await read(appPassword: 'rotated-password');
      expect(requests, 4, reason: 'reauthentication invalidates the snapshot');
      await read(appPassword: 'rotated-password');
      expect(requests, 4);

      now = now.add(const Duration(minutes: 5, seconds: 1));
      await read(appPassword: 'rotated-password');
      expect(requests, 5, reason: 'the validity window expires');
    },
  );

  test(
    'a rate-limited capability read is not retried by every caller',
    () async {
      // 4. 9. 2026 the reference server put the whole office IP behind a
      // brute-force block. Because no failure was cached, each capability call
      // site fetched again and the app went from ~50 requests an hour to ~900,
      // holding the block open. A 429 now parks every caller for one window.
      var requests = 0;
      var status = 429;
      var now = DateTime.utc(2026, 9, 4, 1);
      final api = HttpNextcloudApi(
        client: MockClient((_) async {
          requests++;
          return status == 429
              ? http.Response('Too many requests', 429)
              : http.Response(jsonEncode(capabilitiesJson()), 200);
        }),
        capabilityCacheTtl: const Duration(minutes: 5),
        clock: () => now,
      );
      addTearDown(api.close);

      Future<void> read({bool cancellable = false}) => api
          .getAuthenticatedCapabilities(
            server: server,
            loginName: 'fixture-user',
            appPassword: 'fixture-password',
            abortTrigger: cancellable ? Completer<void>().future : null,
          )
          .then<void>((_) {});

      Matcher rateLimited() => throwsA(
        isA<NextcloudApiException>().having(
          (error) => error.statusCode,
          'statusCode',
          429,
        ),
      );

      await expectLater(read(), rateLimited());
      expect(requests, 1);

      for (var caller = 0; caller < 8; caller++) {
        await expectLater(read(cancellable: caller.isEven), rateLimited());
      }
      expect(
        requests,
        1,
        reason: 'the block is served from the snapshot cache',
      );

      now = now.add(const Duration(seconds: 61));
      status = 200;
      await read();
      expect(requests, 2, reason: 'the pause expires and the app comes back');
      await read();
      expect(requests, 2, reason: 'the fresh snapshot caches normally again');
    },
  );

  test('a capability 429 holds back every other path on that server', () async {
    // Capabilities have no per-endpoint rate limit, so a 429 there means the
    // whole origin is refusing. Measured 4. 9. 2026: rediscovering that once
    // per endpoint cost 193 more requests a day on the room list alone.
    var capabilityRequests = 0;
    var roomRequests = 0;
    var now = DateTime.utc(2026, 9, 4, 1);
    final api = HttpNextcloudApi(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/cloud/capabilities')) {
          capabilityRequests++;
          return http.Response('Too many requests', 429);
        }
        roomRequests++;
        return http.Response.bytes(
          const [0x89, 0x50, 0x4e, 0x47],
          200,
          headers: const {
            'content-type': 'image/png',
            'cache-control': 'private, max-age=300',
            'etag': '"fixture-avatar"',
            'x-nc-iscustomavatar': '0',
          },
        );
      }),
      clock: () => now,
    );
    addTearDown(api.close);

    await expectLater(
      api.getAuthenticatedCapabilities(
        server: server,
        loginName: 'fixture-user',
        appPassword: 'fixture-password',
      ),
      throwsA(isA<NextcloudApiException>()),
    );
    expect(capabilityRequests, 1);

    await expectLater(
      api.getAvatar(
        server: server,
        loginName: 'fixture-user',
        appPassword: 'fixture-password',
        avatarUri: server.uri.resolve('index.php/avatar/fixture-user/64'),
      ),
      throwsA(
        isA<NextcloudApiException>().having(
          (error) => error.statusCode,
          'statusCode',
          429,
        ),
      ),
    );
    expect(roomRequests, 0, reason: 'the breaker answers without a request');

    now = now.add(const Duration(seconds: 61));
    await api.getAvatar(
      server: server,
      loginName: 'fixture-user',
      appPassword: 'fixture-password',
      avatarUri: server.uri.resolve('index.php/avatar/fixture-user/64'),
    );
    expect(roomRequests, 1, reason: 'the pause expires and traffic resumes');
  });

  test('honours a Retry-After longer than the fallback pause', () async {
    var requests = 0;
    var now = DateTime.utc(2026, 9, 4, 1);
    final api = HttpNextcloudApi(
      client: MockClient((_) async {
        requests++;
        return http.Response(
          'Too many requests',
          429,
          headers: const {'retry-after': '300'},
        );
      }),
      clock: () => now,
    );
    addTearDown(api.close);

    Future<void> read() => api
        .getAuthenticatedCapabilities(
          server: server,
          loginName: 'fixture-user',
          appPassword: 'fixture-password',
        )
        .then<void>((_) {});

    await expectLater(read(), throwsA(isA<NextcloudApiException>()));
    now = now.add(const Duration(seconds: 120));
    await expectLater(read(), throwsA(isA<NextcloudApiException>()));
    expect(requests, 1, reason: 'the server asked for five minutes');

    now = now.add(const Duration(seconds: 181));
    await expectLater(read(), throwsA(isA<NextcloudApiException>()));
    expect(requests, 2);
  });

  test('a cancellable read replaces an expired snapshot', () async {
    // The conversation sync reads with an abort trigger every 15 s. Once the
    // shared snapshot expired, its private read used to leave the expired
    // entry in place and every later cycle fetched capabilities again.
    var requests = 0;
    var now = DateTime.utc(2026, 8, 25, 12);
    final api = HttpNextcloudApi(
      client: MockClient((_) async {
        requests++;
        return http.Response(jsonEncode(capabilitiesJson()), 200);
      }),
      capabilityCacheTtl: const Duration(minutes: 5),
      clock: () => now,
    );
    addTearDown(api.close);

    await api.getAuthenticatedCapabilities(
      server: server,
      loginName: 'fixture-user',
      appPassword: 'fixture-password',
    );
    expect(requests, 1);

    now = now.add(const Duration(minutes: 6));
    for (var cycle = 0; cycle < 3; cycle++) {
      await api.getAuthenticatedCapabilities(
        server: server,
        loginName: 'fixture-user',
        appPassword: 'fixture-password',
        abortTrigger: Completer<void>().future,
      );
    }
    expect(requests, 2, reason: 'one refresh, then the cache serves again');
  });

  test(
    'reports cache provenance and can require a fresh capability read',
    () async {
      var requests = 0;
      final api = HttpNextcloudApi(
        client: MockClient((_) async {
          requests++;
          return http.Response(jsonEncode(capabilitiesJson()), 200);
        }),
      );
      addTearDown(api.close);

      Future<AuthenticatedCapabilityRead> read({bool forceRefresh = false}) {
        return api.getAuthenticatedCapabilitiesWithSource(
          server: server,
          loginName: 'fixture-user',
          appPassword: 'fixture-password',
          forceRefresh: forceRefresh,
        );
      }

      expect((await read()).source, CapabilitySnapshotSource.network);
      expect((await read()).source, CapabilitySnapshotSource.memoryCache);
      expect(
        (await read(forceRefresh: true)).source,
        CapabilitySnapshotSource.network,
      );
      expect(requests, 2);
    },
  );

  test('collapses a burst of concurrent capability reads into one', () async {
    var requests = 0;
    final release = Completer<void>();
    final api = HttpNextcloudApi(
      client: MockClient((_) async {
        requests++;
        await release.future;
        return http.Response(jsonEncode(capabilitiesJson()), 200);
      }),
    );
    addTearDown(api.close);

    final burst = List.generate(
      4,
      (_) => api.getAuthenticatedCapabilities(
        server: server,
        loginName: 'fixture-user',
        appPassword: 'fixture-password',
      ),
    );
    await pumpEventQueue();
    expect(requests, 1, reason: 'later steps join the read already in flight');

    release.complete();
    for (final snapshot in await Future.wait(burst)) {
      expect(snapshot.hasTalk, isTrue);
    }
    expect(requests, 1);
  });

  test('does not let one aborted step cancel a concurrent read', () async {
    final cancellation = Completer<void>();
    var requests = 0;
    final api = HttpNextcloudApi(
      client: _AbortAwareOnceClient(
        onRequest: () => requests++,
        response: () => http.Response(jsonEncode(capabilitiesJson()), 200),
      ),
    );
    addTearDown(api.close);

    final cancellable = api.getAuthenticatedCapabilities(
      server: server,
      loginName: 'fixture-user',
      appPassword: 'fixture-password',
      abortTrigger: cancellation.future,
    );
    await pumpEventQueue();
    final shared = api.getAuthenticatedCapabilities(
      server: server,
      loginName: 'fixture-user',
      appPassword: 'fixture-password',
    );
    await pumpEventQueue();
    cancellation.complete();

    await expectLater(
      cancellable,
      throwsA(
        isA<NextcloudApiException>().having(
          (error) => error.code,
          'code',
          NextcloudApiError.cancelled,
        ),
      ),
    );
    expect((await shared).hasTalk, isTrue);
    expect(requests, 2);
  });

  test('drops the cached snapshot after an unauthorized request', () async {
    var capabilityRequests = 0;
    final api = HttpNextcloudApi(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/cloud/capabilities')) {
          capabilityRequests++;
          return http.Response(jsonEncode(capabilitiesJson()), 200);
        }
        return http.Response('', 401);
      }),
    );
    addTearDown(api.close);

    Future<CapabilitySnapshot> read() => api.getAuthenticatedCapabilities(
      server: server,
      loginName: 'fixture-user',
      appPassword: 'fixture-password',
    );

    await read();
    await read();
    expect(capabilityRequests, 1);

    await expectLater(
      api.getWebPushVapid(
        server: server,
        loginName: 'fixture-user',
        appPassword: 'fixture-password',
      ),
      throwsA(
        isA<NextcloudApiException>().having(
          (error) => error.statusCode,
          'statusCode',
          401,
        ),
      ),
    );

    await read();
    expect(capabilityRequests, 2);
  });

  test('unauthorized request invalidates only its server snapshot', () async {
    final firstServer = ServerBase.parse('https://first.example.invalid');
    final secondServer = ServerBase.parse('https://second.example.invalid');
    final capabilityRequests = <String, int>{};
    final api = HttpNextcloudApi(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/cloud/capabilities')) {
          capabilityRequests.update(
            request.url.host,
            (count) => count + 1,
            ifAbsent: () => 1,
          );
          return http.Response(jsonEncode(capabilitiesJson()), 200);
        }
        if (request.url.host == firstServer.uri.host &&
            request.url.path.endsWith('/webpush/vapid')) {
          return http.Response('', 401);
        }
        fail('Unexpected request: ${request.method} ${request.url}');
      }),
    );
    addTearDown(api.close);

    Future<CapabilitySnapshot> read(ServerBase target) =>
        api.getAuthenticatedCapabilities(
          server: target,
          loginName: 'shared-user',
          appPassword: 'shared-password',
        );

    await read(firstServer);
    await read(secondServer);
    expect(capabilityRequests, <String, int>{
      firstServer.uri.host: 1,
      secondServer.uri.host: 1,
    });

    await expectLater(
      api.getWebPushVapid(
        server: firstServer,
        loginName: 'shared-user',
        appPassword: 'shared-password',
      ),
      throwsA(
        isA<NextcloudApiException>().having(
          (error) => error.statusCode,
          'statusCode',
          401,
        ),
      ),
    );

    await read(secondServer);
    expect(
      capabilityRequests[secondServer.uri.host],
      1,
      reason: 'a 401 from the first origin must not evict the second origin',
    );
    await read(firstServer);
    expect(capabilityRequests[firstServer.uri.host], 2);
  });

  test('unauthorized request selects the most specific server base', () async {
    final rootServer = ServerBase.parse('https://shared.example.invalid');
    final nestedServer = ServerBase.parse(
      'https://shared.example.invalid/nested',
    );
    var rootCapabilityRequests = 0;
    var nestedCapabilityRequests = 0;
    final api = HttpNextcloudApi(
      client: MockClient((request) async {
        if (request.url.path.endsWith('/cloud/capabilities')) {
          if (request.url.path.startsWith('/nested/')) {
            nestedCapabilityRequests++;
          } else {
            rootCapabilityRequests++;
          }
          return http.Response(jsonEncode(capabilitiesJson()), 200);
        }
        if (request.url.path ==
            '/nested/ocs/v2.php/apps/notifications/api/v2/webpush/vapid') {
          return http.Response('', 401);
        }
        fail('Unexpected request: ${request.method} ${request.url}');
      }),
    );
    addTearDown(api.close);

    Future<CapabilitySnapshot> read(ServerBase target) =>
        api.getAuthenticatedCapabilities(
          server: target,
          loginName: 'shared-user',
          appPassword: 'shared-password',
        );

    await read(rootServer);
    await read(nestedServer);
    await expectLater(
      api.getWebPushVapid(
        server: nestedServer,
        loginName: 'shared-user',
        appPassword: 'shared-password',
      ),
      throwsA(
        isA<NextcloudApiException>().having(
          (error) => error.statusCode,
          'statusCode',
          401,
        ),
      ),
    );

    await read(rootServer);
    await read(nestedServer);
    expect(rootCapabilityRequests, 1);
    expect(nestedCapabilityRequests, 2);
  });

  test('performs the authenticated Web Push registration handshake', () async {
    final requests = <http.Request>[];
    final responses = <http.Response>[
      http.Response(
        jsonEncode(_ocsResponse(<String, Object>{'vapid': 'B${'a' * 86}'})),
        200,
      ),
      http.Response(jsonEncode(_ocsResponse(const <Object>[], 201)), 201),
      http.Response(jsonEncode(_ocsResponse(const <Object>[], 202)), 202),
      http.Response(jsonEncode(_ocsResponse(const <Object>[], 202)), 202),
    ];
    final api = HttpNextcloudApi(
      client: MockClient((request) async {
        requests.add(request);
        return responses.removeAt(0);
      }),
    );
    addTearDown(api.close);

    final vapid = await api.getWebPushVapid(
      server: server,
      loginName: 'fixture-user',
      appPassword: 'fixture-password',
    );
    final registration = await api.registerWebPush(
      server: server,
      loginName: 'fixture-user',
      appPassword: 'fixture-password',
      endpoint: 'https://push.example.invalid/subscription',
      uaPublicKey: 'B${'b' * 86}',
      authSecret: 'c' * 22,
    );
    await api.activateWebPush(
      server: server,
      loginName: 'fixture-user',
      appPassword: 'fixture-password',
      activationToken: '9f9bcfc4-93db-4f23-a8f4-5f2403f722cc',
    );
    await api.unregisterWebPush(
      server: server,
      loginName: 'fixture-user',
      appPassword: 'fixture-password',
    );

    expect(vapid, 'B${'a' * 86}');
    expect(registration, WebPushRegistrationStatus.activationRequired);
    expect(requests.map((request) => request.method), <String>[
      'GET',
      'POST',
      'POST',
      'DELETE',
    ]);
    expect(requests.map((request) => request.url.path), <String>[
      '/ocs/v2.php/apps/notifications/api/v2/webpush/vapid',
      '/ocs/v2.php/apps/notifications/api/v2/webpush',
      '/ocs/v2.php/apps/notifications/api/v2/webpush/activate',
      '/ocs/v2.php/apps/notifications/api/v2/webpush',
    ]);
    expect(requests.every((request) => !request.followRedirects), isTrue);
    expect(
      requests.every(
        (request) =>
            request.headers['Authorization']?.startsWith('Basic ') ?? false,
      ),
      isTrue,
    );
    expect(requests[1].bodyFields, <String, String>{
      'endpoint': 'https://push.example.invalid/subscription',
      'uaPublicKey': 'B${'b' * 86}',
      'auth': 'c' * 22,
      'appTypes': 'all',
    });
    expect(requests[2].bodyFields, <String, String>{
      'activationToken': '9f9bcfc4-93db-4f23-a8f4-5f2403f722cc',
    });
  });

  test('rejects malformed VAPID data from an authenticated server', () async {
    final api = HttpNextcloudApi(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode(_ocsResponse(const <String, Object>{'vapid': 'bad'})),
          200,
        ),
      ),
    );
    addTearDown(api.close);

    await expectLater(
      api.getWebPushVapid(
        server: server,
        loginName: 'fixture-user',
        appPassword: 'fixture-password',
      ),
      throwsA(
        isA<NextcloudApiException>().having(
          (error) => error.code,
          'code',
          NextcloudApiError.invalidWebPushResponse,
        ),
      ),
    );
  });
}

Map<String, Object?> _ocsResponse(Object? data, [int statusCode = 200]) {
  return <String, Object?>{
    'ocs': <String, Object?>{
      'meta': <String, Object?>{
        'status': 'ok',
        'statuscode': statusCode,
        'message': 'OK',
      },
      'data': data,
    },
  };
}

final class _OversizedStreamingClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final chunks = Stream<List<int>>.fromIterable([
      List<int>.filled(48 * 1024, 0x20),
      List<int>.filled(48 * 1024, 0x20),
    ]);
    return http.StreamedResponse(chunks, 200);
  }
}

/// Answers a plain request once the caller stops waiting for it, and aborts an
/// abortable one, so a shared read and a cancelled read can be told apart.
final class _AbortAwareOnceClient extends http.BaseClient {
  _AbortAwareOnceClient({required this.onRequest, required this.response});

  final void Function() onRequest;
  final http.Response Function() response;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    onRequest();
    if (request is http.Abortable) {
      await request.abortTrigger;
      throw http.RequestAbortedException(request.url);
    }
    await pumpEventQueue();
    final body = response();
    return http.StreamedResponse(
      Stream<List<int>>.value(body.bodyBytes),
      body.statusCode,
      headers: body.headers,
    );
  }
}

final class _AbortAwareClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    expect(request, isA<http.Abortable>());
    final abortable = request as http.Abortable;
    await abortable.abortTrigger;
    throw http.RequestAbortedException(request.url);
  }
}
