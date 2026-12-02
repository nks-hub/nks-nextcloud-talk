import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app_providers.dart';
import '../../data/app_database.dart';
import '../../l10n/generated/app_localizations.dart';
import '../chat/chat_posting_access.dart';
import '../conversations/conversation_avatar_widget.dart';
import 'incoming_share_bridge.dart';

final class IncomingShareTarget {
  const IncomingShareTarget({
    required this.accountId,
    required this.accountLabel,
    required this.roomToken,
    required this.roomLabel,
  });

  final String accountId;
  final String accountLabel;
  final String roomToken;
  final String roomLabel;
}

final class IncomingShareAccount {
  const IncomingShareAccount({
    required this.id,
    required this.label,
    required this.rooms,
    this.account,
    this.acceptsFiles = true,
  });

  final String id;
  final String label;
  final List<IncomingShareRoom> rooms;

  /// The stored row behind [id], carried so the picker can draw the real
  /// conversation avatars. Absent in tests, where the list is built by hand.
  final StoredAccount? account;

  /// Whether this account's server takes attachments at all. A Talk instance
  /// with `attachments.allowed: false` accepts text and refuses files, and
  /// offering a file target it will refuse only produces a failure after the
  /// user has already chosen.
  final bool acceptsFiles;
}

final class IncomingShareRoom {
  const IncomingShareRoom({
    required this.token,
    required this.label,
    this.conversation,
    this.subtitle,
  });

  factory IncomingShareRoom.fromConversation(CachedConversation room) {
    final name = room.displayName.trim();
    return IncomingShareRoom(
      token: room.token,
      label: name.isEmpty ? room.token : name,
      subtitle: room.lastMessageText?.trim(),
      conversation: room,
    );
  }

  final String token;
  final String label;

  /// The cached row behind [token]; see [IncomingShareAccount.account].
  final CachedConversation? conversation;

  /// What the conversation last carried, the same line the conversation list
  /// shows under the name.
  final String? subtitle;
}

final class IncomingShareTargetDialog extends StatefulWidget {
  const IncomingShareTargetDialog({
    required this.share,
    required this.loadAccounts,
    required this.send,
    super.key,
  });

  final IncomingShare share;
  final Future<List<IncomingShareAccount>> Function() loadAccounts;
  final Future<void> Function(IncomingShareTarget target) send;

  @override
  State<IncomingShareTargetDialog> createState() =>
      _IncomingShareTargetDialogState();
}

final class _IncomingShareTargetDialogState
    extends State<IncomingShareTargetDialog> {
  late Future<List<IncomingShareAccount>> _accounts = widget.loadAccounts();

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final file = widget.share.file;
    final text = widget.share.text?.trim() ?? '';
    return FutureBuilder<List<IncomingShareAccount>>(
      future: _accounts,
      builder: (context, snapshot) => _RecipientDialog<bool>(
        key: const Key('incoming-share-target-dialog'),
        title: strings.incomingShareTitle,
        preview: _SharePreview(
          text: file?.displayName ?? text,
          file: file != null,
          caption: file == null ? null : text,
          imagePath: file != null && file.mimeType.startsWith('image/')
              ? file.path
              : null,
        ),
        accounts: snapshot.data ?? const [],
        loading: snapshot.connectionState != ConnectionState.done,
        onRetry: snapshot.hasError
            ? () => setState(() {
                _accounts = widget.loadAccounts();
              })
            : null,
        emptyLabel: file == null
            ? strings.incomingShareNoTargets
            : strings.incomingShareNoFileTargets,
        shortcutId: widget.share.shortcutId,
        submit: (account, room) async {
          await widget.send(
            IncomingShareTarget(
              accountId: account.id,
              accountLabel: account.label,
              roomToken: room.token,
              roomLabel: room.label,
            ),
          );
          return true;
        },
      ),
    );
  }
}

final class ForwardTargetDialog extends ConsumerWidget {
  const ForwardTargetDialog({
    super.key,
    required this.account,
    required this.excludedToken,
    required this.text,
    this.filePath,
  });

  final StoredAccount account;
  final String excludedToken;
  final String text;
  final String? filePath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final rooms = ref.watch(conversationsProvider(account.id));
    return _RecipientDialog<CachedConversation>(
      key: const Key('chat-forward-sheet'),
      forwarding: true,
      title: strings.forwardMessageTitle,
      preview: _SharePreview(
        text: filePath?.split('/').last ?? text,
        file: filePath != null,
      ),
      accounts: [
        IncomingShareAccount(
          id: account.id,
          label: account.loginName,
          account: account,
          rooms: [
            for (final room
                in rooms.valueOrNull ?? const <CachedConversation>[])
              if (room.token != excludedToken &&
                  !room.isArchived &&
                  ChatPostingAccess.fromCachedConversation(room).canPost)
                IncomingShareRoom.fromConversation(room),
          ],
        ),
      ],
      loading: rooms.isLoading && !rooms.hasValue,
      onRetry: rooms.hasError && !rooms.hasValue
          ? () => ref.invalidate(conversationsProvider(account.id))
          : null,
      emptyLabel: strings.forwardNoConversations,
      submit: (account, room) async => room.conversation!,
    );
  }
}

