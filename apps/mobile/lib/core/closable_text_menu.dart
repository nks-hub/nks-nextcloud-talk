import 'package:flutter/material.dart';

/// A text menu that Escape can close before the page or suggestion under it.
///
/// A page that binds Escape sees the key before the text field does, so it
/// has to call [close] first. Flutter shows one text menu at a time.
class ClosableTextMenu extends StatefulWidget {
  const ClosableTextMenu({super.key, required this.child});

  /// The default menu of a text field or a selectable text.
  static Widget editable(BuildContext context, EditableTextState state) =>
      ClosableTextMenu(
        child: SystemContextMenu.isSupportedByField(state)
            ? SystemContextMenu.editableText(editableTextState: state)
            : AdaptiveTextSelectionToolbar.editableText(
                editableTextState: state,
              ),
      );

  /// The default menu of a [SelectionArea].
  static Widget selectable(BuildContext context, SelectableRegionState state) =>
      ClosableTextMenu(
        child: AdaptiveTextSelectionToolbar.selectableRegion(
          selectableRegionState: state,
        ),
      );

  /// Closes the open menu. False when there is none.
  static bool close() {
    if (_ClosableTextMenuState._open == null) return false;
    _ClosableTextMenuState._open = null;
    ContextMenuController.removeAny();
    return true;
  }

  final Widget child;

  @override
  State<ClosableTextMenu> createState() => _ClosableTextMenuState();
}

class _ClosableTextMenuState extends State<ClosableTextMenu> {
  static _ClosableTextMenuState? _open;

  @override
  void initState() {
    super.initState();
    _open = this;
  }

  @override
  void dispose() {
    if (_open == this) _open = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
