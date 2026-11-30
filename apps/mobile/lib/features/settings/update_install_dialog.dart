import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import 'update_check_service.dart';
import 'update_installer_service.dart';

bool hasDesktopInstaller(UpdateAvailable release) =>
    canDownloadAndInstallUpdate &&
    release.installerAssetUri != null &&
    release.sha256SumsAssetUri != null;

final updateDialogVisibleProvider = StateProvider<bool>((ref) => false);

Future<void> showUpdateInstallDialog(
  BuildContext context,
  WidgetRef ref,
  UpdateAvailable release,
) async {
  if (!hasDesktopInstaller(release) || ref.read(updateDialogVisibleProvider)) {
    return;
  }
  final navigator = Navigator.of(context, rootNavigator: true);
  final visible = ref.read(updateDialogVisibleProvider.notifier);
  visible.state = true;
  try {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _UpdateInstallDialog(release: release),
    );
  } finally {
    if (navigator.mounted) visible.state = false;
  }
}

final class _UpdateInstallDialog extends ConsumerStatefulWidget {
  const _UpdateInstallDialog({required this.release});

  final UpdateAvailable release;

  @override
  ConsumerState<_UpdateInstallDialog> createState() =>
      _UpdateInstallDialogState();
}

final class _UpdateInstallDialogState
    extends ConsumerState<_UpdateInstallDialog> {
  bool _working = false;
  UpdateInstallResult? _result;
  bool _linkFailed = false;

  Future<void> _install() async {
    if (_working ||
        ref.read(updateInstallStateProvider) is UpdateInstallInstalling) {
      return;
    }
    final controller = ref.read(updateInstallStateProvider.notifier);
    setState(() {
      _working = true;
      _result = null;
      _linkFailed = false;
    });
    try {
      _result = await controller.downloadAndInstall(widget.release);
    } catch (_) {
      controller.reset();
      _result = const UpdateInstallUnavailable();
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _openRelease() async {
    var opened = false;
    try {
      opened = await ref.read(referenceUriLauncherProvider)(
        widget.release.releaseUri,
      );
    } catch (_) {
      opened = false;
    }
    if (mounted) setState(() => _linkFailed = !opened);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = ref.watch(updateInstallStateProvider);
    final release = widget.release;
    final downloading = state is UpdateInstallDownloading ? state : null;
    final total = downloading?.totalBytes;
    final progress = downloading == null || total == null || total <= 0
        ? null
        : (downloading.receivedBytes / total).clamp(0.0, 1.0);
    final started =
        !_working &&
        (state is UpdateInstallInstalling || _result is UpdateInstallReady);
    final failure = switch (_result) {
      UpdateInstallVerificationFailed() =>
        strings.settingsUpdateCheckVerificationFailed,
      UpdateInstallStartFailed() =>
        strings.settingsUpdateCheckInstallStartFailed,
      UpdateInstallUnavailable() => strings.settingsUpdateCheckDownloadFailed,
      _ => null,
    };
    final String body;
    if (_linkFailed) {
      body = strings.settingsUpdateCheckOpenFailed;
    } else if (_working && downloading != null) {
      body = progress == null
          ? strings.settingsUpdateCheckDownloadingUnknown
          : strings.settingsUpdateCheckDownloadingProgress(
              (100 * progress).floor(),
            );
    } else if (_working || started) {
      body = strings.settingsUpdateCheckInstallStarted;
    } else if (_result is UpdateInstallCancelled) {
      body = strings.settingsUpdateCheckDownloadCancelled;
    } else {
      body = failure ?? strings.settingsUpdateCheckInstallConfirmBody;
    }
    return PopScope(
      canPop: !_working,
      child: AlertDialog(
        key: const Key('desktop-update-dialog'),
        scrollable: true,
        constraints: const BoxConstraints(maxWidth: 540),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: theme.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: theme.textTheme.titleMedium,
        contentTextStyle: theme.textTheme.bodyMedium,
        title: Text(strings.settingsUpdateOfferTitle(release.name)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(liveRegion: downloading == null, child: Text(body)),
            if (_working && downloading != null) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(value: progress),
            ],
          ],
        ),
        actions: [
          if (!_working)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(strings.close),
            ),
          if (_working && downloading != null)
            TextButton(
              key: const Key('settings-update-check-download-cancel'),
              onPressed: ref
                  .read(updateInstallStateProvider.notifier)
                  .cancelDownload,
              child: Text(strings.settingsUpdateCheckDownloadCancel),
            ),
          if (!_working) ...[
            TextButton(
              key: const Key('settings-update-check-open'),
              onPressed: _openRelease,
              child: Text(
                failure != null || started
                    ? strings.settingsUpdateManualDownload
                    : strings.settingsUpdateCheckOpen,
              ),
            ),
            if (!started)
              FilledButton(
                key: const Key('settings-update-check-download'),
                onPressed: _install,
                child: Text(strings.settingsUpdateCheckDownloadInstall),
              ),
          ],
        ],
      ),
    );
  }
}
