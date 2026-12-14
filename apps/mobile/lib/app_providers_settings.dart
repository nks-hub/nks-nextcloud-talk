part of 'app_providers.dart';

final Provider<RemoteWipeService> remoteWipeServiceProvider =
    Provider<RemoteWipeService>((ref) {
      return RemoteWipeService(
        accounts: ref.watch(accountRepositoryProvider),
        credentials: ref.watch(credentialVaultProvider),
        api: ref.watch(nextcloudApiProvider),
        removeAccount: (accountId) async {
          final outcome = await ref
              .read(accountRemovalServiceProvider)
              .removeAccount(accountId);
          return outcome.accountExisted;
        },
      );
    });

/// Drops everything an account left behind for chat backgrounds: this device's
/// colours, the cached shared settings and the cached shared photos. Each part
/// is tried even when another one fails.
final accountAppearanceCleanupProvider = Provider<AccountBackgroundCleanup>((
  ref,
) {
  return (accountId) async {
    final clears = <Future<void> Function()>[
      () async => (await ref.read(
        chatBackgroundStoreProvider.future,
      )).removeAccount(accountId),
      () async => (await ref.read(
        ownTalkSettingsStoreProvider.future,
      )).removeAccount(accountId),
      () async => (await ref.read(
        ownTalkImageCacheProvider.future,
      )).removeAccount(accountId),
    ];
    final failures = List<Object?>.filled(clears.length, null);
    await Future.wait<void>([
      for (final (index, clear) in clears.indexed)
        () async {
          try {
            await clear();
          } on Object catch (error) {
            failures[index] = error;
          }
        }(),
    ]);
    for (final failure in failures) {
      if (failure != null) {
        throw failure;
      }
    }
  };
});

final emojiUsageStoreProvider = Provider<EmojiUsageStore>((ref) {
  return FileEmojiUsageStore();
});

final personalCollectionsCleanupProvider = Provider<AccountCollectionsCleanup>((
  ref,
) {
  final gifs = ref.watch(gifFavoritesStoreProvider);
  final templates = ref.watch(replyTemplateStoreProvider);
  final collections = ref.watch(messageCollectionStoreProvider);
  final drafts = ref.watch(draftHandoffProvider);
  final stickers = ref.watch(stickerLibraryProvider);
  final placements = ref.watch(stickerPlacementDeliveryProvider);
  final photoNotes = ref.watch(photoNoteSeenStoreProvider);
  return (account) async {
    await Future.wait([
      gifs.delete(account),
      templates.delete(account),
      collections.delete(account),
      drafts.delete(account),
      stickers.delete(account),
      placements.delete(account),
      photoNotes.delete(account),
    ]);
  };
});

final accountRemovalServiceProvider = Provider<AccountRemovalService>((ref) {
  return AccountRemovalService(
    accounts: ref.watch(accountRepositoryProvider),
    credentials: ref.watch(credentialVaultProvider),
    api: ref.watch(nextcloudApiProvider),
    mediaCache: ref.watch(chatMediaCacheProvider),
    mediaDiskCache: ref.watch(chatMediaDiskCacheProvider),
    emojiUsage: ref.watch(emojiUsageStoreProvider),
    clearPersonalCollections: ref.watch(personalCollectionsCleanupProvider),
    clearChatBackgrounds: ref.watch(accountAppearanceCleanupProvider),
    voiceDirectory: ref.watch(chatVoiceCacheDirectoryProvider),
    chatAttachmentDirectory: getApplicationCacheDirectory,
    attachmentSources: () => ref.read(attachmentSourceProvider.future),
    pendingRevocations: ref.watch(appPasswordRevocationQueueProvider),
    onRemovalStarted: (accountId) async {
      final attachment = suspendAttachmentRuntime(
        AccountId.parse(accountId),
        () => ref.read(attachmentServiceProvider.future),
      );
      await Future.wait<void>(<Future<void>>[
        ref.read(chatMediaRepositoryProvider).suspendAccount(accountId),
        ref.read(callSignalingCoordinatorProvider).shutdownAccount(accountId),
        ref.read(chatServiceProvider).suspendAccount(accountId),
        attachment,
        if (ref.read(androidPushCoordinatorProvider) case final coordinator?)
          coordinator.suspendAccount(accountId),
      ]);
    },
    onRemovalAborted: (accountId) async {
      final typedAccountId = AccountId.parse(accountId);
      final repository = ref.read(attachmentRepositoryProvider);
      try {
        await repository.resumeSuspendedAccount(
          accountId: typedAccountId,
          updatedAt: DateTime.now().toUtc(),
        );
      } finally {
        // Suspension is intentionally one-way inside each service instance.
        // Recreate those instances after restoring the durable attachment
        // lane, so the still-valid account can immediately be used again.
        ref.invalidate(chatMediaRepositoryProvider);
        ref.invalidate(chatServiceProvider);
        ref.invalidate(attachmentServiceProvider);
        ref.invalidate(androidPushCoordinatorProvider);
        ref.invalidate(androidPushRegistrationCoordinatorProvider);
        ref.invalidate(nextcloudApiProvider);
      }
    },
    onAccountPurged: (_) => ref.read(certificateTrustGateProvider).refresh(),
    revokePush: (accountId) async {
      // Both transports, because either one can hold a live registration for
      // the account being removed. The Web Push side is revoked only here:
      // the suspension above stops it working, it does not unregister it.
      final webPush = ref.read(androidPushCoordinatorProvider);
      final webPushRevoked =
          webPush == null || await webPush.revokeAccount(accountId);
      final proxy = ref.read(androidPushRegistrationCoordinatorProvider);
      final proxyRevoked =
          proxy == null || await proxy.revokeAccount(accountId);
      return webPushRevoked && proxyRevoked;
    },
  );
});

