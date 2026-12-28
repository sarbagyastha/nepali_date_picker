// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';

import 'docked/docked_panel_anchor.dart';
import 'nepali_date_picker_anchor.dart';

/// What an [AdaptivePickerAnchor] is showing, and how to open its picker.
typedef AdaptivePickerState = ({
  bool isDocked,
  bool isOpen,
  VoidCallback toggle,
});

/// Opens a picker in a dialog or in a docked panel, depending on the [mode] and
/// the width of the window.
///
/// Shared by the date and the month picker anchors, which keep the picked value.
class const AdaptivePickerAnchor<T extends Object>({
  required final NepaliDatePickerMode mode,

  /// The window width from which the picker is docked in the adaptive mode.
  required final double dockedBreakpoint,

  /// Shows the dialog, and returns the picked value.
  required final Future<T?> Function() showPickerDialog,

  /// Called with the value picked in the dialog.
  required final ValueChanged<T> onDialogPicked,

  /// Builds the docked panel, which calls `close` to close itself.
  required final Widget Function(BuildContext context, VoidCallback close)
  panelBuilder,

  /// Builds the widget that opens the picker.
  required final Widget Function(
    BuildContext context,
    AdaptivePickerState state,
  )
  builder,
  super.key,
}) extends StatefulWidget {
  @override
  State<AdaptivePickerAnchor<T>> createState() =>
      _AdaptivePickerAnchorState<T>();
}

class _AdaptivePickerAnchorState<T extends Object>
    extends State<AdaptivePickerAnchor<T>> {
  final OverlayPortalController _controller = OverlayPortalController();
  final FocusNode _childFocusNode = FocusNode(
    debugLabel: 'Picker anchor',
    skipTraversal: true,
  );
  final FocusNode _panelFocusNode = FocusNode(
    debugLabel: 'Picker anchor panel',
    canRequestFocus: false,
    skipTraversal: true,
  );

  bool _isDialogOpen = false;

  @override
  void dispose() {
    _childFocusNode.dispose();
    _panelFocusNode.dispose();
    super.dispose();
  }

  void _toggle({required bool isDocked}) {
    if (!isDocked) {
      _openDialog();
    } else if (_controller.isShowing) {
      _closePanel();
    } else {
      // Tapping a button doesn't focus it, but the escape key needs a focus.
      if (!_childFocusNode.hasFocus) _childFocusNode.requestFocus();
      setState(_controller.show);
    }
  }

  void _closePanel() {
    if (!mounted || !_controller.isShowing) return;
    if (_panelFocusNode.hasFocus) {
      final target = _childFocusNode.traversalDescendants.firstOrNull;
      (target ?? _childFocusNode).requestFocus();
    }
    setState(_controller.hide);
  }

  Future<void> _openDialog() async {
    if (_isDialogOpen) return;
    setState(() => _isDialogOpen = true);

    final T? value;
    try {
      value = await widget.showPickerDialog();
    } finally {
      if (mounted) setState(() => _isDialogOpen = false);
    }
    if (value != null && mounted) widget.onDialogPicked(value);
  }

  @override
  Widget build(BuildContext context) {
    final isDocked = switch (widget.mode) {
      .adaptive => MediaQuery.sizeOf(context).width >= widget.dockedBreakpoint,
      .dialog => false,
      .docked => true,
    };
    if (!isDocked && _controller.isShowing) {
      // An overlay can't be hidden during a build.
      WidgetsBinding.instance.addPostFrameCallback((_) => _closePanel());
    }

    return DockedPanelAnchor(
      controller: _controller,
      panelFocusNode: _panelFocusNode,
      onClose: _closePanel,
      panelBuilder: (context) => isDocked
          ? widget.panelBuilder(context, _closePanel)
          : const SizedBox.shrink(),
      child: FocusTraversalOrder(
        order: const NumericFocusOrder(0),
        child: Focus(
          focusNode: _childFocusNode,
          child: Builder(
            builder: (context) => widget.builder(context, (
              isDocked: isDocked,
              isOpen: isDocked ? _controller.isShowing : _isDialogOpen,
              toggle: () => _toggle(isDocked: isDocked),
            )),
          ),
        ),
      ),
    );
  }
}
