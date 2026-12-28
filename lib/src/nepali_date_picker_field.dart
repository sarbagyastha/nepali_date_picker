// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// @docImport 'material.dart';
library;

import 'package:material_ui/material_ui.dart';
import 'package:nepali_utils/nepali_utils.dart';

import 'nepali_date_picker_anchor.dart';
import 'calendar_system.dart';
import 'docked/docked_calendar_delegate.dart';
import 'docked/docked_date_field.dart';
import 'gregorian_delegate.dart';
import 'language_source.dart';
import 'nepali_calendar_delegate.dart';
import 'nepali_docked_date_picker.dart';

/// A date field that opens a dialog on mobile screens, and a docked calendar on
/// desktop screens.
///
/// All dates are [NepaliDateTime]s, whichever calendar is shown.
///
/// ```dart
/// NepaliDatePickerField(
///   initialDate: NepaliDateTime(2083, 5, 1),
///   firstDate: NepaliDateTime(2070),
///   lastDate: NepaliDateTime(2090, 12, 30),
///   onDateChanged: (date) => print(date),
/// )
/// ```
///
/// The picked date and the calendar system are kept when the window is resized
/// across the [dockedBreakpoint].
///
/// See also:
///
///  * [NepaliDatePickerAnchor], to build your own component instead of a date field.
///  * [showNepaliDatePicker], which shows the dialog.
///  * [NepaliDockedDatePicker], the field that always has a docked calendar.
class const NepaliDatePickerField({
  /// The earliest date that the user can pick.
  required final NepaliDateTime firstDate,

  /// The latest date that the user can pick.
  required final NepaliDateTime lastDate,

  /// The date shown at first.
  ///
  /// If this changes, the field shows the new date. It must be between
  /// [firstDate] and [lastDate], and satisfy the [selectableDayPredicate].
  final NepaliDateTime? initialDate,

  /// The date to highlight as today.
  ///
  /// Defaults to the current date, according to [useNepalTime].
  final NepaliDateTime? currentDate,

  /// Whether to choose between the dialog and the docked calendar by the width
  /// of the window, or to always use one of them.
  final NepaliDatePickerMode mode = .adaptive,

  /// The window width from which the calendar is docked.
  ///
  /// Only used if the [mode] is [NepaliDatePickerMode.adaptive].
  final double dockedBreakpoint = kDockedDatePickerBreakpoint,

  /// Whether the user can type in the field if it opens a dialog.
  ///
  /// If false, a tap anywhere in the field opens the dialog. If true, only the
  /// calendar button does.
  ///
  /// The user can always type in the field if the calendar is docked.
  final bool canTypeInDialogMode = false,

  /// Called when the user confirms a day in the calendar, or submits a valid
  /// date in the field.
  final ValueChanged<NepaliDateTime>? onDateChanged,

  /// Called with the date in the field when an enclosing [Form] is saved.
  final ValueChanged<NepaliDateTime>? onDateSaved,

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

  /// Whether the user has to confirm the day that is selected in the
  /// docked calendar.
  ///
  /// If false, the docked calendar has no cancel and confirm buttons, and
  /// selecting a day picks it and closes the docked calendar.
  ///
  /// Has no effect on the dialog.
  final bool requireConfirmation = true,

  /// The text at the top of the dialog.
  final String? helpText,

  /// Whether the dialog first shows a calendar or a text field.
  final DatePickerEntryMode initialEntryMode = .calendar,

  /// The label of the cancel button.
  final String? cancelText,

  /// The label of the confirm button.
  final String? confirmText,

  /// The error text shown if the text in the field is not a date.
  final String? errorFormatText,

  /// The error text shown if the date in the field can't be picked.
  final String? errorInvalidText,

  /// The hint text of the field. Defaults to the date format.
  final String? fieldHintText,

  /// The label text of the field.
  final String? fieldLabelText,

  /// Whether an empty field is valid.
  final bool acceptEmptyDate = false,

  /// The focus node of the field.
  final FocusNode? focusNode,

  /// Whether "today" is the current date in Nepal instead of on the device.
  final bool useNepalTime = false,

  /// Where the language of the Bikram Sambat calendar and of the
  /// [CalendarSystemSwitch] is read from.
  final LanguageSource languageSource = .app,
  super.key,
}) extends StatefulWidget {
  @override
  State<NepaliDatePickerField> createState() => _NepaliDatePickerFieldState();
}

class _NepaliDatePickerFieldState extends State<NepaliDatePickerField> {
  final FocusNode _buttonFocusNode = FocusNode(
    debugLabel: 'Date picker field button',
  );

  late NepaliDateTime? _date = widget.initialDate;

  /// The valid date that is typed in the field, but not yet submitted.
  ///
  /// Only used if the field opens a dialog.
  NepaliDateTime? _typedDate;

  /// Changes when the field must replace its text.
  int _fieldRevision = 0;