/// Navigator observers contributed by telemetry, empty in every build that
/// has no telemetry configured. Overridden once at startup so the widget tree
/// never has to know whether an SDK is present.
final telemetryNavigatorObserversProvider = Provider<List<NavigatorObserver>>(
  (ref) => const [],
);

final replyLayoutPreferenceStoreProvider = Provider<ReplyLayoutPreferenceStore>(
  (ref) {
    return FileReplyLayoutPreferenceStore();
  },
);

final callRelayPreferenceStoreProvider = Provider<CallRelayPreferenceStore>((
  ref,
) {
  return FileCallRelayPreferenceStore();
});

final themePreferenceStoreProvider = Provider<ThemePreferenceStore>((ref) {
  return FileThemePreferenceStore();
});

final listPanePreferenceStoreProvider = Provider<ListPanePreferenceStore>((
  ref,
) {
  return FileListPanePreferenceStore();
});

final conversationListWidthProvider =
    NotifierProvider<ConversationListWidthController, double?>(
      ConversationListWidthController.new,
    );

/// Width the person dragged the conversation list to, or null for the
/// platform default. Null rather than a number, so the default can change with
/// the window without overriding a deliberate drag.
final class ConversationListWidthController extends Notifier<double?> {
  @override
  double? build() {
    unawaited(_load());
    return null;
  }

  Future<void> _load() async {
    final stored = await ref.read(listPanePreferenceStoreProvider).readWidth();
    if (stored != null && state != stored) {
      state = stored;
    }
  }

  /// Called while the splitter is dragged, so the pane follows the pointer;
  /// only [commit] touches the disk.
  void preview(double width) {
    state = width.clamp(kMinListPaneWidth, kMaxListPaneWidth);
  }

  Future<void> commit() async {
    final width = state;
    if (width == null) {
      return;
    }
    await ref.read(listPanePreferenceStoreProvider).writeWidth(width);
  }
}

final conversationListCollapsedProvider =
    NotifierProvider<ConversationListCollapsedController, bool>(
      ConversationListCollapsedController.new,
    );

/// Whether the conversation list is folded away on a wide window.
///
/// Starts shown and corrects itself once the stored value is read: a list that
/// flickers into view is a smaller problem than a window that opens with the
/// conversations apparently gone.
final class ConversationListCollapsedController extends Notifier<bool> {
  @override
  bool build() {
    unawaited(_load());
    return false;
  }

  Future<void> _load() async {
    final stored = await ref
        .read(listPanePreferenceStoreProvider)
        .readCollapsed();
    if (state != stored) {
      state = stored;
    }
  }

  Future<void> toggle() async {
    final collapsed = !state;
    state = collapsed;
    await ref
        .read(listPanePreferenceStoreProvider)
        .writeCollapsed(collapsed: collapsed);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

final class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    unawaited(_load());
    return ThemeMode.system;
  }

