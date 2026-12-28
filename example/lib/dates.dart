// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

import 'app_scope.dart';

/// The pattern of the dates in the result cards.
const fullDatePattern = 'EEEE, MMMM d, y';

/// Formats [date] in the language of the app, and rebuilds [context] when the
/// language changes.
String formatBs(
  BuildContext context,
  NepaliDateTime date, [
  String pattern = fullDatePattern,
]) => NepaliDateFormat(pattern, AppScope.of(context).language).format(date);

/// Formats [date] in the Gregorian calendar.
String formatAd(DateTime date, [String pattern = fullDatePattern]) =>
    DateFormat(pattern)
        .format(date is NepaliDateTime ? date.toDateTime() : date);

/// Whether [date] is not a Saturday, the weekly holiday in Nepal.
bool isNotSaturday(DateTime date) => date is NepaliDateTime
    ? date.weekday != NepaliDateTime.saturday
    : date.weekday != DateTime.saturday;

/// Returns [date], or the day before it if it is a Saturday.
///
/// The initial date of a picker has to satisfy its predicate.
NepaliDateTime skipSaturday(NepaliDateTime date) => isNotSaturday(date)
    ? date
    : NepaliDateTime.fromDateTime(
        date.toDateTime().subtract(const Duration(days: 1)),
      );

/// Whether [a] and [b] are on the same day.
bool isSameDay(NepaliDateTime a, NepaliDateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
