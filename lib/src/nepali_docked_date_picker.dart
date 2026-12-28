// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';
import 'package:nepali_utils/nepali_utils.dart';

import 'docked/docked_date_picker.dart';
import 'language_source.dart';
import 'nepali_calendar_delegate.dart';
import 'utils.dart';

/// A calendar that a [NepaliDockedDatePicker] can show.
enum CalendarSystem {
  /// The Bikram Sambat calendar.
  bs,

  /// The Gregorian calendar.
  ad,
}

/// A button to switch between the Bikram Sambat and the Gregorian calendar.
///
/// [NepaliDockedDatePicker] shows it by default. Use it directly to add it to a
/// custom [NepaliDockedDatePicker.headerBuilder].
class const CalendarSystemSwitch({
  /// The calendar that is selected.
  required final CalendarSystem value,

  /// Called when the user selects the other calendar.
  ///
  /// The button is disabled if this is null.
  required final ValueChanged<CalendarSystem>? onChanged,

  /// Where the language of the labels is read from.
  final LanguageSource languageSource = .app,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isNepali = languageOf(context, languageSource) == .nepali;
    final onChanged = this.onChanged;

    return SegmentedButton<CalendarSystem>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: .bs,
          label: Text(isNepali ? 'बि.सं.' : 'BS'),
          tooltip: isNepali ? 'बिक्रम सम्बत्' : 'Bikram Sambat',
        ),
        ButtonSegment(
          value: .ad,
          label: Text(isNepali ? 'ई.सं.' : 'AD'),
          tooltip: isNepali ? 'ईस्वी सम्बत्' : 'Gregorian',
        ),
      ],
      selected: {value},
      onSelectionChanged: onChanged == null
          ? null
          : (selection) => onChanged(selection.single),
    );
  }
}

/// Signature for a function that builds the header of a
/// [NepaliDockedDatePicker].
typedef NepaliDockedDatePickerHeaderBuilder = Widget Function(
  BuildContext context,
  NepaliDockedDatePickerHeaderDetails details,
);

/// Details for building a header in a [NepaliDockedDatePickerHeaderBuilder].
@immutable
class const NepaliDockedDatePickerHeaderDetails({
  /// The calendar that is shown.
  required final CalendarSystem calendarSystem,

  /// Shows another calendar.
  required final ValueChanged<CalendarSystem> onCalendarSystemChanged,

  /// The day that is selected, but possibly not yet confirmed.
  required final NepaliDateTime? selectedDate,

  /// The month that is shown.
  ///
  /// This is a [NepaliDateTime] only if the [calendarSystem] is
  /// [CalendarSystem.bs], because the months of the calendars don't align.
  required final DateTime displayedMonth,
});

/// A Material Design docked date picker that can switch between the Bikram
/// Sambat (BS) and the Gregorian (AD) calendar.
///
/// Shows a date field with a calendar that opens next to it. All dates are
/// [NepaliDateTime]s, whichever calendar is shown. Use
/// [NepaliDateTime.toDateTime] to get the Gregorian date.
///
/// ```dart
/// NepaliDockedDatePicker(
///   initialDate: NepaliDateTime(2083, 5, 1),
///   firstDate: NepaliDateTime(2070),
///   lastDate: NepaliDateTime(2090, 12, 30),
///   onDateChanged: (date) => print(date),
/// )
/// ```
///
/// Switching the calendar converts the selected day and a typed date, but
/// discards typed text that is not a valid date.
///
/// See also:
///
///  * `DockedDatePicker` in `package:nepali_date_picker/docked_date_picker.dart`,
///    the same picker for a single calendar of any kind.
class const NepaliDockedDatePicker({
  /// The earliest date that the user can pick.
  required final NepaliDateTime firstDate,

  /// The latest date that the user can pick.
  required final NepaliDateTime lastDate,

  /// The date shown at first.
  ///
  /// If this changes, the picker shows the new date.
  final NepaliDateTime? initialDate,

  /// The date to highlight as today.
  ///
  /// Defaults to the current date, according to [useNepalTime].
  final NepaliDateTime? currentDate,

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

  /// Whether to show a [CalendarSystemSwitch] above the calendar.
  ///
  /// Has no effect if there is a [headerBuilder].
  final bool showCalendarSwitch = true,

  /// Builds a widget above the calendar, instead of the default
  /// [CalendarSystemSwitch].
  ///
  /// It must not open another overlay, such as a menu, because a tap in it
  /// closes the picker.
  final NepaliDockedDatePickerHeaderBuilder? headerBuilder,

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
  ///
  /// The Gregorian calendar always uses the app's [MaterialLocalizations].
  final LanguageSource languageSource = .app,
  super.key,
}) extends StatefulWidget {
  @override
  State<NepaliDockedDatePicker> createState() => _NepaliDockedDatePickerState();
}

