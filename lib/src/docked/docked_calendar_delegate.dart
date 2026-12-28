// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// @docImport 'docked_date_picker.dart';
library;

import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

/// The operations that a [DockedDatePicker] needs in addition to those of
/// [CalendarDelegate].
///
/// Implement this in a [CalendarDelegate] to name the months in the month menu,
/// and to let [DockedDatePicker.calendarDelegate] change to or from that
/// calendar while the picker is in use.
///
/// [GregorianCalendarDelegate] is supported without implementing this.
///
/// See also:
///
///  * [CalendarDelegate], which defines a calendar system.
abstract interface class DockedCalendarDelegate {
  /// Formats the name of the given [month] of [year], without the year.
  ///
  /// If [abbreviated] is true, returns a short form that fits in a button.
  ///
  /// Examples:
  ///
  /// - US English: August, or Aug if abbreviated
  String formatMonth(
    int year,
    int month,
    MaterialLocalizations localizations, {
    bool abbreviated = false,
  });

  /// Returns the same day as [date] in this calendar, at midnight.
  ///
  /// The [date] can belong to any calendar, so its year, month and day must not
  /// be used directly. Use its [DateTime.microsecondsSinceEpoch] instead.
  DateTime fromDateTime(DateTime date);
}

/// Returns the same day as [date] in the calendar of [delegate].
DateTime convertDate(CalendarDelegate<DateTime> delegate, DateTime date) {
  return switch (delegate) {
    final DockedCalendarDelegate docked => docked.fromDateTime(date),
    // Rebuild the date from its instant, because `dateOnly` would copy the year,
    // month and day of the other calendar.
    GregorianCalendarDelegate() => delegate.dateOnly(
      DateTime.fromMicrosecondsSinceEpoch(date.microsecondsSinceEpoch, isUtc: date.isUtc),
    ),
    _ => delegate.dateOnly(date),
  };
}

/// Whether [a] and [b] are at the same instant, or are both null.
///
/// Dates of different calendars at the same instant are the same day, but their
/// [DateTime.==] doesn't always say so.
bool isSameInstant(DateTime? a, DateTime? b) {
  return a?.microsecondsSinceEpoch == b?.microsecondsSinceEpoch;
}

/// Whether [a] and [b] have the same type, year, month and day.
bool isSameDate(DateTime? a, DateTime? b) {
  return a.runtimeType == b.runtimeType && DateUtils.isSameDay(a, b);
}

/// Whether dates can be converted to the calendar of [delegate].
bool supportsConversion(CalendarDelegate<DateTime> delegate) {
  return delegate is DockedCalendarDelegate || delegate is GregorianCalendarDelegate;
}

/// Formats the name of the given month in the calendar of [delegate].
String formatMonthName(
  BuildContext context,
  CalendarDelegate<DateTime> delegate,
  int year,
  int month, {
  bool abbreviated = false,
}) {
  final MaterialLocalizations localizations = MaterialLocalizations.of(context);
  switch (delegate) {
    case final DockedCalendarDelegate docked:
      return docked.formatMonth(year, month, localizations, abbreviated: abbreviated);
    case GregorianCalendarDelegate():
      final String? locale = _dateFormatLocale(context, localizations);
      final format = abbreviated ? intl.DateFormat.LLL(locale) : intl.DateFormat('LLLL', locale);
      return format.format(DateTime(year, month));
    default:
      return delegate.formatMonthYear(delegate.getMonth(year, month), localizations);
  }
}

String? _dateFormatLocale(BuildContext context, MaterialLocalizations localizations) {
  const fallback = 'en_US';
  // Only GlobalMaterialLocalizations loads the date symbols of other locales.
  if (localizations is! GlobalMaterialLocalizations) {
    return fallback;
  }
  return intl.Intl.verifiedLocale(
    Localizations.localeOf(context).toString(),
    intl.DateFormat.localeExists,
    onFailure: (String _) => fallback,
  );
}
