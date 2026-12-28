// Copyright 2020 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';
import 'package:nepali_utils/nepali_utils.dart';

import 'calendar_system.dart';
import 'language_source.dart';
import 'nepali_calendar_delegate.dart';
import 'overrides/date_picker_dialog.dart';

/// Shows a dialog containing a Material Design date picker
/// with Bikram Sambat Calendar.
///
/// The returned [Future] resolves to the date selected by the user when the
/// user confirms the dialog. If the user cancels the dialog, null is returned.
///
/// If [showCalendarSwitch] is true, the header has a [CalendarSystemSwitch] to
/// switch between the Bikram Sambat and the Gregorian calendar. The result is a
/// [NepaliDateTime] whichever calendar is shown, and so are the dates passed to
/// [selectableDayPredicate]. Switching keeps the selected day, but discards
/// typed text that is not a valid date.
Future<NepaliDateTime?> showNepaliDatePicker({
  required BuildContext context,
  required NepaliDateTime firstDate,
  required NepaliDateTime lastDate,
  NepaliDateTime? initialDate,
  NepaliDateTime? currentDate,
  DatePickerEntryMode initialEntryMode = .calendar,
  SelectableDayPredicate? selectableDayPredicate,
  String? helpText,
  String? cancelText,
  String? confirmText,
  Locale? locale,
  bool barrierDismissible = true,
  Color? barrierColor,
  String? barrierLabel,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  TextDirection? textDirection,
  TransitionBuilder? builder,
  DatePickerMode initialDatePickerMode = .day,
  String? errorFormatText,
  String? errorInvalidText,
  String? fieldHintText,
  String? fieldLabelText,
  TextInputType? keyboardType,
  Offset? anchorPoint,
  ValueChanged<DatePickerEntryMode>? onDatePickerModeChange,
  Icon? switchToInputEntryModeIcon,
  Icon? switchToCalendarEntryModeIcon,

  /// Whether "today" is the current date in Nepal instead of on the device.
  bool useNepalTime = false,

  /// Where the picker's language is read from.
  LanguageSource languageSource = .app,

  /// Whether to show a [CalendarSystemSwitch] in the header.
  bool showCalendarSwitch = false,

  /// The calendar shown at first.
  CalendarSystem initialCalendarSystem = .bs,

  /// Called when another calendar is shown.
  ValueChanged<CalendarSystem>? onCalendarSystemChanged,
}) async {
  final calendarDelegate = NepaliCalendarDelegate(
    useNepalTime: useNepalTime,
    languageSource: languageSource,
  );

  // The dialog of material_ui can't change its calendar or its header.
  if (showCalendarSwitch || initialCalendarSystem != .bs) {
    initialDate = initialDate == null
        ? null
        : calendarDelegate.dateOnly(initialDate);
    firstDate = calendarDelegate.dateOnly(firstDate);
    lastDate = calendarDelegate.dateOnly(lastDate);
    assert(
      !lastDate.isBefore(firstDate),
      'lastDate $lastDate must be on or after firstDate $firstDate.',
    );
    assert(
      initialDate == null || !initialDate.isBefore(firstDate),
      'initialDate $initialDate must be on or after firstDate $firstDate.',
    );
    assert(
      initialDate == null || !initialDate.isAfter(lastDate),
      'initialDate $initialDate must be on or before lastDate $lastDate.',
    );
    assert(
      selectableDayPredicate == null ||
          initialDate == null ||
          selectableDayPredicate(initialDate),
      'Provided initialDate $initialDate must satisfy provided '
      'selectableDayPredicate.',
    );

    Widget dialog = NepaliDatePickerDialog(
      calendarDelegate: calendarDelegate,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      currentDate: calendarDelegate.dateOnly(
        currentDate ?? calendarDelegate.now(),
      ),
      showCalendarSwitch: showCalendarSwitch,
      initialCalendarSystem: initialCalendarSystem,
      onCalendarSystemChanged: onCalendarSystemChanged,
      initialEntryMode: initialEntryMode,
      selectableDayPredicate: selectableDayPredicate,
      helpText: helpText,
      cancelText: cancelText,
      confirmText: confirmText,
      initialCalendarMode: initialDatePickerMode,
      errorFormatText: errorFormatText,
      errorInvalidText: errorInvalidText,
      fieldHintText: fieldHintText,
      fieldLabelText: fieldLabelText,
      keyboardType: keyboardType,
      onDatePickerModeChange: onDatePickerModeChange,
      switchToInputEntryModeIcon: switchToInputEntryModeIcon,
      switchToCalendarEntryModeIcon: switchToCalendarEntryModeIcon,
    );
    if (textDirection != null) {
      dialog = Directionality(textDirection: textDirection, child: dialog);
    }
    if (locale ?? DatePickerTheme.of(context).locale case final locale?) {
      dialog = Localizations.override(
        context: context,
        locale: locale,
        child: dialog,
      );
    }

    return showDialog<NepaliDateTime>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierColor: barrierColor,
      barrierLabel: barrierLabel,
      useRootNavigator: useRootNavigator,
      routeSettings: routeSettings,
      builder: (context) => builder?.call(context, dialog) ?? dialog,
      anchorPoint: anchorPoint,
    );
  }

  final date = await showDatePicker(
    context: context,
    firstDate: firstDate,
    lastDate: lastDate,
    initialDate: initialDate,
    currentDate: currentDate,
    initialEntryMode: initialEntryMode,
    selectableDayPredicate: selectableDayPredicate,
    helpText: helpText,
    cancelText: cancelText,
    confirmText: confirmText,
    locale: locale,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor,
    barrierLabel: barrierLabel,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    textDirection: textDirection,
    builder: builder,
    initialDatePickerMode: initialDatePickerMode,
    errorFormatText: errorFormatText,
    errorInvalidText: errorInvalidText,
    fieldHintText: fieldHintText,
    fieldLabelText: fieldLabelText,
    keyboardType: keyboardType,
    anchorPoint: anchorPoint,
    onDatePickerModeChange: onDatePickerModeChange,
    switchToInputEntryModeIcon: switchToInputEntryModeIcon,
    switchToCalendarEntryModeIcon: switchToCalendarEntryModeIcon,
    calendarDelegate: calendarDelegate,
  );

  return date as NepaliDateTime?;
}

