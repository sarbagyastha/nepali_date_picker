// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// @docImport 'nepali_month_picker_field.dart';
library;

import 'package:material_ui/material_ui.dart';
import 'package:nepali_utils/nepali_utils.dart';

import 'adaptive_picker_anchor.dart';
import 'docked/docked_date_picker_defaults.dart';
import 'language_source.dart';
import 'material.dart';
import 'nepali_date_picker_anchor.dart';
import 'nepali_month_picker.dart';
import 'overrides/month_picker_dialog.dart';
import 'utils.dart';

/// Signature for a function that builds the widget that opens a
/// [NepaliMonthPickerAnchor].
typedef NepaliMonthPickerAnchorBuilder = Widget Function(
  BuildContext context,
  NepaliMonthPickerAnchorDetails details,
);

/// Details for building a widget in a [NepaliMonthPickerAnchorBuilder].
@immutable
class const NepaliMonthPickerAnchorDetails({
  /// The first day of the month that is picked.
  required final NepaliDateTime? month,

  /// Whether the month picker is docked, and not in a dialog.
  required final bool isDocked,

  /// Whether the month picker is open.
  required final bool isOpen,

  /// Opens the month picker, or closes it if it is open and docked.
  required final VoidCallback toggle,
});

/// Adds a month picker to any widget, with a dialog on mobile screens and a
/// docked panel on desktop screens.
///
/// It keeps the picked month, chooses how to show the picker, and opens and
/// closes it. The [builder] only builds the widget that the user taps:
///
/// ```dart
/// NepaliMonthPickerAnchor(
///   firstMonth: NepaliDateTime(2070),
///   lastMonth: NepaliDateTime(2090, 12),
///   onMonthChanged: (month) => print(month),
///   builder: (context, details) => FilledButton(
///     onPressed: details.toggle,
///     child: Text(
///       switch (details.month) {
///         null => 'Select a month',
///         final month => NepaliDateFormat.yMMMM().format(month),
///       },
///     ),
///   ),
/// )
/// ```
///
/// See also:
///
///  * [NepaliMonthPickerField], a ready-made month field.
///  * [showNepaliMonthPicker], which shows only the dialog.
///  * [NepaliDatePickerAnchor], which picks a day.
class const NepaliMonthPickerAnchor({
  /// Builds the widget that opens the month picker.
  ///
  /// The docked panel is placed next to it.
  required final NepaliMonthPickerAnchorBuilder builder,

  /// The earliest month that the user can pick.
  required final NepaliDateTime firstMonth,

  /// The latest month that the user can pick.
  required final NepaliDateTime lastMonth,

  /// The month that is picked at first.
  ///
  /// If this changes, it replaces the picked month. It must be between
  /// [firstMonth] and [lastMonth], and satisfy the [selectableMonthPredicate].
  final NepaliDateTime? initialMonth,

  /// The month to highlight as the current one.
  ///
  /// Defaults to the month of today, according to [useNepalTime].
  final NepaliDateTime? currentMonth,

  /// Whether to choose between the dialog and the docked panel by the width of
  /// the window, or to always use one of them.
  final NepaliDatePickerMode mode = .adaptive,

  /// The window width from which the month picker is docked.
  ///
  /// Only used if the [mode] is [NepaliDatePickerMode.adaptive].
  final double dockedBreakpoint = kDockedDatePickerBreakpoint,

  /// Called with the first day of the month that the user confirms.
  final ValueChanged<NepaliDateTime>? onMonthChanged,

  /// Decides which months can be picked.
  final bool Function(NepaliDateTime month)? selectableMonthPredicate,

  /// Whether the user has to confirm the month that is selected in the
  /// docked panel.
  ///
  /// If false, the docked panel has no cancel and confirm buttons, and
  /// selecting a month picks it and closes the docked panel.
  ///
  /// Has no effect on the dialog.
  final bool requireConfirmation = true,

  /// The text at the top of the dialog.
  final String? helpText,

  /// The label of the cancel button.
  final String? cancelText,

  /// The label of the confirm button.
  final String? confirmText,

  /// Whether "today" is the current date in Nepal instead of on the device.
  final bool useNepalTime = false,

  /// Where the language is read from.
  final LanguageSource languageSource = .app,
  super.key,
}) extends StatefulWidget {
  @override
  State<NepaliMonthPickerAnchor> createState() =>
      _NepaliMonthPickerAnchorState();
}

