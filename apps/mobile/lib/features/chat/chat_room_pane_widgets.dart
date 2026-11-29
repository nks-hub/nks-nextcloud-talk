part of 'chat_room_pane.dart';

/// Talk's `roomType` for a one-to-one conversation.
const int _oneToOneRoomType = 1;

/// Keeps a desktop conversation readable without narrowing phones or split
/// windows.
const double _chatContentMaxWidth = 920;

extension _ChatRoomPaneJumpLifecycle on _ChatRoomPaneState {
  void _updateJumpTarget(int? previousMessageId) {
    final target = widget.jumpToMessageId;
    if (target == null || target == previousMessageId) return;

    final key = _key;
    final generation = ++_jumpGeneration;
    _pendingJumpMessageId = target;
    _jumpDeferred = false;
    if (!_initialAttemptFinished) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isCurrentJump(key, generation)) _startPendingJump();
    });
  }

  void _resetJumpForScope() {
    _jumpGeneration++;
    _jumpInProgress = false;
    _jumpFetching = false;
    _jumpProgress = null;
    _jumpDeferred = false;
    _highlightTimer?.cancel();
    _leaveIsland();
    _highlightTimer = null;
    _jumpTargetId = null;
    _highlightedMessageId = null;
    _pendingJumpMessageId = widget.jumpToMessageId;
  }
}

final class ChatThreadScreen extends ConsumerWidget {
  const ChatThreadScreen({
    super.key,
    required this.account,
    required this.conversation,
    required this.threadContext,
    this.jumpToMessageId,
    this.searchNavigation,
  });

  final StoredAccount account;
  final CachedConversation conversation;
  final ChatThreadContext threadContext;
  final int? jumpToMessageId;
  final PreferredSizeWidget? searchNavigation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final threadId = threadContext.rootMessageId;
    final key = (
      accountId: threadContext.accountId,
      roomToken: threadContext.roomToken,
      threadId: threadId,
    );
    final messages = ref.watch(chatMessagesProvider(key)).valueOrNull;
    final root = messages == null ? null : _findRoot(messages, threadId);
    final liveThreadContext = root == null
        ? null
        : ChatThreadContext.fromCachedRoot(
            accountId: threadContext.accountId,
            roomToken: threadContext.roomToken,
            root: root,
          );
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      key: Key('chat-thread-screen-$threadId'),
      appBar: AppBar(
        bottom: searchNavigation,
        // Two lines of text outgrow the stock 56 dp bar as soon as the text
        // is scaled, so the bar grows with it. AppBar stops scaling its title
        // at 1.34, and so does this.
        toolbarHeight: math.max(
          kToolbarHeight,
          MediaQuery.textScalerOf(
            context,
          ).clamp(maxScaleFactor: 1.34).scale(48),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              liveThreadContext?.isNamed == true
                  ? liveThreadContext!.title!
                  : AppLocalizations.of(context).thread,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              conversation.displayName,
              key: Key('chat-thread-room-$threadId'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: ChatBackgroundSurface(
          accountId: account.id,
          roomToken: conversation.token,
          sharedSettings: ownTalkConversationCanShare(
            roomType: conversation.roomType,
            rawJson: conversation.rawJson,
          ),
          child: ChatRoomPane(
            account: account,
            conversation: conversation,
            threadId: threadId,
            threadContext: liveThreadContext,
            jumpToMessageId: jumpToMessageId,
          ),
        ),
      ),
    );
  }

  CachedChatMessage? _findRoot(List<CachedChatMessage> messages, int threadId) {
    for (final message in messages) {
      if (message.messageId == threadId) {
        return message;
      }
    }
    return null;
  }
}

final class ChatRoomPane extends ConsumerStatefulWidget {
  const ChatRoomPane({
    super.key,
    required this.account,
    required this.conversation,
    this.showHeader = false,
    this.threadId,
    this.threadContext,
    this.jumpToMessageId,
    this.incomingMessageAnnouncementController,
  }) : assert(threadId == null || threadId > 0),
       assert(threadContext == null || threadId != null),
       assert(jumpToMessageId == null || jumpToMessageId > 0);

  final StoredAccount account;
  final CachedConversation conversation;
  final bool showHeader;
  final int? threadId;
  final ChatThreadContext? threadContext;

  @visibleForTesting
  final IncomingMessageAnnouncementController?
  incomingMessageAnnouncementController;

  /// A message to reveal once the first synchronization settles, instead of
  /// opening at the newest message. Used by message search and by tapping a
  /// quoted original.
  final int? jumpToMessageId;

  @override
  ConsumerState<ChatRoomPane> createState() => _ChatRoomPaneState();
}
