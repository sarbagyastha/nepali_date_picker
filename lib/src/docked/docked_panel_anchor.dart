// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

// The space between the field and the panel.
const double _panelGap = 4.0;

// The minimum space between the panel and the edges of the overlay.
const double _screenMargin = 8.0;

/// Shows a panel next to its [child] while the [controller] is showing.
///
/// Rebuild this widget after showing or hiding the [controller].
class DockedPanelAnchor extends StatefulWidget {
  const DockedPanelAnchor({
    super.key,
    required this.controller,
    required this.panelFocusNode,
    required this.onClose,
    required this.panelBuilder,
    required this.child,
  });

  final OverlayPortalController controller;

  /// Has the focus if anything in the panel does.
  final FocusNode panelFocusNode;

  /// Called to close the panel with the escape key, the back button, or a tap
  /// outside of the panel and the [child].
  final VoidCallback onClose;
  final WidgetBuilder panelBuilder;

  /// Comes before the panel in the focus order, which it can set with
  /// [NumericFocusOrder]s below 2.
  final Widget child;

  @override
  State<DockedPanelAnchor> createState() => _DockedPanelAnchorState();
}

class _DockedPanelAnchorState extends State<DockedPanelAnchor> with WidgetsBindingObserver {
  bool get _isOpen => widget.controller.isShowing;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeMetrics() {
    // The space for the panel depends on the view insets, such as the keyboard.
    if (_isOpen) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Widget _buildPanel(BuildContext context, OverlayChildLayoutInfo info) {
    // The media query of this context can lack the insets that a Scaffold has
    // already handled, but the panel can extend outside of that Scaffold.
    final MediaQueryData? mediaQuery = Overlay.of(this.context).context
        .getInheritedWidgetOfExactType<MediaQuery>()
        ?.data;
    final EdgeInsets padding = mediaQuery?.viewPadding ?? EdgeInsets.zero;
    final EdgeInsets insets = mediaQuery?.viewInsets ?? EdgeInsets.zero;

    return CustomSingleChildLayout(
      delegate: _PanelLayoutDelegate(
        fieldRect: MatrixUtils.transformRect(
          info.childPaintTransform,
          Offset.zero & info.childSize,
        ),
        padding: EdgeInsets.fromLTRB(
          math.max(padding.left, insets.left) + _screenMargin,
          math.max(padding.top, insets.top) + _screenMargin,
          math.max(padding.right, insets.right) + _screenMargin,
          math.max(padding.bottom, insets.bottom) + _screenMargin,
        ),
        textDirection: Directionality.of(this.context),
      ),
      child: FocusTraversalOrder(
        order: const NumericFocusOrder(2),
        child: FocusTraversalGroup(
          child: Focus(
            focusNode: widget.panelFocusNode,
            child: TapRegion(
              groupId: this,
              onTapOutside: (PointerDownEvent _) => widget.onClose(),
              // Keep the focus in the field when the user taps in the panel.
              child: TextFieldTapRegion(child: widget.panelBuilder(context)),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: !_isOpen,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          widget.onClose();
        }
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          // A disabled action would still hide the one of a dialog around the picker.
          if (_isOpen) DismissIntent: _CloseAction(widget.onClose),
        },
        child: FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: OverlayPortal.overlayChildLayoutBuilder(
            controller: widget.controller,
            overlayChildBuilder: _buildPanel,
            child: TapRegion(groupId: this, child: widget.child),
          ),
        ),
      ),
    );
  }
}

/// Closes the panel, for example with the escape key.
class _CloseAction extends DismissAction {
  _CloseAction(this.close);

  final VoidCallback close;

  @override
  void invoke(DismissIntent intent) => close();
}

/// Places the panel below the field, or above it if there is not enough space.
///
/// If neither side has enough space, the panel is moved over the field.
class _PanelLayoutDelegate extends SingleChildLayoutDelegate {
  const _PanelLayoutDelegate({
    required this.fieldRect,
    required this.padding,
    required this.textDirection,
  });

  final Rect fieldRect;
  final EdgeInsets padding;
  final TextDirection textDirection;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return constraints.loosen().deflate(padding);
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final Rect area = padding.deflateRect(Offset.zero & size);
    final double x = switch (textDirection) {
      TextDirection.ltr => fieldRect.left,
      TextDirection.rtl => fieldRect.right - childSize.width,
    };
    final double below = fieldRect.bottom + _panelGap;
    final double above = fieldRect.top - _panelGap - childSize.height;
    final double y;
    if (below + childSize.height <= area.bottom) {
      y = below;
    } else if (above >= area.top) {
      y = above;
    } else {
      y = area.bottom - childSize.height;
    }
    return Offset(
      x.clamp(area.left, math.max(area.left, area.right - childSize.width)),
      y.clamp(area.top, math.max(area.top, area.bottom - childSize.height)),
    );
  }

  @override
  bool shouldRelayout(_PanelLayoutDelegate oldDelegate) {
    return fieldRect != oldDelegate.fieldRect ||
        padding != oldDelegate.padding ||
        textDirection != oldDelegate.textDirection;
  }
}
