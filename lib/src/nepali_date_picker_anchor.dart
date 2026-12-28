// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// @docImport 'nepali_date_picker_field.dart';
library;

import 'package:material_ui/material_ui.dart';
import 'package:nepali_utils/nepali_utils.dart';

import 'calendar_system.dart';
import 'docked/docked_calendar_delegate.dart';
import 'docked/docked_date_picker_panel.dart';
import 'docked/docked_panel_anchor.dart';
import 'gregorian_delegate.dart';
import 'language_source.dart';
import 'material.dart';
import 'nepali_calendar_delegate.dart';
import 'nepali_docked_date_picker.dart';

/// The default window width, in logical pixels, from which the calendar is
/// docked instead of shown in a dialog.
///
/// Material Design calls narrower windows compact.
const double kDockedDatePickerBreakpoint = 600.0;

/// How an [NepaliDatePickerAnchor] or a [NepaliDatePickerField] shows its calendar.
enum NepaliDatePickerMode {
  /// In a dialog if the window is narrow, and docked otherwise.
  adaptive,

  /// Always in a dialog.
  dialog,

  /// Always docked.
  docked,
}

/// Signature for a function that builds the widget that opens an
/// [NepaliDatePickerAnchor].
typedef NepaliDatePickerAnchorBuilder = Widget Function(
  BuildContext context,
  NepaliDatePickerAnchorDetails details,
);

/// Details for building a widget in an [NepaliDatePickerAnchorBuilder].
@immutable
class const NepaliDatePickerAnchorDetails({
  /// The date that is picked.
  required final NepaliDateTime? date,

  /// The calendar that the user has chosen.
  required final CalendarSystem calendarSystem,

  /// Shows another calendar.
  required final ValueChanged<CalendarSystem> onCalendarSystemChanged,

  /// Whether the calendar is docked, and not in a dialog.
  required final bool isDocked,

  /// Whether the calendar is open.
  required final bool isOpen,

  /// Opens the calendar, or closes it if it is open and docked.
  required final VoidCallback toggle,
});

/// Adds a date picker to any widget, with a dialog on mobile screens and a
/// docked calendar on desktop screens.
///
/// Use this to build your own date picker component. It keeps the picked date,
/// chooses how to show the calendar, and opens and closes it. The [builder] only
/// builds the widget that the user taps:
///
/// ```dart
/// NepaliDatePickerAnchor(
///   firstDate: NepaliDateTime(2070),
///   lastDate: NepaliDateTime(2090, 12, 30),
///   onDateChanged: (date) => print(date),
///   builder: (context, details) => FilledButton(
///     onPressed: details.toggle,
///     child: Text(
///       switch (details.date) {
///         null => 'Select a date',
///         final date => NepaliDateFormat.yMMMMd().format(date),
///       },
///     ),
///   ),
/// )
/// ```
///
/// The picked date and the calendar system are kept when the window is resized
/// across the [dockedBreakpoint]. A docked calendar is then closed.
///
/// See also:
///
///  * [NepaliDatePickerField], a ready-made date field.
///  * [showNepaliDatePicker], which shows only the dialog.
class const NepaliDatePickerAnchor({
  /// Builds the widget that opens the calendar.
  ///
  /// The docked calendar is placed next to it.
  required final NepaliDatePickerAnchorBuilder builder,

  /// The earliest date that the user can pick.
  required final NepaliDateTime firstDate,

  /// The latest date that the user can pick.
  required final NepaliDateTime lastDate,

  /// The date that is picked at first.
  ///
  /// If this changes, it replaces the picked date. It must be between
  /// [firstDate] and [lastDate], and satisfy the [selectableDayPredicate].
  final NepaliDateTime? initialDate,

  /// The date to highlight as today.
  ///
  /// Defaults to the current date, according to [useNepalTime].
  final NepaliDateTime? currentDate,

  /// Whether to choose between the dialog and the docked calendar by the width
  /// of the window, or to always use one of them.
  ///
  /// Set this to choose by something else, such as the platform.
  final NepaliDatePickerMode mode = .adaptive,

  /// The window width from which the calendar is docked.
  ///
  /// Only used if the [mode] is [NepaliDatePickerMode.adaptive].
  final double dockedBreakpoint = kDockedDatePickerBreakpoint,

  /// Called when the user confirms a day.
  final ValueChanged<NepaliDateTime>? onDateChanged,

  /// Decides which dates can be picked, in either calendar.
  final bool Function(NepaliDateTime date)? selectableDayPredicate,

  /// The calendar shown at first.
  final CalendarSystem initialCalendarSystem = .bs,

  /// Called when another calendar is shown.
  final ValueChanged<CalendarSystem>? onCalendarSystemChanged,

  /// Whether to show a [CalendarSystemSwitch] with the calendar.
  final bool showCalendarSwitch = true,

  /// Builds a widget above the docked calendar, instead of the default
  /// [CalendarSystemSwitch].
  ///
  /// Has no effect on the dialog. See [NepaliDockedDatePicker.headerBuilder].
  final NepaliDockedDatePickerHeaderBuilder? headerBuilder,

  /// The text at the top of the dialog.
  final String? helpText,

  /// Whether the dialog first shows a calendar or a text field.
  final DatePickerEntryMode initialEntryMode = .calendar,

  /// The label of the cancel button.
  final String? cancelText,

  /// The label of the confirm button.
  final String? confirmText,

  /// The error text shown if the text in the field of the dialog is not a date.
  final String? errorFormatText,

  /// The error text shown if the date in the field of the dialog can't be
  /// picked.
  final String? errorInvalidText,

  /// The hint text of the field of the dialog.
  final String? fieldHintText,

  /// The label text of the field of the dialog.
  final String? fieldLabelText,

  /// Whether "today" is the current date in Nepal instead of on the device.
  final bool useNepalTime = false,

  /// Where the language of the Bikram Sambat calendar and of the
  /// [CalendarSystemSwitch] is read from.
  final LanguageSource languageSource = .app,
  super.key,
}) extends StatefulWidget {
  @override
  State<NepaliDatePickerAnchor> createState() => _NepaliDatePickerAnchorState();
}