class _NepaliDockedDatePickerState extends State<NepaliDockedDatePicker> {
  late CalendarSystem _calendarSystem = widget.initialCalendarSystem;

  NepaliCalendarDelegate get _nepaliDelegate => NepaliCalendarDelegate(
    useNepalTime: widget.useNepalTime,
    languageSource: widget.languageSource,
  );

  void _showCalendarSystem(CalendarSystem calendarSystem) {
    if (calendarSystem == _calendarSystem) return;
    setState(() => _calendarSystem = calendarSystem);
    widget.onCalendarSystemChanged?.call(calendarSystem);
  }

  Widget _buildHeader(NepaliDockedDatePickerHeaderDetails details) {
    if (widget.headerBuilder case final builder?) {
      return builder(context, details);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: CalendarSystemSwitch(
        value: details.calendarSystem,
        onChanged: details.onCalendarSystemChanged,
        languageSource: widget.languageSource,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final delegate = _nepaliDelegate;
    final initialDate = widget.initialDate;
    final onDateChanged = widget.onDateChanged;
    final onDateSaved = widget.onDateSaved;
    final isSelectable = widget.selectableDayPredicate;
    final firstDate = delegate.dateOnly(widget.firstDate);
    final lastDate = delegate.dateOnly(widget.lastDate);

    // The dates are passed at midnight in Bikram Sambat. A date in Nepal time
    // could otherwise be on another day after converting it to local time.
    return DockedDatePicker(
      calendarDelegate: switch (_calendarSystem) {
        .bs => delegate,
        .ad => const _GregorianDelegate(),
      },
      initialDate: initialDate == null ? null : delegate.dateOnly(initialDate),
      firstDate: firstDate,
      lastDate: lastDate,
      currentDate: delegate.dateOnly(widget.currentDate ?? delegate.now()),
      onDateChanged: onDateChanged == null
          ? null
          : (date) => onDateChanged(delegate.fromDateTime(date)),
      onDateSaved: onDateSaved == null
          ? null
          : (date) => onDateSaved(delegate.fromDateTime(date)),
      selectableDayPredicate: isSelectable == null
          ? null
          : (date) =>
                // Dates outside of the range may not exist in Bikram Sambat.
                date.microsecondsSinceEpoch >=
                    firstDate.microsecondsSinceEpoch &&
                date.microsecondsSinceEpoch <=
                    lastDate.microsecondsSinceEpoch &&
                isSelectable(delegate.fromDateTime(date)),
      headerBuilder: widget.headerBuilder == null && !widget.showCalendarSwitch
          ? null
          : (context, details) => _buildHeader(
              NepaliDockedDatePickerHeaderDetails(
                calendarSystem: _calendarSystem,
                onCalendarSystemChanged: _showCalendarSystem,
                selectedDate: switch (details.selectedDate) {
                  null => null,
                  final date => delegate.fromDateTime(date),
                },
                displayedMonth: details.displayedMonth,
              ),
            ),
      cancelText: widget.cancelText,
      confirmText: widget.confirmText,
      errorFormatText: widget.errorFormatText,
      errorInvalidText: widget.errorInvalidText,
      fieldHintText: widget.fieldHintText,
      fieldLabelText: widget.fieldLabelText,
      acceptEmptyDate: widget.acceptEmptyDate,
      focusNode: widget.focusNode,
    );
  }
}

/// A Gregorian calendar that also accepts dates typed with ASCII digits or
/// slashes in Nepali, where [MaterialLocalizations] only accepts the likes of
/// `२०२४-०४-२७` although its help text is `yyyy/mm/dd`.
class const _GregorianDelegate() extends GregorianCalendarDelegate {
  @override
  DateTime? parseCompactDate(
    String? inputString,
    MaterialLocalizations localizations,
  ) {
    if (inputString == null || localizations is! MaterialLocalizationNe) {
      return super.parseCompactDate(inputString, localizations);
    }
    return super.parseCompactDate(
      toDevanagariDigits(inputString.trim()).replaceAll('/', '-'),
      localizations,
    );
  }
}
