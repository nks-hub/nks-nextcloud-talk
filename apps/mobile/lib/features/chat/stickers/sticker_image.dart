import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'sticker_png.dart';

/// The same original image plays on the sender, on the recipient, and in the drawer.
class StickerImage extends StatefulWidget {
  const StickerImage.memory(
    this.bytes, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.semanticLabel,
    this.excludeFromSemantics = false,
    this.decodeEdge,
  });

  final Uint8List bytes;
  final double? width, height;
  final BoxFit fit;
  final String? semanticLabel;
  final bool excludeFromSemantics;
  final int? decodeEdge;

  @override
  State<StickerImage> createState() => _StickerImageState();
}

class _StickerImageState extends State<StickerImage> {
  Uint8List? poster;
  @override
  void didUpdateWidget(StickerImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.bytes, widget.bytes)) poster = null;
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    if (still && poster == null) {
      try {
        poster =
            StickerPng.inspect(widget.bytes, extractPoster: true).poster ??
            widget.bytes;
      } on FormatException {
        return const Icon(Icons.broken_image_outlined);
      }
    }
    final original = MemoryImage(still ? poster! : widget.bytes);
    final edge = widget.decodeEdge;
    final image = Image(
      image: edge == null
          ? original
          : ResizeImage(
              original,
              width: edge,
              height: edge,
              policy: ResizeImagePolicy.fit,
            ),
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      semanticLabel: widget.semanticLabel,
      excludeFromSemantics: widget.excludeFromSemantics,
      errorBuilder: (_, _, _) => const Icon(Icons.broken_image_outlined),
    );
    return StickerFinishView(
      finish: StickerPng.finishOf(widget.bytes),
      child: image,
    );
  }
}

class StickerFinishView extends StatelessWidget {
  const StickerFinishView({
    super.key,
    required this.finish,
    required this.child,
  });
  final StickerFinish finish;
  final Widget child;

  static final _tilt =
      const EventChannel('com.nkshub.nextcloudtalk/sticker_tilt')
          .receiveBroadcastStream()
          .where(
            (event) =>
                event is List &&
                event.length == 2 &&
                event[0] is num &&
                event[1] is num,
          )
          .map(
            (event) => Offset(
              (event[0] as num).clamp(-1, 1).toDouble(),
              (event[1] as num).clamp(-1, 1).toDouble(),
            ),
          );

  @override
  Widget build(BuildContext context) {
    if (finish == StickerFinish.none ||
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.of(context) ||
        (defaultTargetPlatform != TargetPlatform.iOS &&
            defaultTargetPlatform != TargetPlatform.android)) {
      return child;
    }
    return StreamBuilder<Offset>(
      stream: _tilt,
      builder: (context, snapshot) {
        final tilt = snapshot.data;
        if (tilt == null || !tilt.dx.isFinite || !tilt.dy.isFinite)
          return child;
        final center = (.5 + tilt.dx * .32 + tilt.dy * .12).clamp(.12, .88);
        final shiny = finish == StickerFinish.shiny;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment(-1, -.6 + tilt.dy * .4),
            end: Alignment(1, .6 - tilt.dy * .4),
            stops: [0, center - .11, center, center + .11, 1],
            colors: [
              Colors.transparent,
              Colors.transparent,
              shiny ? const Color(0x66fff5ff) : const Color(0x35ffffff),
              Colors.transparent,
              Colors.transparent,
            ],
          ).createShader(bounds),
          child: child,
        );
      },
    );
  }
}
