part of 'photo_notes.dart';

String _signature(
  BuildContext context,
  Map<String, String> names,
  _PhotoEntry entry,
) {
  final name = names['actor:users:${entry.author}'] ?? entry.author;
  final written = entry.createdAt;
  if (written == null) return name;
  final at = DateTime.fromMillisecondsSinceEpoch(written * 1000);
  final dates = MaterialLocalizations.of(context);
  final time = dates.formatTimeOfDay(
    TimeOfDay.fromDateTime(at),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  return '$name · ${dates.formatShortDate(at)} $time';
}

extension _PhotoPanel on _PhotoNotesScreenState {
  Widget _panel(
    BuildContext context,
    Map<String, String> names,
    Widget? composer,
  ) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final pin = _pin;
    final error = _writeError ?? _error;
    if (_image == null) {
      if (error == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.image_not_supported_outlined,
                size: 40,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(switch (error) {
                409 => s.photoChanged,
                404 => s.photoNoAccess,
                _ => s.roomToolLoadFailure,
              }, textAlign: TextAlign.center),
              for (final draft in _drafts.values) _keptText(context, draft),
              TextButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: Text(s.photoLoadAgain),
              ),
            ],
          ),
        ),
      );
    }
    if (_opening && error == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final notice = error != null
        ? error == 422
              ? s.photoNotesFull
              : _writeError != null
              ? s.photoSendFailed
              : s.photoSyncFailed
        : !_canEdit
        ? s.readOnlyConversation
        : null;
    final hint = _placing ? s.photoPickPoint : s.photoMovePin;
    Widget banner(String text, {required bool tight}) => Material(
      color: error == null
          ? colors.surfaceContainerHigh
          : colors.errorContainer,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: tight ? 0 : 6),
        child: Row(
          children: [
            Icon(
              error == null ? Icons.lock_outline : Icons.info_outline,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodySmall,
                maxLines: tight ? 1 : 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
    return Column(
      children: [
        // The composer keeps its height above a keyboard. The rest gets what
        // is left, which on a phone held sideways is a single line.
        Flexible(
          fit: _adding ? FlexFit.loose : FlexFit.tight,
          child: LayoutBuilder(
            builder: (context, box) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (notice != null)
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: box.maxHeight),
                    child: SingleChildScrollView(
                      primary: false,
                      child: banner(notice, tight: box.maxHeight < 48),
                    ),
                  ),
                if (_adding && notice == null)
                  Flexible(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                        child: Row(
                          children: [
                            Icon(
                              Icons.add_location_alt_outlined,
                              color: colors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                hint,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (!_adding)
                  Expanded(
                    child: _opening
                        ? const Center(child: CircularProgressIndicator())
                        : pin == null
                        ? _overview(context, names)
                        : _PhotoThread(
                            key: ValueKey(pin.entry.id),
                            pin: pin,
                            names: names,
                            lastSent: _lastSent,
                          ),
                  ),
              ],
            ),
          ),
        ),
        ?composer,
      ],
    );
  }

  /// Unsent text with no pin to show it under, there to be copied.
  Widget _keptText(BuildContext context, _ReplyDraft draft) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).photoDraft,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          SelectableText(
            draft.value.text,
            style: theme.textTheme.bodyMedium,
            contextMenuBuilder: ClosableTextMenu.editable,
          ),
        ],
      ),
    );
  }

  Widget _overview(BuildContext context, Map<String, String> names) {
    final theme = Theme.of(context);
    final s = AppLocalizations.of(context);
    final colors = theme.colorScheme;
    final shown = {for (final pin in _pins) pin.entry.id};
    return ListView.separated(
      key: const PageStorageKey('photo-notes-list'),
      padding: const EdgeInsets.only(bottom: 12),
      itemCount: _pins.length + 1,
      separatorBuilder: (_, index) => Divider(
        height: 1,
        indent: index == 0 ? 0 : 66,
        color: colors.surfaceContainerHighest,
      ),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _pins.isEmpty
                            ? s.photoNoPins
                            : s.photoPinsCount(_pins.length),
                        style: theme.textTheme.titleMedium,
                      ),
                      if (_canEdit)
                        Text(
                          s.photoPickPoint,
                          style: theme.textTheme.bodySmall,
                        ),
                      for (final MapEntry(:key, value: draft)
                          in _drafts.entries)
                        if (!shown.contains(key)) _keptText(context, draft),
                    ],
                  ),
                ),
                if (_canEdit)
                  FilledButton.tonalIcon(
                    onPressed: _startPin,
                    style: FilledButton.styleFrom(
                      textStyle: theme.textTheme.labelLarge,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                    label: Text(s.photoAddPin),
                  ),
              ],
            ),
          );
        }
        final pin = _pins[index - 1];
        final entry = pin.entry;
        final draft = _drafts[entry.id];
        final last = pin.replies.lastOrNull;
        final unread = _unread.contains(entry.id);
        final author = last == null
            ? null
            : names['actor:users:${last.author}'] ?? last.author;
        return ListTile(
          key: ValueKey(entry.id),
          leading: Badge(
            isLabelVisible: unread,
            child: CircleAvatar(
              radius: 17,
              backgroundColor: Colors.indigo.shade700,
              foregroundColor: Colors.white,
              child: FittedBox(child: Text('$index')),
            ),
          ),
          title: Text(
            entry.body,
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
            style: theme.textTheme.titleSmall,
          ),
          subtitle: Text(
            draft != null
                ? '${s.photoDraft}: ${draft.value.text}'
                : last != null
                ? '$author: ${last.body}'
                : _signature(context, names, entry),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: draft != null || unread
                  ? colors.primary
                  : colors.onSurfaceVariant,
              fontWeight: unread ? FontWeight.bold : null,
            ),
          ),
          trailing: last == null
              ? const Icon(Icons.chevron_right)
              : Semantics(
                  label: s.photoPinRepliesCount(pin.replies.length),
                  excludeSemantics: true,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.chat_bubble_outline, size: 16),
                      const SizedBox(width: 5),
                      Text('${pin.replies.length}'),
                    ],
                  ),
                ),
          onTap: () => _select(entry.id),
        );
      },
    );
  }
}