typedef _Target = ({IncomingShareAccount account, IncomingShareRoom room});

final class _RecipientDialog<T> extends StatefulWidget {
  const _RecipientDialog({
    required super.key,
    required this.title,
    required this.preview,
    required this.accounts,
    required this.loading,
    required this.onRetry,
    required this.emptyLabel,
    required this.submit,
    this.forwarding = false,
    this.shortcutId,
  });

  final String title;
  final Widget preview;
  final List<IncomingShareAccount> accounts;
  final bool loading;
  final VoidCallback? onRetry;
  final String emptyLabel;
  final Future<T> Function(IncomingShareAccount, IncomingShareRoom) submit;
  final bool forwarding;
  final String? shortcutId;

  @override
  State<_RecipientDialog<T>> createState() => _RecipientDialogState<T>();
}

final class _RecipientDialogState<T> extends State<_RecipientDialog<T>> {
  final _query = TextEditingController();
  late String? _selectedId = widget.shortcutId;
  var _sending = false;
  var _failed = false;
  String get _prefix => widget.forwarding ? 'chat-forward' : 'incoming-share';

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _submit(_Target target) async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _failed = false;
    });
    try {
      final result = await widget.submit(target.account, target.room);
      if (mounted) Navigator.of(context).pop(result);
    } on Object catch (error, stack) {
      debugPrint('[share] send failed: $error');
      debugPrintStack(stackTrace: stack, maxFrames: 8);
      if (mounted) {
        setState(() {
          _sending = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final needle = _query.text.trim().toLowerCase();
    final entries =
        <({IncomingShareAccount account, IncomingShareRoom? room})>[];
    _Target? recipient;
    var total = 0;
    for (final account in widget.accounts) {
      var heading = widget.accounts.length > 1;
      for (final room in account.rooms) {
        total++;
        if (needle.isNotEmpty &&
            !room.label.toLowerCase().contains(needle) &&
            !account.label.toLowerCase().contains(needle)) {
          continue;
        }
        if (heading) {
          entries.add((account: account, room: null));
          heading = false;
        }
        entries.add((account: account, room: room));
        if ('${account.id}|${room.token}' == _selectedId) {
          recipient = (account: account, room: room);
        }
      }
    }
    final selected = recipient;
    final title = _header(theme, strings);
    final footer = _footer(theme, strings, selected);
    final top = <Widget>[
      widget.preview,
      if (total > 1) _search(strings, scheme),
      if (widget.loading)
        const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        )
      else if (widget.onRetry != null || entries.isEmpty)
        _empty(strings, scheme, total),
    ];
    return PopScope(
      canPop: !_sending,
      child: Dialog(
        alignment: narrow ? Alignment.bottomCenter : Alignment.center,
        insetPadding: EdgeInsets.symmetric(
          horizontal: narrow ? 6 : 24,
          vertical: narrow ? 6 : 20,
        ),
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 640),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // A keyboard or large type can leave too little height for fixed controls.
            final scrollAll =
                constraints.maxHeight <
                320 * MediaQuery.textScalerOf(context).scale(1);
            // Keep the search field at the same index while its keyboard opens.
            final intro = [scrollAll ? title : const SizedBox.shrink(), ...top];
            final showEntries = !widget.loading && widget.onRetry == null;
            final count = intro.length + (showEntries ? entries.length : 0);
            final list = ListView.builder(
              key: Key('$_prefix-room-list'),
              padding: const EdgeInsets.only(bottom: 6),
              shrinkWrap: total <= 4,
              itemCount: count + (scrollAll ? 1 : 0),
              itemBuilder: (context, index) {
                if (index < intro.length) return intro[index];
                if (index == count) return footer;
                return _buildRow(entries[index - intro.length], theme);
              },
            );
            return SizedBox(
              width: 520,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!scrollAll) title,
                  Flexible(
                    key: const ValueKey('target-list'),
                    fit: total > 4 ? FlexFit.tight : FlexFit.loose,
                    child: list,
                  ),
                  if (!scrollAll) footer,
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _header(ThemeData theme, AppLocalizations strings) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 10, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(widget.title, style: theme.textTheme.titleLarge),
            ),
          ),
          IconButton(
            key: Key('$_prefix-cancel'),
            tooltip: strings.cancel,
            onPressed: _sending ? null : () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }

  Widget _search(AppLocalizations strings, ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: TextField(
        key: Key('$_prefix-search'),
        controller: _query,
        enabled: !_sending,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: strings.incomingShareSearch,
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: _query.text.isEmpty
              ? null
              : IconButton(
                  tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                  icon: const Icon(Icons.clear_rounded),
                  onPressed: _sending ? null : () => setState(_query.clear),
                ),
          isDense: true,
          filled: true,
          fillColor: scheme.surfaceContainerHigh,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (_) => setState(() => _failed = false),
      ),
    );
  }

  Widget _empty(AppLocalizations strings, ColorScheme scheme, int total) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        children: [
          Icon(
            widget.onRetry != null
                ? Icons.cloud_off_outlined
                : Icons.forum_outlined,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(height: 8),
          Text(
            widget.onRetry != null
                ? strings.conversationActionErrorGeneric
                : total == 0
                ? widget.emptyLabel
                : strings.incomingShareNoMatches,
            key: widget.forwarding
                ? const Key('chat-forward-empty')
                : Key(
                    total == 0
                        ? 'incoming-share-no-targets'
                        : 'incoming-share-no-matches',
                  ),
            textAlign: TextAlign.center,
          ),
          if (widget.onRetry != null)
            TextButton(onPressed: widget.onRetry, child: Text(strings.retry)),
        ],
      ),
    );
  }

  Widget _footer(ThemeData theme, AppLocalizations strings, _Target? selected) {
    final scheme = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(height: 1),
        if (_failed)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Semantics(
              liveRegion: true,
              child: Text(
                strings.incomingShareSendFailed,
                key: Key('$_prefix-error'),
                style: TextStyle(color: scheme.error),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: selected == null
                    ? const SizedBox.shrink()
                    : Text(
                        widget.accounts.length > 1
                            ? '${selected.room.label}\n${selected.account.label}'
                            : selected.room.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge,
                      ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.icon(
                    key: Key('$_prefix-send'),
                    onPressed:
                        _sending ||
                            widget.loading ||
                            widget.onRetry != null ||
                            selected == null
                        ? null
                        : () => _submit(selected),
                    icon: _sending
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            widget.forwarding
                                ? Icons.forward_rounded
                                : Icons.send_rounded,
                            size: 18,
                          ),
                    label: Text(
                      widget.forwarding
                          ? strings.messageActionForward
                          : strings.incomingShareSend,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRow(
    ({IncomingShareAccount account, IncomingShareRoom? room}) entry,
    ThemeData theme,
  ) {
    final scheme = theme.colorScheme;
    final room = entry.room;
    if (room == null) {
      return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 4),
        child: Text(
          entry.account.label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      );
    }
    final id = '${entry.account.id}|${room.token}';
    final chosen = id == _selectedId;
    final account = entry.account.account;
    final conversation = room.conversation;
    final label = room.label.trim();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      child: Material(
        color: chosen ? scheme.secondaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          key: widget.forwarding
              ? Key('chat-forward-conversation-${room.token}')
              : Key('incoming-share-room-${entry.account.id}-${room.token}'),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12),
          selected: chosen,
          selectedColor: scheme.onSecondaryContainer,
          enabled: !_sending,
          leading: ExcludeSemantics(
            child: account != null && conversation != null
                ? ConversationAvatar(
                    account: account,
                    conversation: conversation,
                    radius: 21,
                  )
                : CircleAvatar(
                    child: Text(
                      label.isEmpty
                          ? '?'
                          : label.characters.first.toUpperCase(),
                    ),
                  ),
          ),
          title: Text(room.label, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: room.subtitle?.isNotEmpty == true
              ? Text(
                  room.subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : null,
          trailing: Icon(
            chosen
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 20,
            color: chosen ? scheme.primary : scheme.outlineVariant,
          ),
          onTap: _sending
              ? null
              : () {
                  FocusScope.of(context).unfocus();
                  setState(() {
                    _selectedId = id;
                    _failed = false;
                  });
                },
        ),
      ),
    );
  }
}

final class _SharePreview extends StatelessWidget {
  const _SharePreview({
    required this.text,
    required this.file,
    this.caption,
    this.imagePath,
  });

  final String text;
  final bool file;
  final String? caption;
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final strings = AppLocalizations.of(context);
    final uri = Uri.tryParse(text);
    final link =
        !file &&
        uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
    final path = imagePath;
    final icon = Icon(
      file
          ? Icons.insert_drive_file_outlined
          : link
          ? Icons.link_rounded
          : Icons.format_quote_rounded,
      color: scheme.onPrimaryContainer,
    );
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Container(
              width: 44,
              height: 44,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: path == null
                  ? icon
                  : Image(
                      image: ResizeImage(
                        FileImage(File(path)),
                        width: 144,
                        height: 144,
                        policy: ResizeImagePolicy.fit,
                      ),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => icon,
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text.isEmpty
                      ? (file
                            ? strings.incomingShareFile
                            : strings.incomingShareText)
                      : text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
                if (caption?.isNotEmpty == true)
                  Text(
                    caption!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