/// Shows a full screen modal dialog containing a Material Design date range
/// picker with Bikram Sambat Calendar.
///
/// The returned [Future] resolves to the [DateTimeRange] selected by the user
/// when the user saves their selection. If the user cancels the dialog, null is
/// returned.
Future<DateTimeRange<NepaliDateTime>?> showNepaliDateRangePicker({
  required BuildContext context,
  required NepaliDateTime firstDate,
  required NepaliDateTime lastDate,
  DateTimeRange<NepaliDateTime>? initialDateRange,
  NepaliDateTime? currentDate,
  DatePickerEntryMode initialEntryMode = .calendar,
  String? helpText,
  String? cancelText,
  String? confirmText,
  String? saveText,
  String? errorFormatText,
  String? errorInvalidText,
  String? errorInvalidRangeText,
  String? fieldStartHintText,
  String? fieldEndHintText,
  String? fieldStartLabelText,
  String? fieldEndLabelText,
  Locale? locale,
  bool barrierDismissible = true,
  Color? barrierColor,
  String? barrierLabel,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  TextDirection? textDirection,
  TransitionBuilder? builder,
  Offset? anchorPoint,
  TextInputType keyboardType = .datetime,
  Icon? switchToInputEntryModeIcon,
  Icon? switchToCalendarEntryModeIcon,
  SelectableDayForRangePredicate? selectableDayPredicate,

  /// Whether "today" is the current date in Nepal instead of on the device.
  bool useNepalTime = false,

  /// Where the picker's language is read from.
  LanguageSource languageSource = .app,
}) async {
  final dateRange = await showDateRangePicker(
    context: context,
    firstDate: firstDate,
    lastDate: lastDate,
    initialDateRange: initialDateRange,
    currentDate: currentDate,
    initialEntryMode: initialEntryMode,
    helpText: helpText,
    cancelText: cancelText,
    confirmText: confirmText,
    saveText: saveText,
    errorFormatText: errorFormatText,
    errorInvalidText: errorInvalidText,
    errorInvalidRangeText: errorInvalidRangeText,
    fieldStartHintText: fieldStartHintText,
    fieldEndHintText: fieldEndHintText,
    fieldStartLabelText: fieldStartLabelText,
    fieldEndLabelText: fieldEndLabelText,
    locale: locale,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor,
    barrierLabel: barrierLabel,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    textDirection: textDirection,
    builder: builder,
    anchorPoint: anchorPoint,
    keyboardType: keyboardType,
    switchToInputEntryModeIcon: switchToInputEntryModeIcon,
    switchToCalendarEntryModeIcon: switchToCalendarEntryModeIcon,
    selectableDayPredicate: selectableDayPredicate,
    calendarDelegate: NepaliCalendarDelegate(
      useNepalTime: useNepalTime,
      languageSource: languageSource,
    ),
  );

  if (dateRange == null) return null;

  // NepaliCalendarDelegate only produces NepaliDateTime values.
  return DateTimeRange(
    start: dateRange.start as NepaliDateTime,
    end: dateRange.end as NepaliDateTime,
  );
}
