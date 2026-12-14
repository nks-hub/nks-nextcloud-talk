import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../data/app_database.dart';
import '../../../data/chat_media_repository.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../chat_context_menu.dart';
import 'chat_image_exporter.dart';
import 'image_clipboard.dart';
import 'photo_notes.dart';
import 'proportional_image.dart';

const double _minimumScale = 1;
const double _maximumScale = 6;

Future<void> showAuthenticatedImageViewer(
  BuildContext context, {
  required StoredAccount account,
  required Uri previewUri,
  Uri? smallerPreviewUri,
  required Uri originalUri,
  required String originalContentType,
  required String imageName,
  PhotoNoteTarget? noteTarget,
  required ChatMediaRepository repository,
  ChatImageExporter exporter = const PlatformChatImageExporter(),
  Future<bool> Function()? openAppSettings,
  VoidCallback? onOpenFile,
  VoidCallback? onForward,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: '/chat/image'),
      fullscreenDialog: true,
      builder: (_) => AuthenticatedImageViewer(
        account: account,
        previewUri: previewUri,
        smallerPreviewUri: smallerPreviewUri,
        originalUri: originalUri,
        originalContentType: originalContentType,
        imageName: imageName,
        noteTarget: noteTarget,
        repository: repository,
        exporter: exporter,
        openAppSettings: openAppSettings,
        onOpenFile: onOpenFile,
        onForward: onForward,
      ),
    ),
  );
}

final class AuthenticatedImageViewer extends StatefulWidget {
  const AuthenticatedImageViewer({
    super.key,
    required this.account,
    required this.previewUri,
    this.smallerPreviewUri,
    required this.originalUri,
    required this.originalContentType,
    required this.imageName,
    this.noteTarget,
    required this.repository,
    this.exporter = const PlatformChatImageExporter(),
    this.openAppSettings,
    this.onZoomChanged,
    this.photoSurface,
    this.autofocus = true,
    this.onOpenFile,
    this.onForward,
  });

  final StoredAccount account;
  final Uri previewUri;

  /// The address the chat bubble already uses. A server can hold a preview of
  /// one size and refuse another — the reference instance serves 1024 and
  /// answers 404 for 2048 on the same file — and a smaller picture beats an
  /// error message, so it is asked for when the large one is not there.
  final Uri? smallerPreviewUri;
  final Uri originalUri;
  final String originalContentType;
  final String imageName;
  final PhotoNoteTarget? noteTarget;
  final ChatMediaRepository repository;
  final ChatImageExporter exporter;
  final Future<bool> Function()? openAppSettings;
  final ValueChanged<bool>? onZoomChanged;
  final Widget Function(Widget photo)? photoSurface;
  final bool autofocus;

  /// Extra right-click commands the opener can carry out for this picture:
  /// handing the file to the platform and forwarding it to another room.
  final VoidCallback? onOpenFile;
  final VoidCallback? onForward;

  @override
  State<AuthenticatedImageViewer> createState() =>
      _AuthenticatedImageViewerState();
}

