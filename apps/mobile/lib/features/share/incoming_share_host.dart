import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talk_protocol/talk_protocol.dart';

import '../../app_providers.dart';
import '../../data/app_database.dart';
import '../../l10n/generated/app_localizations.dart';
import '../chat/chat_posting_access.dart';
import '../settings/app_lock/app_lock_controller.dart';
import 'incoming_share_bridge.dart';
import 'incoming_share_coordinator.dart';
import 'share_target_dialog.dart';

export 'share_target_dialog.dart'
    show
        IncomingShareAccount,
        IncomingShareRoom,
        IncomingShareTarget,
        IncomingShareTargetDialog;

typedef IncomingShareConversationLoader =
    Future<List<CachedConversation>> Function(String accountId);
typedef IncomingShareFileAcceptance =
    Future<bool> Function(String accountId, String roomToken);

/// Builds the share target list without making one slow account hold every
/// later account behind it. Results retain account order.
Future<List<IncomingShareAccount>> loadIncomingShareAccounts({
  required List<StoredAccount> accounts,
  required IncomingShareConversationLoader conversations,
  required IncomingShareFileAcceptance acceptsFiles,
  required bool forFile,
  int concurrency = 4,
}) async {
  if (concurrency < 1) {
    throw RangeError.range(concurrency, 1, null, 'concurrency');
  }
  final result = List<IncomingShareAccount?>.filled(accounts.length, null);
  var next = 0;

  Future<void> worker() async {
    while (true) {
      final index = next++;
      if (index >= accounts.length) {
        return;
      }
      final account = accounts[index];
      final rooms = (await conversations(account.id))
          .where(
            (room) =>
                !room.isArchived &&
                ChatPostingAccess.fromCachedConversation(room).canPost,
          )
          .map(IncomingShareRoom.fromConversation)
          .toList(growable: false);
      if (rooms.isEmpty) {
        continue;
      }
      // Capabilities are per account, so one writable room is enough to ask.
      final accountAcceptsFiles =
          !forFile || await acceptsFiles(account.id, rooms.first.token);
      if (forFile && !accountAcceptsFiles) {
        continue;
      }
      result[index] = IncomingShareAccount(
        id: account.id,
        label: _accountLabel(account),
        rooms: rooms,
        account: account,
        acceptsFiles: accountAcceptsFiles,
      );
    }
  }

  await Future.wait(
    List<Future<void>>.generate(
      math.min(concurrency, accounts.length),
      (_) => worker(),
    ),
  );
  return result.nonNulls.toList(growable: false);
}

final class IncomingShareHost extends ConsumerStatefulWidget {
  const IncomingShareHost({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<IncomingShareHost> createState() => _IncomingShareHostState();
}

final class _IncomingShareHostState extends ConsumerState<IncomingShareHost> {
  IncomingShareCoordinator? _coordinator;
  StreamSubscription<void>? _subscription;
  AppLifecycleListener? _lifecycle;
  var _draining = false;

  @override
  void initState() {
    super.initState();
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }
    final coordinator = IncomingShareCoordinator(IncomingShareBridge());
    _coordinator = coordinator;
    _subscription = coordinator.shareAvailable.listen((_) => _scheduleDrain());
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(coordinator.refresh()),
    );
    unawaited(coordinator.start().then((_) => _scheduleDrain()));
  }