class _NepaliDatePickerAnchorState extends State<NepaliDatePickerAnchor> {
  final OverlayPortalController _controller = OverlayPortalController();
  final FocusNode _childFocusNode = FocusNode(
    debugLabel: 'Date picker anchor',
    skipTraversal: true,
  );
  final FocusNode _panelFocusNode = FocusNode(
    debugLabel: 'Date picker anchor panel',
    canRequestFocus: false,
    skipTraversal: true,
  );

  late CalendarSystem _calendarSystem = widget.initialCalendarSystem;
  late NepaliDateTime? _date = widget.initialDate;
  bool _isDialogOpen = false;

  NepaliCalendarDelegate get _nepaliDelegate => NepaliCalendarDelegate(
    useNepalTime: widget.useNepalTime,
    languageSource: widget.languageSource,
  );

  @override
  void didUpdateWidget(NepaliDatePickerAnchor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!isSameInstant(widget.initialDate, oldWidget.initialDate)) {
      _date = widget.initialDate;
    }
  }

  @override
  void dispose() {
    _childFocusNode.dispose();
    _panelFocusNode.dispose();
    super.dispose();
  }

  void _handleDateChanged(NepaliDateTime date) {
    setState(() => _date = date);
    widget.onDateChanged?.call(date);
  }

  void _handleCalendarSystemChanged(CalendarSystem calendarSystem) {
    // The dialog can outlive this widget.
    if (!mounted || calendarSystem == _calendarSystem) return;
    setState(() => _calendarSystem = calendarSystem);
    widget.onCalendarSystemChanged?.call(calendarSystem);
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

    final delegate = _nepaliDelegate;
    final isSelectable = widget.selectableDayPredicate;
    final NepaliDateTime? date;
    try {
      date = await showNepaliDatePicker(
        context: context,
        initialDate: _date,
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
        currentDate: widget.currentDate,
        selectableDayPredicate: isSelectable == null
            ? null
            : (date) => isSelectable(delegate.fromDateTime(date)),
        initialEntryMode: widget.initialEntryMode,
        helpText: widget.helpText,
        cancelText: widget.cancelText,
        confirmText: widget.confirmText,
        errorFormatText: widget.errorFormatText,
        errorInvalidText: widget.errorInvalidText,
        fieldHintText: widget.fieldHintText,
        fieldLabelText: widget.fieldLabelText,
        useNepalTime: widget.useNepalTime,
        languageSource: widget.languageSource,
        showCalendarSwitch: widget.showCalendarSwitch,
        initialCalendarSystem: _calendarSystem,
        onCalendarSystemChanged: _handleCalendarSystemChanged,
      );
    } finally {
      if (mounted) setState(() => _isDialogOpen = false);
    }
    if (date != null && mounted) _handleDateChanged(date);
  }

  Widget _buildPanel(BuildContext context) {
    final delegate = _nepaliDelegate;
    // The dates are passed at midnight in Bikram Sambat. A date in Nepal time
    // could otherwise be on another day after converting it to local time.
    final date = _date;
    final firstDate = delegate.dateOnly(widget.firstDate);
    final lastDate = delegate.dateOnly(widget.lastDate);

    return DockedDatePickerPanel(
      calendarDelegate: switch (_calendarSystem) {
        .bs => delegate,
        .ad => const LenientGregorianDelegate(),
      },
      initialDate: date == null ? null : delegate.dateOnly(date),
      firstDate: firstDate,
      lastDate: lastDate,
      currentDate: delegate.dateOnly(widget.currentDate ?? delegate.now()),
      selectableDayPredicate: nepaliDockedPredicate(
        delegate: delegate,
        firstDate: firstDate,
        lastDate: lastDate,
        isSelectable: widget.selectableDayPredicate,
      ),
      headerBuilder: nepaliDockedHeader(
        delegate: delegate,
        calendarSystem: _calendarSystem,
        onCalendarSystemChanged: _handleCalendarSystemChanged,
        showCalendarSwitch: widget.showCalendarSwitch,
        headerBuilder: widget.headerBuilder,
      ),
      cancelText: widget.cancelText,
      confirmText: widget.confirmText,
      onConfirmed: (date) {
        _closePanel();
        _handleDateChanged(delegate.fromDateTime(date));
      },
      onCanceled: _closePanel,
    );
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
      panelBuilder: (context) =>
          isDocked ? _buildPanel(context) : const SizedBox.shrink(),
      child: FocusTraversalOrder(
        order: const NumericFocusOrder(0),
        child: Focus(
          focusNode: _childFocusNode,
          child: Builder(
            builder: (context) => widget.builder(
              context,
              NepaliDatePickerAnchorDetails(
                date: _date,
                calendarSystem: _calendarSystem,
                onCalendarSystemChanged: _handleCalendarSystemChanged,
                isDocked: isDocked,
                isOpen: isDocked ? _controller.isShowing : _isDialogOpen,
                toggle: () => _toggle(isDocked: isDocked),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