final class _AuthenticatedImageViewerState
    extends State<AuthenticatedImageViewer> {
  final TransformationController _transformation = TransformationController();
  late Future<ChatMediaImage?> _image;
  double _scale = _minimumScale;
  Size? _viewport;

  /// Kept outside the [FutureBuilder] because the save and share buttons live
  /// in a sibling of it and have to enable themselves when the bytes arrive.
  ChatMediaImage? _loaded;
  ChatMediaFile? _original;
  bool _exporting = false;
  bool _pinsVisible = true;

  NotedPhoto? get _notes => switch (widget.noteTarget) {
    final target? => (
      account: widget.account,
      target: target,
      repository: widget.repository,
      uri: widget.originalUri,
      contentType: widget.originalContentType,
      name: widget.imageName,
    ),
    null => null,
  };

  @override
  void initState() {
    super.initState();
    _image = _load();
  }

  @override
  void didUpdateWidget(covariant AuthenticatedImageViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.account.id != widget.account.id ||
        oldWidget.previewUri != widget.previewUri ||
        oldWidget.originalUri != widget.originalUri ||
        oldWidget.originalContentType != widget.originalContentType ||
        !identical(oldWidget.repository, widget.repository)) {
      _resetTransformation();
      _original = null;
      _image = _load();
    }
  }

  @override
  void dispose() {
    _transformation.dispose();
    super.dispose();
  }

  Future<ChatMediaImage?> _load() async {
    ChatMediaImage? image;
    // The large preview of a big screenshot is generated anew on every
    // request and can take longer than the timeout to arrive. Its failure is
    // kept only to report if no smaller picture can stand in for it.
    ChatMediaRepositoryException? largeFailure;
    try {
      try {
        if (widget.previewUri != widget.originalUri) {
          image = await widget.repository.loadPreview(
            account: widget.account,
            uri: widget.previewUri,
            retry: widget.smallerPreviewUri == null,
          );
        }
      } on ChatMediaRepositoryException catch (failure) {
        largeFailure = failure;
      }
      final smaller = widget.smallerPreviewUri;
      if (image == null && smaller != null && smaller != widget.previewUri) {
        try {
          image = await widget.repository.loadPreview(
            account: widget.account,
            uri: smaller,
          );
        } on ChatMediaRepositoryException catch (failure) {
          largeFailure ??= failure;
        }
      }
      // No preview in any size: the server never produced one for this file.
      // The attachment is the picture, so it is shown instead of an error.
      image ??= await _loadOriginal();
      if (image == null && largeFailure != null) throw largeFailure;
      return image;
    } finally {
      if (mounted) {
        setState(() {
          _loaded = image;
        });
      }
    }
  }

  Future<ChatMediaImage?> _loadOriginal() async {
    if (!widget.originalContentType.startsWith('image/')) return null;
    try {
      final file = await widget.repository.loadOriginalFile(
        account: widget.account,
        uri: widget.originalUri,
        expectedContentType: widget.originalContentType,
      );
      return ChatMediaImage.takeOwnership(
        body: file.body,
        contentType: file.contentType,
      );
    } on ChatMediaRepositoryException {
      return null;
    }
  }

  void _retry() {
    setState(() {
      _loaded = null;
      _image = _load();
    });
  }

  Future<void> _saveToGallery() async {
    await _export((image, strings) async {
      final result = await widget.exporter.saveToGallery(
        bytes: image.body,
        fileName: chatImageBaseName(widget.imageName),
        contentType: image.contentType,
      );
      return (
        message: switch (result) {
          ChatImageSaveResult.saved => strings.imageSavedToGallery,
          // A refusal must be spoken out, never swallowed: the picture simply
          // not appearing in the gallery reads as a broken app.
          ChatImageSaveResult.permissionDenied =>
            strings.imageSavePermissionDenied,
          ChatImageSaveResult.outOfSpace => strings.imageSaveOutOfSpace,
          ChatImageSaveResult.failed => strings.imageSaveFailed,
        },
        offerSettings: result == ChatImageSaveResult.permissionDenied,
      );
    }, failureMessage: (strings) => strings.imageSaveFailed);
  }

  Future<void> _share() async {
    await _export((image, strings) async {
      final offered = await widget.exporter.share(
        bytes: image.body,
        fileName: chatImageBaseName(widget.imageName),
        contentType: image.contentType,
      );
      return (
        message: offered ? null : strings.imageShareFailed,
        offerSettings: false,
      );
    }, failureMessage: (strings) => strings.imageShareFailed);
  }

  Future<void> _copy() => _export((image, strings) async {
    final copied = await widget.exporter.copyToClipboard(bytes: image.body);
    return (
      message: copied ? strings.imageCopied : strings.imageCopyFailed,
      offerSettings: false,
    );
  }, failureMessage: (strings) => strings.imageCopyFailed);

  Future<void> _export(
    Future<({String? message, bool offerSettings})> Function(
      ChatMediaFile image,
      AppLocalizations strings,
    )
    run, {
    required String Function(AppLocalizations strings) failureMessage,
  }) async {
    if (_loaded == null || _exporting) {
      return;
    }
    final strings = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _exporting = true;
    });
    ({String? message, bool offerSettings}) result;
    try {
      final image = _original ??= await widget.repository.loadOriginalFile(
        account: widget.account,
        uri: widget.originalUri,
        expectedContentType: widget.originalContentType,
      );
      result = await run(image, strings);
    } on Object {
      result = (message: failureMessage(strings), offerSettings: false);
    } finally {
      if (mounted) {
        setState(() {
          _exporting = false;
        });
      }
    }
    if (mounted && result.message != null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(result.message!),
          behavior: SnackBarBehavior.floating,
          action: result.offerSettings && widget.openAppSettings != null
              ? SnackBarAction(
                  label: strings.openAppSettings,
                  onPressed: () => unawaited(
                    _openAppSettings(messenger, strings.openAppSettingsFailed),
                  ),
                )
              : null,
        ),
      );
    }
  }

  /// Runs from a snackbar that can outlive this viewer, so it must not touch
  /// [context]; the messenger and message are captured while it was mounted.
  Future<void> _openAppSettings(
    ScaffoldMessengerState messenger,
    String failedMessage,
  ) async {
    final open = widget.openAppSettings;
    if (open == null) {
      return;
    }
    var opened = false;
    try {
      opened = await open();
    } on Object {
      opened = false;
    }
    if (!opened) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failedMessage)));
    }
  }

  /// The right-click menu over the picture shown, the same commands the chat
  /// bubble offers on it. Copy and save wait for the picture to be loaded.
  void _showContextMenu(Offset position) {
    final strings = AppLocalizations.of(context);
    final ready = _loaded != null && !_exporting;
    final onOpenFile = widget.onOpenFile;
    final onForward = widget.onForward;
    unawaited(
      showChatContextMenu(
        context: context,
        position: position,
        groups: [
          [
            if (ready && imageClipboardSupported)
              ChatContextMenuEntry(
                key: const Key('message-action-copy-image'),
                icon: Icons.image_outlined,
                label: strings.copyImage,
                onSelected: () => unawaited(_copy()),
              ),
            if (ready)
              ChatContextMenuEntry(
                key: const Key('message-action-save-image'),
                icon: Icons.save_alt_rounded,
                label: strings.saveImage,
                onSelected: () => unawaited(_saveToGallery()),
              ),
            if (onOpenFile != null)
              ChatContextMenuEntry(
                key: const Key('message-action-open-file'),
                icon: Icons.open_in_new_rounded,
                label: strings.openAttachmentFile,
                onSelected: onOpenFile,
              ),
            if (onForward != null)
              ChatContextMenuEntry(
                key: const Key('message-action-forward'),
                icon: Icons.forward_rounded,
                label: strings.messageActionForward,
                onSelected: onForward,
              ),
          ],
        ],
      ),
    );
  }

  void _zoomBy(double factor) {
    final current = _transformation.value.getMaxScaleOnAxis();
    final target = (current * factor).clamp(_minimumScale, _maximumScale);
    if ((target - current).abs() < 0.001) {
      return;
    }
    final ratio = target / current;
    // Scaling the matrix on its own zooms around the child origin, which walks
    // the picture out of the viewport. The button zoom has no pointer, so the
    // viewport centre is the anchor.
    final viewport = _viewport;
    final anchorX = (viewport?.width ?? 0) / 2;
    final anchorY = (viewport?.height ?? 0) / 2;
    final zoom = Matrix4.identity()
      ..translateByDouble(anchorX, anchorY, 0, 1)
      ..scaleByDouble(ratio, ratio, 1, 1)
      ..translateByDouble(-anchorX, -anchorY, 0, 1);
    _transformation.value = zoom * _transformation.value;
    setState(() {
      _scale = target;
    });
    widget.onZoomChanged?.call(_scale > _minimumScale + 0.001);
  }

  void _resetTransformation() {
    final matrix = _transformation.value.clone()..setIdentity();
    _transformation.value = matrix;
    _scale = _minimumScale;
    widget.onZoomChanged?.call(false);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    // A desktop expects Escape to close a picture. `maybePop` is the same
    // action the visible close button takes, so it leaves the chat and the
    // window alone and only removes this route.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            unawaited(Navigator.of(context).maybePop()),
      },
      child: Focus(
        autofocus: widget.autofocus,
        child: Listener(
          // The whole viewer answers, also while the picture is still loading.
          behavior: HitTestBehavior.translucent,
          onPointerDown: (event) {
            if (isSecondaryClick(event)) _showContextMenu(event.position);
          },
          child: _viewer(context, strings),
        ),
      ),
    );
  }

  Widget _viewer(BuildContext context, AppLocalizations strings) {
    return Scaffold(
      key: const Key('authenticated-image-viewer'),
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          FutureBuilder<ChatMediaImage?>(
            future: _image,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return Semantics(
                  liveRegion: true,
                  label: strings.loadingImage,
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                );
              }
              final image = snapshot.data;
              if (snapshot.hasError || image == null) {
                return _ImageLoadFailure(onRetry: _retry);
              }
              final photo = proportionalMemoryImage(
                bytes: image.body,
                key: const Key('authenticated-image-fullscreen'),
                maxEdge: 2048,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => _ImageLoadFailure(onRetry: _retry),
              );
              final notes = _notes;
              final noted = notes != null && _pinsVisible
                  ? PhotoPinsOverlay(photo: notes, child: photo)
                  : photo;
              return Semantics(
                image: true,
                label: widget.imageName,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    _viewport = constraints.biggest;
                    return InteractiveViewer(
                      key: const Key('authenticated-image-interactive-viewer'),
                      transformationController: _transformation,
                      minScale: _minimumScale,
                      maxScale: _maximumScale,
                      panEnabled: _scale > _minimumScale + 0.001,
                      onInteractionUpdate: (_) {
                        final next = _transformation.value.getMaxScaleOnAxis();
                        if ((next - _scale).abs() >= 0.01 && mounted) {
                          setState(() {
                            _scale = next;
                          });
                          widget.onZoomChanged?.call(
                            next > _minimumScale + 0.001,
                          );
                        }
                      },
                      child: SizedBox.expand(
                        child: Center(
                          child: widget.photoSurface?.call(noted) ?? noted,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
          SafeArea(
            minimum: const EdgeInsets.all(8),
            child: Align(
              alignment: Alignment.topRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_notes case final photo?)
                    PhotoPinsToggle(
                      photo: photo,
                      visible: _pinsVisible,
                      onChanged: (visible) =>
                          setState(() => _pinsVisible = visible),
                    ),
                  _ViewerIconButton(
                    key: const Key('authenticated-image-close'),
                    tooltip: strings.close,
                    icon: Icons.close_rounded,
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            minimum: const EdgeInsets.all(8),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Material(
                color: const Color(0xcc000000),
                borderRadius: BorderRadius.circular(28),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    _ViewerIconButton(
                      key: const Key('authenticated-image-zoom-out'),
                      tooltip: strings.zoomOut,
                      icon: Icons.remove_rounded,
                      onPressed: _scale <= _minimumScale + 0.001
                          ? null
                          : () => _zoomBy(0.8),
                    ),
                    _ViewerIconButton(
                      key: const Key('authenticated-image-reset-zoom'),
                      tooltip: strings.resetZoom,
                      icon: Icons.center_focus_strong_rounded,
                      onPressed: _scale <= _minimumScale + 0.001
                          ? null
                          : () {
                              setState(_resetTransformation);
                            },
                    ),
                    _ViewerIconButton(
                      key: const Key('authenticated-image-zoom-in'),
                      tooltip: strings.zoomIn,
                      icon: Icons.add_rounded,
                      onPressed: _scale >= _maximumScale - 0.001
                          ? null
                          : () => _zoomBy(1.25),
                    ),
                    if (_notes case final photo?)
                      PhotoNotesButton(photo: photo),
                    _ViewerIconButton(
                      key: const Key('authenticated-image-save'),
                      tooltip: strings.saveImage,
                      icon: Icons.download_rounded,
                      onPressed: _loaded == null || _exporting
                          ? null
                          : _saveToGallery,
                    ),
                    _ViewerIconButton(
                      key: const Key('authenticated-image-share'),
                      tooltip: strings.shareImage,
                      icon: Icons.share_rounded,
                      onPressed: _loaded == null || _exporting ? null : _share,
                    ),
                    if (imageClipboardSupported)
                      _ViewerIconButton(
                        key: const Key('authenticated-image-copy'),
                        tooltip: strings.copyImage,
                        icon: Icons.copy_rounded,
                        onPressed: _loaded == null || _exporting ? null : _copy,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _ImageLoadFailure extends StatelessWidget {
  const _ImageLoadFailure({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      label: strings.imageLoadFailed,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.broken_image_outlined,
                color: Colors.white,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                strings.imageLoadFailed,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('authenticated-image-retry'),
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(strings.retry),
                style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _ViewerIconButton extends StatelessWidget {
  const _ViewerIconButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      color: Colors.white,
      disabledColor: const Color(0xff8c8c8c),
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      icon: Icon(icon),
    );
  }
}
