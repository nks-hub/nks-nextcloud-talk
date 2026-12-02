import 'package:flutter/material.dart';

import 'desktop_metrics.dart';

PopupMenuItem<T> actionMenuItem<T>(
  BuildContext context, {
  required Key key,
  required T value,
  required IconData icon,
  required String label,
  bool enabled = true,
}) {
  final compact = context.usesDesktopDensity;
  return PopupMenuItem<T>(
    key: key,
    value: value,
    enabled: enabled,
    height: compact ? 32 : kMinInteractiveDimension,
    padding: compact ? const EdgeInsets.symmetric(horizontal: 10) : null,
    child: Row(
      children: [
        Icon(icon, size: compact ? 16 : 20),
        SizedBox(width: compact ? 8 : 12),
        Flexible(child: Text(label)),
      ],
    ),
  );
}