  Future<void> _load() async {
    final stored = await ref.read(themePreferenceStoreProvider).read();
    if (state != stored) {
      state = stored;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await ref.read(themePreferenceStoreProvider).write(mode);
  }
}

/// Whether calls may only travel through a TURN relay. The relay servers
/// themselves come from the Nextcloud administrator through Talk's signalling
/// settings; this is only the transport policy applied to them.
final callRelayOnlyProvider = NotifierProvider<CallRelayController, bool>(
  CallRelayController.new,
);

base class CallRelayController extends Notifier<bool> {
  @override
  bool build() {
    unawaited(_load());
    return false;
  }

  Future<void> _load() async {
    final stored = await ref.read(callRelayPreferenceStoreProvider).read();
    if (state != stored) {
      state = stored;
    }
  }

  Future<void> setRelayOnly(bool relayOnly) async {
    state = relayOnly;
    await ref.read(callRelayPreferenceStoreProvider).write(relayOnly);
  }
}

/// Who installed this build. Asked once — the answer cannot change while the
/// app is running — and only ever a real question on Android.
final appInstallSourceProvider = FutureProvider<AppInstallSource>(
  (ref) => const AppInstallSourceReader().read(),
);

/// Whether this platform may offer the update check at all. A provider rather
/// than the bare predicate so a test can pump the settings screen as a
/// desktop without pretending to be one.
///
/// The desktops always may. Android may only when the build was installed by
/// hand rather than by a shop: a shop keeps its own builds up to date, and
/// offering a download beside one breaks its rules. An answer that has not
/// arrived, or that the system refused, counts as a shop — the half of being
/// wrong that costs nothing but a missing line in settings.
final updateCheckHostProvider = Provider<bool>((ref) {
  if (isDesktopUpdateCheckPlatform) {
    return true;
  }
  if (defaultTargetPlatform != TargetPlatform.android) {
    return false;
  }
  return ref.watch(appInstallSourceProvider).valueOrNull ==
      AppInstallSource.sideloaded;
});

final updateCheckPreferenceStoreProvider = Provider<UpdateCheckPreferenceStore>(
  (ref) {
    return FileUpdateCheckPreferenceStore();
  },
);

final updateCheckServiceProvider = Provider<UpdateCheckService>((ref) {
  final service = UpdateCheckService();
  ref.onDispose(service.close);
  return service;
});

/// Waits for the saved choice before making the first update request.
final updateCheckEnabledProvider =
    NotifierProvider<UpdateCheckController, bool>(UpdateCheckController.new);

base class UpdateCheckController extends Notifier<bool> {
  bool _changedSinceLoad = false;
  bool _disposed = false;

  @override
  bool build() {
    ref.onDispose(() => _disposed = true);
    unawaited(_load());
    return false;
  }

  Future<void> _load() async {
    final stored = await ref.read(updateCheckPreferenceStoreProvider).read();
    if (!_disposed && !_changedSinceLoad && state != stored) {
      state = stored;
    }
  }

  Future<void> setEnabled(bool enabled) async {
    _changedSinceLoad = true;
    state = enabled;
    await ref.read(updateCheckPreferenceStoreProvider).write(enabled);
  }
}

/// The answer of the last check, or null while the check is switched off.
/// Null rather than [UpdateUpToDate]: nothing was asked, which is not the
/// same as knowing this build is the newest.
///
/// Asked again on a timer rather than only when the settings screen opens: a
/// desktop window that stays up for a week would otherwise never learn about a
/// release, which is the whole difference between a button and an update this
/// app looks for by itself.
final latestBuildProvider = FutureProvider<UpdateCheckResult?>((ref) async {
  if (!ref.watch(updateCheckEnabledProvider) ||
      !ref.watch(updateCheckHostProvider)) {
    return null;
  }
  var disposed = false;
  var checking = true;
  var wakeAllowed = false;
  Timer? nextCheck;
  Timer? wakeCooldown;
  void onWake() {
    if (disposed || checking || !wakeAllowed) return;
    wakeAllowed = false;
    ref.invalidateSelf();
  }

  final subscriptions = [
    ref.watch(connectivityWakeEventsProvider).listen((_) => onWake()),
    ref.watch(appLifecycleResumeEventsProvider).listen((_) => onWake()),
  ];
  ref.listen<bool>(windowActiveProvider, (previous, active) {
    if (active && previous == false) onWake();
  });
  ref.onDispose(() {
    disposed = true;
    nextCheck?.cancel();
    wakeCooldown?.cancel();
    for (final subscription in subscriptions) {
      unawaited(subscription.cancel());
    }
  });
  final result = await ref.watch(updateCheckServiceProvider).check();
  if (!disposed) {
    checking = false;
    final retrySoon =
        result is UpdateCheckUnavailable ||
        result is UpdateAvailable &&
            isDesktopUpdateCheckPlatform &&
            (result.installerAssetUri == null ||
                result.sha256SumsAssetUri == null);
    final serverDelay = result is UpdateCheckUnavailable
        ? result.retryAfter
        : null;
    wakeCooldown = Timer(
      serverDelay ??
          (retrySoon ? updateCheckRetryWakeInterval : updateCheckWakeInterval),
      () => wakeAllowed = true,
    );
    nextCheck = Timer(
      serverDelay ??
          (retrySoon ? updateCheckRetryInterval : updateCheckInterval),
      () => ref.invalidateSelf(),
    );
  }
  return result;
});

/// Whether a newer build is published, for the small mark on the way into
/// settings. False while the check is off, still running, or has found
/// nothing — a mark is only ever shown for an answer that says so.
final updateAvailableProvider = Provider<bool>(
  (ref) => ref.watch(latestBuildProvider).valueOrNull is UpdateAvailable,
);

final updateInstallerServiceProvider = Provider<UpdateInstallerService>((ref) {
  final service = UpdateInstallerService();
  ref.onDispose(service.close);
  return service;
});

/// What the Windows download-and-install flow is doing right now. A newer
/// [download] call always starts from [UpdateInstallIdle] again: the state
/// only ever reflects the most recent request, so a stale progress callback
/// from a cancelled attempt can never overwrite the one that replaced it.
sealed class UpdateInstallState {
  const UpdateInstallState();
}

final class UpdateInstallIdle extends UpdateInstallState {
  const UpdateInstallIdle();
}

final class UpdateInstallDownloading extends UpdateInstallState {
  const UpdateInstallDownloading(this.receivedBytes, this.totalBytes);

