import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/app_version.dart';

/// Where every desktop build is published. The repository is public, so the
/// request carries no token and no account of any kind — GitHub sees an
/// anonymous GET and rate-limits it per address.
final defaultLatestReleaseUri = Uri.parse(
  'https://api.github.com/repos/nks-hub/nks-nextcloud-talk/releases/latest',
);

/// `v0.1.0+62` — the release tag every build is published under. Only the
/// build number after the `+` decides which of two builds is newer; the
/// version name in front of it has not moved in a long time.
final _tagPattern = RegExp(r'^v?\d+\.\d+\.\d+\+(\d+)$');

/// The release asset each desktop platform installs from, whatever the
/// version and build in the middle of the name:
/// `NKS-Talk-1.0.4-70-windows-x64-setup.exe`, `nks-talk-macos-1.0.4-70.zip`
/// and `nks-talk-linux-x64.tar.gz`.
///
/// Null for every other platform, which is how a store build ends up with no
/// download offered even if this code is reached.
RegExp? installerAssetPattern([TargetPlatform? platform]) {
  if (kIsWeb) {
    return null;
  }
  return switch (platform ?? defaultTargetPlatform) {
    TargetPlatform.windows => RegExp(r'^NKS-Talk-.*-windows-x64-setup\.exe$'),
    TargetPlatform.macOS => RegExp(r'^nks-talk-macos-.*\.zip$'),
    TargetPlatform.linux => RegExp(r'^nks-talk-linux-x64\.tar\.gz$'),
    _ => null,
  };
}

/// Set by `--dart-define=MAC_APP_STORE=true` for the Mac App Store build,
/// which the store updates and which ships without Sparkle.
const macAppStoreBuild = bool.fromEnvironment('MAC_APP_STORE');

/// Whether this platform may check for a build at all.
///
/// Desktop only, and not as a preference: a build installed from Google Play
/// or the App Store is updated by the store, and pointing the person at a
/// download outside it breaks both stores' rules.
bool get isDesktopUpdateCheckPlatform {
  if (kIsWeb) {
    return false;
  }
  return switch (defaultTargetPlatform) {
    TargetPlatform.windows || TargetPlatform.linux => true,
    TargetPlatform.macOS => !macAppStoreBuild,
    _ => false,
  };
}

// GitHub's anonymous API budget is shared by all clients on one public IP.
const updateCheckInterval = Duration(minutes: 15);
const updateCheckRetryInterval = Duration(minutes: 2);
const updateCheckWakeInterval = Duration(minutes: 5);
const updateCheckRetryWakeInterval = Duration(minutes: 1);

/// What one check found.
sealed class UpdateCheckResult {
  const UpdateCheckResult();
}

/// Nothing newer is published. Also the answer for a build that is *ahead* of
/// the newest release, which is what a developer running their own build has.
final class UpdateUpToDate extends UpdateCheckResult {
  const UpdateUpToDate();
}

/// A newer build exists. [releaseUri] is the release page to open in a
/// browser. [installerAssetUri] and [sha256SumsAssetUri] are set only when the
/// release carries this platform's own download and the checksum list to
/// check it against; without both, the release page is all there is to offer.
@immutable
final class UpdateAvailable extends UpdateCheckResult {
  const UpdateAvailable({
    required this.buildNumber,
    required this.name,
    required this.releaseUri,
    this.installerAssetUri,
    this.sha256SumsAssetUri,
  });

  final int buildNumber;
  final String name;
  final Uri releaseUri;

  /// The Windows installer, the macOS application zip or the Linux tarball,
  /// whichever this platform is.
  final Uri? installerAssetUri;
  final Uri? sha256SumsAssetUri;
}

/// GitHub could not be asked, or answered something this cannot read. A
/// deliberately blunt single case: from the settings screen there is nothing
/// useful to say beyond "ask again later", and the reasons — offline, rate
/// limited, a redirect, a body that is not the release JSON — all lead there.
final class UpdateCheckUnavailable extends UpdateCheckResult {
  const UpdateCheckUnavailable({this.retryAfter});

  final Duration? retryAfter;
}

/// Asks GitHub for the newest published release and compares its build number
/// with this one.
///
/// Everything is bounded: the whole exchange has one deadline, the body is
/// read with a ceiling instead of into memory unseen, and a redirect is never
/// followed — a 3xx would be some other host answering for the release list,
/// so it counts as no answer at all.
final class UpdateCheckService {
  UpdateCheckService({
    http.Client? client,
    Uri? latestReleaseUri,
    this.currentBuild = appBuildNumber,
    this.timeout = const Duration(seconds: 10),
    this.maximumResponseBytes = 128 * 1024,
    this.assetPlatform,
    DateTime Function()? clock,
  }) : _client = client ?? http.Client(),
       _uri = latestReleaseUri ?? defaultLatestReleaseUri,
       _clock = clock ?? DateTime.now;