class _NepaliMonthPickerAnchorState extends State<NepaliMonthPickerAnchor> {
  late NepaliDateTime? _month = monthOf(widget.initialMonth);

  @override
  void didUpdateWidget(NepaliMonthPickerAnchor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!isSameMonth(widget.initialMonth, oldWidget.initialMonth)) {
      _month = monthOf(widget.initialMonth);
    }
  }

  void _handleMonthChanged(NepaliDateTime month) {
    setState(() => _month = month);
    widget.onMonthChanged?.call(month);
  }

  Future<NepaliDateTime?> _showDialog() {
    return showNepaliMonthPicker(
      context: context,
      initialMonth: _month,
      firstMonth: widget.firstMonth,
      lastMonth: widget.lastMonth,
      currentMonth: widget.currentMonth,
      selectableMonthPredicate: widget.selectableMonthPredicate,
      helpText: widget.helpText,
      cancelText: widget.cancelText,
      confirmText: widget.confirmText,
      useNepalTime: widget.useNepalTime,
      languageSource: widget.languageSource,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdaptivePickerAnchor<NepaliDateTime>(
      mode: widget.mode,
      dockedBreakpoint: widget.dockedBreakpoint,
      showPickerDialog: _showDialog,
      onDialogPicked: _handleMonthChanged,
      panelBuilder: (context, close) => _DockedMonthPanel(
        anchor: widget,
        month: _month,
        onCanceled: close,
        onConfirmed: (month) {
          close();
          _handleMonthChanged(month);
        },
      ),
      builder: (context, state) => widget.builder(
        context,
        NepaliMonthPickerAnchorDetails(
          month: _month,
          isDocked: state.isDocked,
          isOpen: state.isOpen,
          toggle: state.toggle,
        ),
      ),
    );
  }
}

/// The docked panel, which keeps the selected month until it is confirmed, if
/// that is required.
class const _DockedMonthPanel({
  required final NepaliMonthPickerAnchor anchor,
  required final NepaliDateTime? month,
  required final VoidCallback onCanceled,
  required final ValueChanged<NepaliDateTime> onConfirmed,
}) extends StatefulWidget {
  @override
  State<_DockedMonthPanel> createState() => _DockedMonthPanelState();
}

class _DockedMonthPanelState extends State<_DockedMonthPanel> {
  late NepaliDateTime? _selectedMonth = widget.month;

  @override
  void didUpdateWidget(_DockedMonthPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!isSameMonth(widget.month, oldWidget.month)) {
      _selectedMonth = widget.month;
    }
  }

  void _handleMonthSelected(NepaliDateTime month) {
    setState(() => _selectedMonth = month);
    if (!widget.anchor.requireConfirmation) widget.onConfirmed(month);
  }

  @override
  Widget build(BuildContext context) {
    final anchor = widget.anchor;
    final theme = DatePickerTheme.of(context);
    final defaults = DockedDatePickerDefaults(context);
    final selectedMonth = _selectedMonth;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: selectMonthText(languageOf(context, anchor.languageSource)),
      child: Material(
        color: theme.backgroundColor ?? defaults.backgroundColor,
        elevation: theme.elevation ?? defaults.elevation,
        shadowColor: theme.shadowColor ?? defaults.shadowColor,
        surfaceTintColor: theme.surfaceTintColor ?? Colors.transparent,
        shape: theme.shape ?? defaults.shape,
        clipBehavior: .antiAlias,
        child: SizedBox(
          width: DockedDatePickerDefaults.width,
          // Don't attach to the scroll controller of the page around the picker.
          child: PrimaryScrollController.none(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: .min,
                children: [
                  const SizedBox(height: 4),
                  NepaliMonthPicker(
                    initialMonth: widget.month,
                    firstMonth: anchor.firstMonth,
                    lastMonth: anchor.lastMonth,
                    currentMonth: anchor.currentMonth,
                    selectableMonthPredicate: anchor.selectableMonthPredicate,
                    useNepalTime: anchor.useNepalTime,
                    languageSource: anchor.languageSource,
                    onMonthChanged: _handleMonthSelected,
                  ),
                  if (anchor.requireConfirmation)
                    MonthPickerActions(
                      cancelText: anchor.cancelText,
                      confirmText: anchor.confirmText,
                      onCancel: widget.onCanceled,
                      onConfirm: selectedMonth == null
                          ? null
                          : () => widget.onConfirmed(selectedMonth),
                    )
                  else
                    const SizedBox(
                      height: DockedDatePickerDefaults.bottomPadding,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
