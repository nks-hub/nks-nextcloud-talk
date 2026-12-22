part of 'chat_message_content.dart';

final class _ChatAttachmentActions extends StatefulWidget {
  const _ChatAttachmentActions({
    super.key,
    required this.messageId,
    required this.index,
    required this.contact,
    required this.name,
    required this.mimeType,
    required this.link,
    required this.open,
    required this.export,
  });

  final int messageId;
  final int index;
  final bool contact;
  final String name;
  final String mimeType;

  /// Where the file lives on the server's web, when the message says so.
  final Uri? link;
  final Future<void> Function() open;
  final Future<void> Function(_ChatAttachmentMenuAction) export;

  @override
  State<_ChatAttachmentActions> createState() => _ChatAttachmentActionsState();
}

final class _ChatAttachmentActionsState extends State<_ChatAttachmentActions> {
  bool _running = false;

  Future<void> _run(Future<void> Function() action) async {
    if (_running) return;
    setState(() => _running = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fileIcon = widget.contact
        ? Icons.contact_page_outlined
        : widget.mimeType.startsWith('image/')
        ? Icons.image_rounded
        : Icons.insert_drive_file_rounded;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 352),
      child: Material(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 5, 6, 10),
                child: Row(
                  children: [
                    Icon(fileIcon, color: scheme.primary, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.contact)
                            Text(
                              AppLocalizations.of(context).contactAttachment,
                              style: theme.textTheme.labelSmall,
                            ),
                          Text(
                            widget.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: scheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (widget.link case final link?) _webLink(context, link),
                  ],
                ),
              ),
              SelectionContainer.disabled(
                child: LayoutBuilder(builder: _actions),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _webLink(BuildContext context, Uri link) {
    void open() {
      unawaited(launchUrl(link, mode: LaunchMode.externalApplication));
    }

    return ChatContextMenuSource(
      entries: () => chatLinkContextMenuEntries(context, link, open),
      child: IconButton(
        key: Key('chat-attachment-link-${widget.messageId}-${widget.index}'),
        tooltip: AppLocalizations.of(context).openLink,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        visualDensity: VisualDensity.standard,
        iconSize: 20,
        onPressed: open,
        icon: const Icon(Icons.link_rounded),
      ),
    );
  }

  Widget _actions(BuildContext context, BoxConstraints constraints) {
    const gap = 6.0;
    final strings = AppLocalizations.of(context);
    final preview = isReadableText(widget.mimeType);
    final openText = preview
        ? strings.attachmentPreviewAction
        : strings.attachmentOpenAction;
    final saveText = strings.attachmentSaveAction;
    final shareText = strings.attachmentShareAction;
    final style = Theme.of(context).textTheme.labelLarge!;
    // Keep all three targets aligned even with large or translated labels.
    final labels = TextPainter(
      text: TextSpan(
        text: [openText, saveText, shareText].join('\n'),
        style: style,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final labelWidth = labels.width.ceilToDouble();
    labels.dispose();
    final available = (constraints.maxWidth - 2 * gap) / 3;
    final column = available < math.max(48, labelWidth + 12);
    final width = column ? constraints.maxWidth : available;
    final stacked = width < labelWidth + 38;
    final suffix = '${widget.messageId}-${widget.index}';

    Widget button(
      String id,
      String label,
      String tooltip,
      IconData icon,
      Future<void> Function() action,
    ) {
      final primary = id == 'open';
      final onPressed = _running ? null : () => unawaited(_run(action));
      final scheme = Theme.of(context).colorScheme;
      final visual = Icon(icon, size: 18);
      final text = Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      );
      return Semantics(
        key: primary
            ? Key(
                widget.contact
                    ? 'chat-open-contact-$suffix'
                    : 'chat-open-attachment-$suffix',
              )
            : null,
        label: primary && widget.contact
            ? strings.openContact(widget.name)
            : '$tooltip: ${widget.name}',
        button: true,
        enabled: onPressed != null,
        onTap: onPressed,
        excludeSemantics: true,
        child: Tooltip(
          message: tooltip,
          child: FilledButton(
            key: Key('chat-attachment-$id-action-$suffix'),
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: primary
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHigh,
              foregroundColor: primary
                  ? scheme.onPrimaryContainer
                  : scheme.onSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
              minimumSize: const Size(48, 48),
              visualDensity: VisualDensity.standard,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              textStyle: style,
            ),
            child: stacked
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 3,
                    children: [visual, text],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 6,
                    children: [
                      visual,
                      Flexible(child: text),
                    ],
                  ),
          ),
        ),
      );
    }

    final actions = [
      button(
        'open',
        openText,
        preview ? strings.previewAttachment : strings.openAttachment,
        preview ? Icons.visibility_outlined : Icons.open_in_new_rounded,
        widget.open,
      ),
      button(
        'save',
        saveText,
        strings.saveAttachment,
        Icons.save_alt_rounded,
        () => widget.export(_ChatAttachmentMenuAction.save),
      ),
      button(
        'share',
        shareText,
        strings.shareAttachment,
        Icons.share_rounded,
        () => widget.export(_ChatAttachmentMenuAction.share),
      ),
    ];
    if (column) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: gap,
        children: actions,
      );
    }
    return Row(
      spacing: gap,
      children: [for (final action in actions) Expanded(child: action)],
    );
  }
}