  final http.Client _client;
  final Uri _uri;
  final DateTime Function() _clock;
  final String currentBuild;
  final Duration timeout;
  final int maximumResponseBytes;

  /// Which platform's asset to look for. Null means this one; a test names
  /// another so every platform's choice can be checked from one machine.
  final TargetPlatform? assetPlatform;

  Future<UpdateCheckResult> check() async {
    final current = int.tryParse(currentBuild.trim());
    if (current == null) {
      return const UpdateCheckUnavailable();
    }
    try {
      return await _ask(current).timeout(timeout);
    } on Object {
      return const UpdateCheckUnavailable();
    }
  }

  void close() => _client.close();

  Future<UpdateCheckResult> _ask(int current) async {
    final request = http.Request('GET', _uri)
      ..headers.addAll(<String, String>{
        'Accept': 'application/vnd.github+json',
        'X-GitHub-Api-Version': '2022-11-28',
        // The REST API refuses a request without one, and naming the app is
        // more honest than hiding behind the default.
        'User-Agent': 'OwnTalk/$appVersionName',
      })
      ..followRedirects = false
      ..maxRedirects = 0;

    final response = await _client.send(request);
    final body = await _readBounded(response);
    if (response.statusCode != 200) {
      return UpdateCheckUnavailable(retryAfter: _retryAfter(response));
    }

    final decoded = jsonDecode(body);
    if (decoded is! Map<String, Object?>) {
      return const UpdateCheckUnavailable();
    }
    final tag = decoded['tag_name'];
    if (tag is! String) {
      return const UpdateCheckUnavailable();
    }
    final published = _buildNumberOf(tag);
    if (published == null) {
      return const UpdateCheckUnavailable();
    }
    if (published <= current) {
      return const UpdateUpToDate();
    }

    final releaseUri = _releasePage(decoded['html_url']);
    if (releaseUri == null) {
      return const UpdateCheckUnavailable();
    }
    final name = decoded['name'];
    final (installer, sums) = _platformAssets(decoded['assets']);
    return UpdateAvailable(
      buildNumber: published,
      name: name is String && name.trim().isNotEmpty ? name.trim() : tag,
      releaseUri: releaseUri,
      installerAssetUri: installer,
      sha256SumsAssetUri: sums,
    );
  }

  Duration? _retryAfter(http.StreamedResponse response) {
    if (response.statusCode != 403 && response.statusCode != 429) return null;
    var seconds = int.tryParse(response.headers['retry-after'] ?? '');
    if (seconds == null && response.headers['x-ratelimit-remaining'] == '0') {
      final reset = int.tryParse(response.headers['x-ratelimit-reset'] ?? '');
      if (reset != null) {
        seconds = reset - _clock().toUtc().millisecondsSinceEpoch ~/ 1000;
      }
    }
    if (seconds == null || seconds <= 0) return null;
    return Duration(seconds: seconds.clamp(60, 86400));
  }

  /// Picks this platform's download and the release's `SHA256SUMS` list out of
  /// the asset array, if both are there. Every asset URL goes through the same
  /// GitHub-only check as the release page: [UpdateInstallerService] downloads
  /// real bytes from whatever this returns, so a stray asset pointing off
  /// GitHub must never survive this far.
  (Uri?, Uri?) _platformAssets(Object? assets) {
    if (assets is! List<Object?>) {
      return (null, null);
    }
    final wanted = installerAssetPattern(assetPlatform);
    Uri? installer;
    Uri? sums;
    for (final asset in assets) {
      if (asset is! Map<String, Object?>) {
        continue;
      }
      final name = asset['name'];
      final uri = _releasePage(asset['browser_download_url']);
      if (name is! String || uri == null) {
        continue;
      }
      if (name == 'SHA256SUMS') {
        sums = uri;
      } else if (wanted != null && wanted.hasMatch(name)) {
        installer = uri;
      }
    }
    return (installer, sums);
  }

  Future<String> _readBounded(http.StreamedResponse response) async {
    if ((response.contentLength ?? 0) > maximumResponseBytes) {
      throw const FormatException('The release answer is too large to read.');
    }
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in response.stream) {
      bytes.add(chunk);
      if (bytes.length > maximumResponseBytes) {
        throw const FormatException('The release answer is too large to read.');
      }
    }
    return utf8.decode(bytes.takeBytes());
  }

  int? _buildNumberOf(String tag) {
    final match = _tagPattern.firstMatch(tag.trim());
    return match == null ? null : int.tryParse(match.group(1)!);
  }

  /// The page handed to the browser has to be a GitHub release page. This is
  /// the one value here that turns into an action, so a link pointing
  /// anywhere else is treated as no answer rather than opened.
  Uri? _releasePage(Object? value) {
    if (value is! String) {
      return null;
    }
    final uri = Uri.tryParse(value);
    if (uri == null || uri.scheme != 'https' || uri.host != 'github.com') {
      return null;
    }
    return uri;
  }
}