  final int receivedBytes;
  final int? totalBytes;
}

final class UpdateInstallInstalling extends UpdateInstallState {
  const UpdateInstallInstalling();
}

/// Downloaded and checksum verified, ready to install.
final class UpdateInstallReadyState extends UpdateInstallState {
  const UpdateInstallReadyState(this.installerFile);

  final File installerFile;
}

final updateInstallStateProvider =
    NotifierProvider<UpdateInstallStateController, UpdateInstallState>(
      UpdateInstallStateController.new,
    );

base class UpdateInstallStateController extends Notifier<UpdateInstallState> {
  DownloadCancellation? _cancellation;

  @override
  UpdateInstallState build() => const UpdateInstallIdle();

  Future<UpdateInstallResult?> downloadAndInstall(
    UpdateAvailable release,
  ) async {
    if (state is UpdateInstallDownloading || state is UpdateInstallInstalling) {
      return null;
    }
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      state = const UpdateInstallInstalling();
      final result = await ref
          .read(updateInstallerServiceProvider)
          .installMacOSUpdate(release.buildNumber);
      state = const UpdateInstallIdle();
      return result;
    }
    final result = await download(release);
    if (result is! UpdateInstallReady) return result;
    final ready = state;
    if (ready is! UpdateInstallReadyState ||
        !identical(ready.installerFile, result.installerFile)) {
      return const UpdateInstallCancelled();
    }
    return await runInstaller(ready)
        ? result
        : const UpdateInstallStartFailed();
  }

  /// Shares download progress between the desktop banner and settings.
  Future<UpdateInstallResult> download(UpdateAvailable release) async {
    final cancellation = DownloadCancellation();
    _cancellation = cancellation;
    state = const UpdateInstallDownloading(0, null);
    final result = await ref
        .read(updateInstallerServiceProvider)
        .downloadAndVerify(
          release: release,
          onProgress: (received, total) {
            if (identical(_cancellation, cancellation)) {
              state = UpdateInstallDownloading(received, total);
            }
          },
          cancellation: cancellation,
        );
    if (identical(_cancellation, cancellation)) {
      state = switch (result) {
        UpdateInstallReady(:final installerFile) => UpdateInstallReadyState(
          installerFile,
        ),
        _ => const UpdateInstallIdle(),
      };
    }
    return result;
  }

  void cancelDownload() => _cancellation?.cancel();

  /// Starts the installer [state] verified. Only reachable from
  /// [UpdateInstallReadyState], so nothing this controller exposes can run a
  /// file that never passed the checksum check.
  Future<bool> runInstaller(UpdateInstallReadyState ready) async {
    state = const UpdateInstallInstalling();
    final started = await ref
        .read(updateInstallerServiceProvider)
        .runInstaller(UpdateInstallReady(ready.installerFile));
    if (!started) state = const UpdateInstallIdle();
    return started;
  }

  void reset() {
    _cancellation = null;
    state = const UpdateInstallIdle();
  }
}

final replyLayoutProvider =
    NotifierProvider<ReplyLayoutController, ReplyLayout>(
      ReplyLayoutController.new,
    );

base class ReplyLayoutController extends Notifier<ReplyLayout> {
  @override
  ReplyLayout build() {
    unawaited(_load());
    return ReplyLayout.inline;
  }

  Future<void> _load() async {
    final stored = await ref.read(replyLayoutPreferenceStoreProvider).read();
    if (state != stored) {
      state = stored;
    }
  }

  Future<void> setReplyLayout(ReplyLayout layout) async {
    state = layout;
    await ref.read(replyLayoutPreferenceStoreProvider).write(layout);
  }
}