class _PhotoThread extends StatefulWidget {
  const _PhotoThread({
    super.key,
    required this.pin,
    required this.names,
    required this.lastSent,
  });
  final _Pin pin;
  final Map<String, String> names;
  final String? lastSent;

  @override
  State<_PhotoThread> createState() => _PhotoThreadState();
}

class _PhotoThreadState extends State<_PhotoThread> {
  final _scroll = ScrollController(keepScrollOffset: false);
  bool _follow = true;
  int _newReplies = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_track);
    _toEnd();
  }

  void _track() {
    final nearEnd = _scroll.position.extentAfter < 48;
    if (nearEnd != _follow) {
      setState(() {
        _follow = nearEnd;
        if (nearEnd) _newReplies = 0;
      });
    }
  }

  void _toEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  @override
  void didUpdateWidget(_PhotoThread oldWidget) {
    super.didUpdateWidget(oldWidget);
    final added = widget.pin.replies.length - oldWidget.pin.replies.length;
    if (added <= 0) return;
    if (_follow || widget.lastSent != oldWidget.lastSent) {
      _toEnd();
    } else {
      _newReplies += added;
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final s = AppLocalizations.of(context);
    Widget post(_PhotoEntry entry, {bool original = false}) {
      return Container(
        key: ValueKey(entry.id),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: original ? colors.surfaceContainerLow : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _signature(context, widget.names, entry),
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 3),
            SelectableText(
              entry.body,
              style: original
                  ? theme.textTheme.titleSmall
                  : theme.textTheme.bodyMedium,
              contextMenuBuilder: ClosableTextMenu.editable,
            ),
          ],
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: (event) {
            if (_follow && event.depth == 0 && event.metrics.extentAfter > 0) {
              _toEnd();
            }
            return false;
          },
          child: SingleChildScrollView(
            controller: _scroll,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                post(widget.pin.entry, original: true),
                for (final reply in widget.pin.replies) post(reply),
              ],
            ),
          ),
        ),
        if (!_follow)
          Positioned(
            bottom: 6,
            right: 12,
            child: IconButton.filledTonal(
              onPressed: _toEnd,
              icon: Badge.count(
                count: _newReplies,
                isLabelVisible: _newReplies > 0,
                child: const Icon(Icons.arrow_downward),
              ),
              tooltip: s.jumpToNewestMessages,
            ),
          ),
      ],
    );
  }
}

