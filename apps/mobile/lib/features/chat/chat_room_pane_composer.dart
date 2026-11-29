part of 'chat_room_pane.dart';

extension _ChatRoomPaneComposer on _ChatRoomPaneState {
  void _restoreComposerFocusAfterResume() {
    if (!mounted || !context.sendsOnEnter) return;
    final key = _key;
    final generation = ++_composerFocusGeneration;
    final focusManager = FocusManager.instance;
    final focusAtResume = focusManager.primaryFocus;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          generation != _composerFocusGeneration ||
          key != _key ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
          !context.sendsOnEnter ||
          !_readerIsActive() ||
          !ChatPostingAccess.fromCachedConversation(
            _readLiveConversation(),
          ).canPost ||
          _composerFocusNode.context == null ||
          !_composerFocusNode.canRequestFocus ||
          _composerFocusNode.hasFocus) {
        return;
      }
      focusManager.applyFocusChangesIfNeeded();
      // Somebody choosing a different focus between the resume and this frame
      // keeps it. A SCOPE holding the primary focus is not somebody: while the
      // window is away the manager drops focus to the root scope and puts it
      // back on the route's scope when the window returns, which is not a
      // choice and used to block every restore where nothing had been focused.
      // Measured on a real Windows minimize/restore: root scope at resume,
      // navigator scope one frame later. A scope that does not contain the
      // composer - a dialog's, a covering route's - is still a hard stop.
      final focusNow = focusManager.primaryFocus;
      if (focusNow != focusAtResume &&
          !(focusNow is FocusScopeNode &&
              focusNow.descendants.contains(_composerFocusNode))) {
        return;
      }
      final focusedContext = focusManager.primaryFocus?.context;
      if (focusedContext != null &&
          (focusedContext.widget is EditableText ||
              focusedContext.findAncestorWidgetOfExactType<EditableText>() !=
                  null)) {
        return;
      }
      _composerFocusNode.requestFocus();
    });
  }

  /// Starts the next live round now when the loop is between two.
  ///
  /// Never a restart: the running long poll delivers what was just posted by
  /// itself, and closing the binding to open a new one left the room
  /// receiving nothing while it rebound.
  void _nudgeLiveSync() => _syncLoop?.wake();

  Future<void> _openPollComposer() async {
    if (_sending || _isReadOnlyNow()) {
      return;
    }
    final key = (
      accountId: widget.account.id,
      roomToken: widget.conversation.token,
      threadId: widget.threadId,
    );
    final sender = ref.read(pollServiceProvider);
    bool current() =>
        mounted &&
        widget.account.id == key.accountId &&
        widget.conversation.token == key.roomToken &&
        widget.threadId == key.threadId;
    final created = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) =>
          PollComposerDialog(sender: sender, roomKey: key, isCurrent: current),
    );
    if (created == true && current()) {
      _nudgeLiveSync();
    }
  }

  Future<void> _shareCurrentLocation() async {
    if (_sending || _isReadOnlyNow()) {
      return;
    }
    final targetKey = _key;
    final threadId = _currentThreadContext?.networkThreadId;
    if (targetKey.threadId != null && threadId == null) {
      return;
    }
    final generation = ++_sendGeneration;
    final strings = AppLocalizations.of(context);
    try {
      final position = await ref.read(currentLocationSourceProvider).current();
      if (!mounted || !_isCurrentSendScope(targetKey, generation)) {
        return;
      }
      final latitude = position.latitude.toStringAsFixed(6);
      final longitude = position.longitude.toStringAsFixed(6);
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          key: const Key('location-share-confirmation'),
          title: Text(strings.locationConfirmTitle),
          // Large text can make the body taller than the screen; without this
          // the actions are pushed off the bottom and the dialog cannot be
          // answered at all.
          scrollable: true,
          content: Text(strings.locationCoordinates(latitude, longitude)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(strings.cancel),
            ),
            FilledButton(
              key: const Key('location-share-submit'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(strings.shareLocation),
            ),
          ],
        ),
      );
      if (confirmed != true || !_isCurrentSendScope(targetKey, generation)) {
        return;
      }
      // Only the request holds the composer. Waiting for a position fix or
      // for the answer to the dialog used to block text sends as well.
      _update(() => _sending = true);
      await ref
          .read(locationShareServiceProvider)
          .share(
            accountId: targetKey.accountId,
            roomToken: targetKey.roomToken,
            position: position,
            name: strings.sharedLocationDefaultName,
            threadId: threadId,
          );
      if (!_isCurrentSendScope(targetKey, generation)) {
        return;
      }
      _nudgeLiveSync();
      _showLocationSnackBar(strings.locationShared);
    } on CurrentLocationException catch (error) {
      if (_isCurrentSendScope(targetKey, generation)) {
        final message = switch (error.code) {
          CurrentLocationError.servicesDisabled =>
            strings.locationServicesDisabled,
          CurrentLocationError.permissionDenied =>
            strings.locationPermissionDenied,
          CurrentLocationError.permissionDeniedForever =>
            strings.locationPermissionDeniedForever,
          CurrentLocationError.unavailable => strings.locationUnavailable,
        };
        _showLocationSnackBar(
          message,
          action: error.code == CurrentLocationError.permissionDeniedForever
              ? SnackBarAction(
                  label: strings.openAppSettings,
                  onPressed: () => unawaited(
                    _openLocationAppSettings(targetKey, generation),
                  ),
                )
              : null,
        );
      }
    } on LocationShareException catch (error) {
      if (_isCurrentSendScope(targetKey, generation)) {
        _showLocationSnackBar(
          error.code == LocationShareError.ambiguous
              ? strings.locationShareAmbiguous
              : strings.locationShareFailed,
        );
      }
    } on Object {
      if (_isCurrentSendScope(targetKey, generation)) {
        _showLocationSnackBar(strings.locationShareFailed);
      }
    } finally {
      if (_isCurrentSendScope(targetKey, generation)) {
        _update(() => _sending = false);
      }
    }
  }

  /// Shares a place chosen on the map, which needs no location permission.
  Future<void> _pickLocationOnMap() async {
    if (_sending || _isReadOnlyNow()) {
      return;
    }
    final targetKey = _key;
    final threadId = _currentThreadContext?.networkThreadId;
    if (targetKey.threadId != null && threadId == null) {
      return;
    }
    final generation = ++_sendGeneration;
    final strings = AppLocalizations.of(context);
    try {
      final picked = await Navigator.of(context).push<LocationPickerResult>(
        MaterialPageRoute<LocationPickerResult>(
          settings: const RouteSettings(name: '/chat/location-picker'),
          builder: (_) => const LocationPickerScreen(),
        ),
      );
      if (picked == null || !_isCurrentSendScope(targetKey, generation)) {
        return;
      }
      _update(() => _sending = true);
      await ref
          .read(locationShareServiceProvider)
          .share(
            accountId: targetKey.accountId,
            roomToken: targetKey.roomToken,
            position: SharedPosition(picked.latitude, picked.longitude),
            name: picked.name,
            threadId: threadId,
          );
      if (!_isCurrentSendScope(targetKey, generation)) {
        return;
      }
      _nudgeLiveSync();
      _showLocationSnackBar(strings.locationShared);
    } on LocationShareException catch (error) {
      if (_isCurrentSendScope(targetKey, generation)) {
        _showLocationSnackBar(
          error.code == LocationShareError.ambiguous
              ? strings.locationShareAmbiguous
              : strings.locationShareFailed,
        );
      }
    } on Object {
      if (_isCurrentSendScope(targetKey, generation)) {
        _showLocationSnackBar(strings.locationShareFailed);
      }
    } finally {
      if (_isCurrentSendScope(targetKey, generation)) {
        _update(() => _sending = false);
      }
    }
  }

  Future<void> _pickRemoteFile() async {
    if (_sending || _isReadOnlyNow()) {
      return;
    }
    final targetKey = _key;
    final strings = AppLocalizations.of(context);
    final result = await Navigator.of(context).push<RemoteFilePickerResult>(
      MaterialPageRoute<RemoteFilePickerResult>(
        // Named like every other pushed route: the navigator observers report
        // nothing for a route without one, so an unnamed screen is invisible
        // to the diagnostics that exist to say where people got stuck.
        settings: const RouteSettings(name: '/chat/remote-file'),
        builder: (_) => RemoteFilePickerScreen(
          accountId: targetKey.accountId,
          roomToken: targetKey.roomToken,
        ),
      ),
    );
    if (result == null || !mounted || targetKey != _key) {
      return;
    }
    if (result == RemoteFilePickerResult.shared) {
      // The server posts the share into the room itself, so the message
      // arrives with the room's own live sync.
      _nudgeLiveSync();
    }
    _showLocationSnackBar(switch (result) {
      RemoteFilePickerResult.shared => strings.remoteFilesShared,
      RemoteFilePickerResult.forbidden => strings.remoteFilesShareForbidden,
      RemoteFilePickerResult.signInRequired => strings.remoteFilesSignInAgain,
      RemoteFilePickerResult.failed => strings.remoteFilesShareFailed,
    });
  }

  Future<void> _openLocationAppSettings(
    ChatRoomProviderKey targetKey,
    int generation,
  ) async {
    if (!_isCurrentSendScope(targetKey, generation)) {
      return;
    }
    final failureMessage = AppLocalizations.of(context).openAppSettingsFailed;
    try {
      final opened = await ref.read(appSettingsOpenerProvider).open();
      if (!opened && _isCurrentSendScope(targetKey, generation)) {
        _showLocationSnackBar(failureMessage);
      }
    } on Object {
      if (_isCurrentSendScope(targetKey, generation)) {
        _showLocationSnackBar(failureMessage);
      }
    }
  }

  void _showLocationSnackBar(String message, {SnackBarAction? action}) {
    if (Scaffold.maybeOf(context) == null) {
      return;
    }
    ScaffoldMessenger.maybeOf(
      context,
    )?.showSnackBar(SnackBar(content: Text(message), action: action));
  }

  Future<void> _openSendOptions({
    required bool canSendSilently,
    required bool canSchedule,
  }) {
    if (!canSendSilently && !canSchedule) {
      return Future<void>.value();
    }
    final strings = AppLocalizations.of(context);
    return showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          key: const Key('send-options-sheet'),
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canSendSilently)
              ListTile(
                key: const Key('toggle-silent-send'),
                leading: Icon(
                  _silentSend
                      ? Icons.notifications_off
                      : Icons.notifications_outlined,
                ),
                title: Text(
                  _silentSend ? strings.silentSendOn : strings.silentSendOff,
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  if (mounted) {
                    _update(() => _silentSend = !_silentSend);
                  }
                },
              ),
            if (canSchedule)
              ListTile(
                key: const Key('schedule-message'),
                leading: const Icon(Icons.schedule_send_outlined),
                title: Text(strings.scheduleMessage),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  unawaited(_scheduleMessage());
                },
              ),
          ],
        ),
      ),
    );
  }

  void _startReply(CachedChatMessage message) {
    if (_isReadOnlyNow() ||
        message.systemMessage.isNotEmpty ||
        message.deleted) {
      return;
    }
    _update(() => _replyTo = message);
    _scheduleDraftSave();
    // Choosing a message to answer is the start of typing; without the focus
    // the reply banner sat there and the keyboard had to be summoned by a
    // second tap.
    _composerFocusNode.requestFocus();
  }

  void _cancelComposerReply() {
    _update(() => _replyTo = null);
    _scheduleDraftSave();
  }

  Future<void> _send() async {
    final returning = _returningDraft;
    if (returning != null &&
        returning.key == _key &&
        returning.text == _composer.text) {
      if (!await returning.done ||
          !mounted ||
          returning.key != _key ||
          returning.text != _composer.text) {
        return;
      }
    }
    if (_sending || _isReadOnlyNow()) {
      return;
    }
    if (_pendingSticker case final Uint8List sticker) {
      await _uploadSticker(sticker);
      return;
    }
    // A file waiting in the composer goes out on this tap, with the field's
    // text as its caption; the caption is cleared once admission took it.
    if (_mediaComposerController.hasPreparedAttachment) {
      await _mediaComposerController.sendPreparedAttachment();
      return;
    }
    final message = _composer.text.trim();
    if (message.isEmpty) {
      return;
    }
    final reply = _replyTo;
    if (reply != null && identical(reply, _restoredQuote)) {
      final key = _key;
      final current = await _draftStore?.getMessage(
        accountId: key.accountId,
        roomToken: key.roomToken,
        messageId: reply.messageId,
      );
      if (!mounted ||
          key != _key ||
          _composer.text.trim() != message ||
          !identical(_replyTo, reply)) {
        return;
      }
      if (current == null || !current.canQuoteIn(key.threadId)) {
        _showLocationSnackBar(
          AppLocalizations.of(context).draftHandoffMissingQuote,
        );
        return;
      }
    }
    await _sendMessage(message, clearComposer: true);
  }

  /// Sends the conversation's quick emoji as an ordinary message. A file that
  /// is waiting in the composer still wins, exactly as it does for the send
  /// button the emoji replaces.
  ///
  /// [sizeStep] is the enlargement picked by holding the button; null is the
  /// ordinary size.
  Future<void> _sendQuickEmoji(String emoji, {int? sizeStep}) async {
    if (_pendingSticker != null ||
        _mediaComposerController.hasPreparedAttachment ||
        _composer.text.trim().isNotEmpty) {
      await _send();
      return;
    }
    await _sendMessage(emoji, clearComposer: false, emojiSizeStep: sizeStep);
  }

  Future<void> _sendMessage(
    String message, {
    required bool clearComposer,
    ChatRoomProviderKey? expectedKey,
    int? emojiSizeStep,
  }) async {
    final targetKey = _key;
    if (expectedKey != null && expectedKey != targetKey) {
      return;
    }
    if (message.isEmpty || _isReadOnlyNow()) {
      return;
    }
    final threadContext = _currentThreadContext;
    if (targetKey.threadId != null && threadContext == null) {
      _update(() => _localError = ChatServiceError.invalidResponse);
      return;
    }
    final rootReply = _replyTo;
    final generation = _textSendGeneration;
    // Emptied before the request, not after it. Clearing on the way back
    // compared the whole field against the sent text, so typing the next line
    // while the send was in flight left the sent one sitting in the composer.
    // At this instant the field holds exactly what is being sent, so nothing
    // the user has typed since can be thrown away.
    final String? sentDraft = clearComposer ? _composer.text : null;
    final recovery = _composerDrafts;
    final service = ref.read(chatServiceProvider);
    final silent = _silentSend;
    final draft = sentDraft == null
        ? null
        : RefusedTextDraft(
            draftId: const Uuid().v4(),
            accountId: targetKey.accountId,
            roomToken: targetKey.roomToken,
            threadId: targetKey.threadId,
            replyTo: rootReply?.messageId,
            silent: silent,
            message: sentDraft,
            createdAtMillis: DateTime.now().millisecondsSinceEpoch,
          );
    final handoffGeneration = _handoff.generation(targetKey.accountId);
    final shared = draft == null
        ? null
        : _handoff.stage(
            targetKey,
            draft.message,
            rootReply?.messageId,
            sendingDraftId: draft.draftId,
          );
    shared?.ignore();
    if (draft != null) recovery.begin(draft);
    if (clearComposer) {
      _composer.clear();
      // The picker was a means of composing this message; keeping it open
      // after the send left the timeline half-covered by a panel nobody asked
      // for a second time.
      _closeEmojiPicker();
    }
    // Taken off the banner with the text, so the next line typed before this
    // one is admitted is not a second reply to the same message.
    if (rootReply != null && _replyTo?.messageId == rootReply.messageId) {
      _update(() => _replyTo = null);
    }
    // Shown at once: admission waits for the server and for every earlier
    // line, and a line that vanished from the field with nothing in its place
    // read as lost. The outbox stays the only record of what is sent.
    final provisional = _ProvisionalSend(
      id: ++_provisionalCounter,
      key: targetKey,
      message: message,
      knownOperationIds: {
        for (final operation
            in ref.read(textSendOperationsProvider(targetKey)).valueOrNull ??
                const <StoredTextSendOperation>[])
          operation.operationId,
      },
      emojiSizeStep: emojiSizeStep,
    );
    _update(() {
      if (rootReply != null) {
        _replyTargets.add(rootReply.messageId);
      }
      _provisionalSends.add(provisional);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToNewest());
    // Not held by _sending: a send is a queue entry, not a mode of the
    // composer. Calls reach the service in tap order and its admission lane
    // keeps that order, so the next line can be sent while this one waits.
    final String operationId;
    try {
      operationId = await service.sendText(
        accountId: targetKey.accountId,
        roomToken: targetKey.roomToken,
        message: message,
        silent: silent,
        recoverableDraft: draft == null
            ? null
            : (
                id: draft.draftId,
                checkpoint: recovery.checkpoint(draft, fromComposer: true),
              ),
        threadId: targetKey.threadId,
        replyTo: rootReply?.messageId,
        emojiSizeStep: emojiSizeStep,
      );
    } on Object catch (failure) {
      final current = _isCurrentTextSendScope(targetKey, generation);
      final error = failure is ChatServiceException
          ? failure.code
          : ChatServiceError.invalidResponse;
      if (mounted) {
        _update(() {
          if (draft == null && current) {
            provisional.failed = true;
          } else {
            _provisionalSends.remove(provisional);
          }
          if (current) _localError = error;
        });
      }
      if (current && draft != null) {
        await _returnPlainDraft(draft, targetKey, generation);
      }
      return;
    } finally {
      if (draft != null) recovery.end(draft.draftId);
    }
    if (shared != null) {
      unawaited(_removeAdmittedDraft(targetKey, shared, handoffGeneration));
    }
    if (mounted) {
      _update(() => provisional.operationId = operationId);
    }
    if (!_isCurrentTextSendScope(targetKey, generation)) {
      return;
    }
    await _scrollToNewest();
    if (_isCurrentTextSendScope(targetKey, generation)) {
      _update(() => _localError = null);
    }
  }

  Future<void> _scrollToNewest() async {
    if (mounted && _scrollController.hasClients) {
      await _scrollController.animateTo(
        _newestOffset(_scrollController.position),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    }
  }

  bool _isCurrentSendScope(ChatRoomProviderKey targetKey, int generation) {
    return mounted && generation == _sendGeneration && targetKey == _key;
  }

  bool _isCurrentTextSendScope(ChatRoomProviderKey targetKey, int generation) {
    return mounted && generation == _textSendGeneration && targetKey == _key;
  }

  /// Opens the emoji panel above the compose row, or closes it again.
  ///
  /// It used to be a modal bottom sheet, which covered most of the screen
  /// including the line being typed into. The panel takes the space the
  /// keyboard would use instead, so the composer and the last messages stay
  /// visible while picking.
  void _toggleEmojiPicker() {
    if (_sending || _isReadOnlyNow()) {
      return;
    }
    if (_emojiPickerPending) {
      _emojiPickerPending = false;
      return;
    }
    if (context.sendsOnEnter) {
      _composerFocusNode.requestFocus();
    } else if (!_emojiPickerOpen) {
      FocusManager.instance.primaryFocus?.unfocus();
      if (View.of(context).viewInsets.bottom > 0) {
        _emojiPickerPending = true;
        return;
      }
    }
    _update(() => _emojiPickerOpen = !_emojiPickerOpen);
  }

  void _closeEmojiPicker() {
    _emojiPickerPending = false;
    if (_emojiPickerOpen) {
      if (context.sendsOnEnter) {
        _composerFocusNode.requestFocus();
      }
      _update(() => _emojiPickerOpen = false);
    }
  }

  void _insertEmoji(EmojiChoice choice) {
    if (!mounted || _isReadOnlyNow()) {
      _closeEmojiPicker();
      return;
    }
    // Picking keeps the panel open: people reach for several in a row, and
    // closing after each one made every extra emoji cost a reopen.
    if (!insertComposerText(_composer, choice.glyph)) {
      _showComposerLimitError();
    }
  }

  /// Sends a paste that does not fit in one message as a text file waiting
  /// in the composer, `.md` when it reads as Markdown.
  void _attachOversizedPaste(String text) {
    final file = pastedTextFile(text);
    final now = DateTime.now();
    String two(int value) => value.toString().padLeft(2, '0');
    final name =
        'text-${now.year}${two(now.month)}${two(now.day)}'
        '-${two(now.hour)}${two(now.minute)}${two(now.second)}'
        '.${file.extension}';
    unawaited(() async {
      final attached = await _mediaComposerController.attachImageBytes(
        Uint8List.fromList(utf8.encode(text)),
        mimeType: file.mimeType,
        displayName: name,
      );
      if (!attached && mounted) {
        _showLocationSnackBar(
          AppLocalizations.of(context).pastedTextAttachFailed,
        );
      }
    }());
  }

  void _applyComposerFormat(ComposerFormat format) {
    if (!mounted || _isReadOnlyNow()) {
      return;
    }
    final next = formatComposerSelection(_composer.value, format);
    if (next.text.characters.length > composerMaximumCharacters) {
      _showComposerLimitError();
      return;
    }
    _composer.value = next;
    _composerFocusNode.requestFocus();
  }

  void _showComposerLimitError() {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).messageTooLong)),
      );
  }

  void _handleMediaReplyDurablyAccepted(int messageId) {
    if (!mounted || widget.threadId != null) {
      return;
    }
    final current = _replyTo;
    if (current == null ||
        current.messageId != messageId ||
        current.accountId != widget.account.id ||
        current.roomToken != widget.conversation.token ||
        (current.threadId != null && current.threadId != current.messageId)) {
      return;
    }
    _update(() {
      final latest = _replyTo;
      if (latest?.messageId == messageId &&
          latest?.accountId == widget.account.id &&
          latest?.roomToken == widget.conversation.token) {
        _replyTo = null;
      }
    });
  }

  Future<void> _confirmResend(StoredTextSendOperation operation) async {
    final strings = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('duplicate-risk-dialog'),
        title: Text(strings.duplicateRiskTitle),
        // Large text can make the body taller than the screen; without this
        // the actions are pushed off the bottom and the dialog cannot be
        // answered at all.
        scrollable: true,
        content: Text(strings.duplicateRiskBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            key: const Key('confirm-duplicate-risk'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.confirmResend),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    try {
      await ref
          .read(chatServiceProvider)
          .resendText(
            accountId: widget.account.id,
            roomToken: widget.conversation.token,
            operationId: operation.operationId,
          );
      if (mounted) {
        _update(() => _localError = null);
      }
    } on ChatServiceException catch (error) {
      if (mounted) {
        _update(() => _localError = error.code);
      }
    } on Object {
      if (mounted) {
        _update(() => _localError = ChatServiceError.invalidResponse);
      }
    }
  }

  /// Drops a pending send. The service refuses operations whose body may
  /// already have reached the server; those keep their bubble and the user is
  /// told why, because silently hiding one would hide a message that exists.
  Future<void> _cancelPending(StoredTextSendOperation operation) async {
    for (final provisional in _provisionalSends) {
      if (operation.operationId ==
          '$_provisionalOperationPrefix${provisional.id}') {
        _update(() => _provisionalSends.remove(provisional));
        return;
      }
    }
    final strings = AppLocalizations.of(context);
    bool cancelled;
    try {
      cancelled = await ref
          .read(chatServiceProvider)
          .cancelText(
            accountId: widget.account.id,
            roomToken: widget.conversation.token,
            operationId: operation.operationId,
          );
    } on Object {
      cancelled = false;
    }
    if (!mounted || cancelled) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(strings.outboxCancelAmbiguous)));
  }

  /// Opens the thread [message] belongs to. A reply carries the same
  /// "N replies" chip as the root, so the root is looked up for it.
  Future<void> _openThread(CachedChatMessage message) async {
    if (widget.threadId != null || message.messageId < 1) {
      return;
    }
    var root = message;
    final threadId = message.threadId;
    if (threadId != null && threadId > 0 && threadId != message.messageId) {
      Future<CachedChatMessage?> cachedRoot() => ref
          .read(chatRepositoryProvider)
          .getMessage(
            accountId: widget.account.id,
            roomToken: widget.conversation.token,
            messageId: threadId,
          );
      var cached = await cachedRoot();
      if (cached == null && mounted) {
        // An old root can lie beyond the cached history; fetch just it.
        try {
          await ref
              .read(chatServiceProvider)
              .refreshMessage(
                accountId: widget.account.id,
                roomToken: widget.conversation.token,
                messageId: threadId,
              );
        } on Object {
          // Offline or refused: the chip stays without effect.
        }
        if (mounted) {
          cached = await cachedRoot();
        }
      }
      if (cached == null || !mounted) {
        return;
      }
      root = cached;
    }
    final threadContext = ChatThreadContext.fromCachedRoot(
      accountId: widget.account.id,
      roomToken: widget.conversation.token,
      root: root,
    );
    if (threadContext == null) {
      return;
    }
    unawaited(
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/chat/thread'),
          builder: (context) => ChatThreadScreen(
            account: widget.account,
            conversation: widget.conversation,
            threadContext: threadContext,
          ),
        ),
      ),
    );
  }

  /// Empties the same room's field once its current text leaves as a caption.
  void _clearConsumedCaption(ChatRoomProviderKey owner, String caption) {
    if (!mounted || owner != _key || _composer.text.trim() != caption) {
      return;
    }
    _composer.clear();
  }
}