  @override
  void didUpdateWidget(NepaliDatePickerField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!isSameInstant(widget.initialDate, oldWidget.initialDate) &&
        !isSameInstant(widget.initialDate, _date)) {
      _setDate(widget.initialDate);
    }
  }

  @override
  void dispose() {
    _buttonFocusNode.dispose();
    super.dispose();
  }

  void _setDate(NepaliDateTime? date) {
    _date = date;
    _typedDate = null;
    _fieldRevision++;
  }

  void _handleDateChanged(NepaliDateTime date) {
    setState(() => _setDate(date));
    widget.onDateChanged?.call(date);
  }

  void _handleDateSaved(NepaliDateTime date) {
    setState(() => _setDate(date));
    widget.onDateSaved?.call(date);
  }

  void _handleCalendarSystemChanged(CalendarSystem calendarSystem) {
    setState(() => _fieldRevision++);
    widget.onCalendarSystemChanged?.call(calendarSystem);
  }

  Widget _buildDialogField(
    BuildContext context,
    NepaliDatePickerAnchorDetails details,
  ) {
    final nepaliDelegate = NepaliCalendarDelegate(
      useNepalTime: widget.useNepalTime,
      languageSource: widget.languageSource,
    );
    final CalendarDelegate<DateTime> delegate =
        switch (details.calendarSystem) {
          .bs => nepaliDelegate,
          .ad => const LenientGregorianDelegate(),
        };
    // At midnight in Bikram Sambat first, because a date in Nepal time could
    // otherwise be on another day after converting it to local time.
    DateTime convert(NepaliDateTime date) =>
        convertDate(delegate, nepaliDelegate.dateOnly(date));

    final date = details.date;
    final isSelectable = widget.selectableDayPredicate;
    final canType = widget.canTypeInDialogMode;

    return DockedDateField(
      date: date == null ? null : convert(date),
      revision: _fieldRevision,
      firstDate: convert(widget.firstDate),
      lastDate: convert(widget.lastDate),
      calendarDelegate: delegate,
      onDateTyped: (date) => setState(
        () => _typedDate = date == null
            ? null
            : nepaliDelegate.fromDateTime(date),
      ),
      onDateSubmitted: (date) =>
          _handleDateChanged(nepaliDelegate.fromDateTime(date)),
      onDateSaved: (date) =>
          _handleDateSaved(nepaliDelegate.fromDateTime(date)),
      selectableDayPredicate: isSelectable == null
          ? null
          : (date) => isSelectable(nepaliDelegate.fromDateTime(date)),
      errorFormatText: widget.errorFormatText,
      errorInvalidText: widget.errorInvalidText,
      fieldHintText: widget.fieldHintText,
      fieldLabelText: widget.fieldLabelText,
      acceptEmptyDate: widget.acceptEmptyDate,
      focusNode: widget.focusNode,
      readOnly: !canType,
      onTap: canType ? null : details.toggle,
      suffixIcon: IconButton(
        focusNode: _buttonFocusNode,
        icon: const Icon(Icons.calendar_today_outlined),
        tooltip: MaterialLocalizations.of(context).calendarModeButtonLabel,
        onPressed: () {
          // The focus returns here when the dialog closes. In the field, it
          // would open the keyboard again.
          if (canType) _buttonFocusNode.requestFocus();
          details.toggle();
        },
      ),
    );
  }

  /// Has its own docked calendar, which follows the field while typing.
  Widget _buildDockedPicker(NepaliDatePickerAnchorDetails details) {
    return NepaliDockedDatePicker(
      initialDate: details.date,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      currentDate: widget.currentDate,
      onDateChanged: _handleDateChanged,
      onDateSaved: _handleDateSaved,
      selectableDayPredicate: widget.selectableDayPredicate,
      initialCalendarSystem: details.calendarSystem,
      onCalendarSystemChanged: details.onCalendarSystemChanged,
      showCalendarSwitch: widget.showCalendarSwitch,
      headerBuilder: widget.headerBuilder,
      requireConfirmation: widget.requireConfirmation,
      cancelText: widget.cancelText,
      confirmText: widget.confirmText,
      errorFormatText: widget.errorFormatText,
      errorInvalidText: widget.errorInvalidText,
      fieldHintText: widget.fieldHintText,
      fieldLabelText: widget.fieldLabelText,
      acceptEmptyDate: widget.acceptEmptyDate,
      focusNode: widget.focusNode,
      useNepalTime: widget.useNepalTime,
      languageSource: widget.languageSource,
    );
  }

  @override
  Widget build(BuildContext context) {
    return NepaliDatePickerAnchor(
      mode: widget.mode,
      dockedBreakpoint: widget.dockedBreakpoint,
      initialDate: _typedDate ?? _date,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
      currentDate: widget.currentDate,
      onDateChanged: _handleDateChanged,
      selectableDayPredicate: widget.selectableDayPredicate,
      initialCalendarSystem: widget.initialCalendarSystem,
      onCalendarSystemChanged: _handleCalendarSystemChanged,
      showCalendarSwitch: widget.showCalendarSwitch,
      requireConfirmation: widget.requireConfirmation,
      helpText: widget.helpText,
      initialEntryMode: widget.initialEntryMode,
      cancelText: widget.cancelText,
      confirmText: widget.confirmText,
      errorFormatText: widget.errorFormatText,
      errorInvalidText: widget.errorInvalidText,
      fieldHintText: widget.fieldHintText,
      fieldLabelText: widget.fieldLabelText,
      useNepalTime: widget.useNepalTime,
      languageSource: widget.languageSource,
      builder: (context, details) => details.isDocked
          ? _buildDockedPicker(details)
          : _buildDialogField(context, details),
    );
  }
}