class _PhotoComposer extends StatelessWidget {
  const _PhotoComposer({
    required this.controller,
    required this.focus,
    required this.adding,
    required this.enabled,
    required this.sending,
    required this.onChanged,
    required this.onSend,
  });
  final TextEditingController controller;
  final FocusNode focus;
  final bool adding, enabled, sending;
  final VoidCallback onChanged, onSend;

  KeyEventResult _key(BuildContext context, KeyEvent event) {
    if (!context.sendsOnEnter ||
        event is KeyUpEvent ||
        (event.logicalKey != LogicalKeyboardKey.enter &&
            event.logicalKey != LogicalKeyboardKey.numpadEnter)) {
      return KeyEventResult.ignored;
    }
    final value = controller.value;
    switch (composerEnterAction(
      text: value.text,
      caret: value.selection.baseOffset,
      composing: value.composing,
      shiftPressed: HardwareKeyboard.instance.isShiftPressed,
      sending: sending || !enabled,
    )) {
      case ComposerEnterAction.insertNewline:
        return KeyEventResult.ignored;
      case ComposerEnterAction.swallow:
        return KeyEventResult.handled;
      case ComposerEnterAction.send:
        onSend();
        return KeyEventResult.handled;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final height = MediaQuery.sizeOf(context).height;
    final scaler = MediaQuery.textScalerOf(context);
    final style = theme.textTheme.bodyLarge!;
    final compact = height < 600 || scaler.scale(16) > 22;
    // A phone held sideways, where the keyboard leaves room for one line.
    final cramped = height < 480;
    const inset = 12.0;
    // One line high, not a one-line field: that would strip line breaks. The
    // extra pixel matters, EditableText does not scroll to a caret that is as
    // tall as the field.
    final line = scaler.scale(style.fontSize!) * style.height!;
    return Material(
      color: colors.surface,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: cramped ? 4 : 8,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: compact
                          ? (line + 2 * inset).ceilToDouble() + 1
                          : double.infinity,
                    ),
                    child: Focus(
                      onKeyEvent: (_, event) => _key(context, event),
                      child: TextField(
                        controller: controller,
                        focusNode: focus,
                        style: style,
                        minLines: 1,
                        maxLines: 3,
                        maxLength: 2000,
                        keyboardType: TextInputType.multiline,
                        contextMenuBuilder: ClosableTextMenu.editable,
                        // A read-only field would close the phone keyboard
                        // on every send.
                        readOnly: !enabled,
                        inputFormatters: [
                          if (sending)
                            TextInputFormatter.withFunction((old, _) => old),
                        ],
                        onChanged: (_) => onChanged(),
                        buildCounter:
                            (
                              _, {
                              required currentLength,
                              required isFocused,
                              required maxLength,
                            }) => null,
                        decoration: InputDecoration(
                          hintText: adding ? s.photoNoteText : s.photoReplyText,
                          hintMaxLines: 1,
                          filled: true,
                          fillColor: colors.surfaceContainerHighest,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: inset,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(22),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (!cramped)
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: controller,
                      builder: (_, value, _) {
                        final length = value.text.characters.length;
                        return length < 1800
                            ? const SizedBox.shrink()
                            : Padding(
                                padding: const EdgeInsets.only(
                                  top: 4,
                                  right: 16,
                                ),
                                child: Text(
                                  '$length / 2000',
                                  style: theme.textTheme.bodySmall,
                                ),
                              );
                      },
                    ),
                ],
              ),
            ),
            if (enabled) ...[
              const SizedBox(width: 8),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, _) {
                  final submit = sending || value.text.trim().isEmpty
                      ? null
                      : onSend;
                  final icon = sending
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded, size: 20);
                  // Without it a stylus or a mouse leaves the field here, and
                  // the keyboard closes.
                  return TextFieldTapRegion(
                    child: IconButton.filled(
                      key: Key(adding ? 'photo-save-pin' : 'photo-send-reply'),
                      onPressed: submit,
                      tooltip: adding ? s.photoAddPin : s.photoReplyText,
                      icon: icon,
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