  void _scheduleDrain() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_drain());
    });
  }

  Future<void> _drain() async {
    final coordinator = _coordinator;
    if (_draining || coordinator == null || !mounted) return;
    // Nothing is shown over a locked app. This host now sits ABOVE the lock
    // gate so the platform channel stays registered while the app is locked —
    // it used to be unmounted with everything else, its handler deregistered,
    // and the share the system had already handed over was lost for good,
    // because the native side offers a launch share exactly once. Staying
    // mounted means the share is kept; this check means the picker, which
    // lists the person's conversations, still waits for the unlock.
    if (!ref.read(appLockControllerProvider).exposesApp) return;
    _draining = true;
    try {
      while (mounted) {
        final share = coordinator.takeNext();
        if (share == null) return;
        if (!mounted) return;
        await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) => IncomingShareTargetDialog(
            share: share,
            loadAccounts: () => _loadAccounts(forFile: share.file != null),
            send: (target) => _send(share, target),
          ),
        );
        if (!mounted) return;
        // Completed however the dialog closed, `null` included. The system
        // back button pops it with null, and skipping the completion left the
        // entry in the native inbox while this side had already remembered
        // its id — on iOS a stuck first entry blocks every later share.
        try {
          await coordinator.complete(share);
        } on Object {
          _showCompletionFailure();
        }
      }
    } finally {
      _draining = false;
    }
  }

  /// Whether [account] takes attachments, read from its own capabilities.
  /// A server that cannot be asked is treated as willing: refusing to offer it
  /// would be worse than the failure the send would report.
  Future<bool> _acceptsFiles(String accountId, String roomToken) async {
    try {
      final profile = await ref
          .read(chatAttachmentContextResolverProvider)
          .resolveProfile(
            accountId: AccountId.parse(accountId),
            roomToken: ConversationToken.parse(roomToken, path: r'$.roomToken'),
          );
      return profile.enabled;
    } on Object {
      return true;
    }
  }

  Future<List<IncomingShareAccount>> _loadAccounts({
    bool forFile = false,
  }) async {
    final repository = ref.read(accountRepositoryProvider);
    final accounts = await repository.listAccounts();
    return loadIncomingShareAccounts(
      accounts: accounts,
      forFile: forFile,
      conversations: (accountId) =>
          ref.read(conversationsProvider(accountId).future),
      acceptsFiles: _acceptsFiles,
    );
  }

  Future<void> _send(IncomingShare share, IncomingShareTarget target) async {
    final file = share.file;
    if (file == null) {
      await ref
          .read(chatServiceProvider)
          .sendText(
            accountId: target.accountId,
            roomToken: target.roomToken,
            message: share.text!,
          );
      return;
    }
    final sourceStore = await ref.read(attachmentSourceProvider.future);
    final source = await sourceStore.copyFromStream(
      stream: File(file.path).openRead(),
      mimeType: file.mimeType,
      displayName: file.displayName,
      expectedByteLength: file.byteLength,
    );
    var accepted = false;
    try {
      if (source.sha256.value != file.sha256) {
        throw const FormatException('Shared file changed before admission.');
      }
      final request = await ref
          .read(chatAttachmentContextResolverProvider)
          .resolve(
            accountId: AccountId.parse(target.accountId),
            roomToken: ConversationToken.parse(
              target.roomToken,
              path: r'$.roomToken',
            ),
            source: source,
            metadata: AttachmentMetadata(
              kind: AttachmentMessageKind.file,
              caption: share.text,
              replyTo: null,
              threadId: null,
              silent: false,
            ),
          );
      final service = await ref.read(attachmentServiceProvider.future);
      await service.enqueue(request);
      accepted = true;
    } finally {
      if (!accepted) await sourceStore.discard(source.handle);
    }
  }

  void _showCompletionFailure() {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).incomingShareCleanupFailed,
          ),
        ),
      );
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    unawaited(_subscription?.cancel());
    unawaited(_coordinator?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A share that arrived while the app was locked waits here; the unlock is
    // what releases it.
    ref.listen(appLockControllerProvider, (previous, next) {
      if (next.exposesApp && !(previous?.exposesApp ?? false)) {
        _scheduleDrain();
      }
    });
    return widget.child;
  }
}

String _accountLabel(StoredAccount account) {
  final server = Uri.tryParse(account.serverUrl)?.host;
  return server == null || server.isEmpty
      ? account.loginName
      : '${account.loginName} · $server';
}
