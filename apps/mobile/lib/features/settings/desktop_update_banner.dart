import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../../l10n/generated/app_localizations.dart';
import 'update_check_service.dart';
import 'update_install_dialog.dart';

final class DesktopUpdateBanner extends ConsumerStatefulWidget {
  const DesktopUpdateBanner({
    super.key,
    required this.child,
    this.navigatorKey,
  });

  final Widget child;
  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  ConsumerState<DesktopUpdateBanner> createState() =>
      _DesktopUpdateBannerState();
}

final class _DesktopUpdateBannerState
    extends ConsumerState<DesktopUpdateBanner> {
  int? _dismissedBuild;

  @override
  Widget build(BuildContext context) {
    if (!isDesktopUpdateCheckPlatform) return widget.child;
    final release = ref.watch(latestBuildProvider).valueOrNull;
    final strings = AppLocalizations.of(context);
    return Column(
      children: [
        if (release is UpdateAvailable &&
            release.buildNumber != _dismissedBuild &&
            hasDesktopInstaller(release) &&
            !ref.watch(updateDialogVisibleProvider))
          Material(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: SafeArea(
              bottom: false,
              child: ListTile(
                key: const Key('desktop-update-banner'),
                dense: true,
                leading: const Icon(Icons.system_update_alt_rounded),
                title: Text(strings.settingsUpdateOfferTitle(release.name)),
                onTap: () => showUpdateInstallDialog(
                  widget.navigatorKey?.currentState?.overlay?.context ??
                      context,
                  ref,
                  release,
                ),
                trailing: TextButton(
                  key: const Key('desktop-update-dismiss'),
                  onPressed: () =>
                      setState(() => _dismissedBuild = release.buildNumber),
                  child: Text(strings.close),
                ),
              ),
            ),
          ),
        Expanded(child: widget.child),
      ],
    );
  }
}
