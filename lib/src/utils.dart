// Copyright 2020 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/widgets.dart';
import 'package:nepali_utils/nepali_utils.dart';

import 'language_source.dart';

final Map<Language, NepaliDateFormat> _monthFormatters =
    <Language, NepaliDateFormat>{};

NepaliDateFormat _monthFormatterFor(Language language) {
  return _monthFormatters[language] ??= NepaliDateFormat.MMMM(language);
}

/// Formats month to literal form
String formattedMonth(int month, [Language? language]) {
  final resolvedLanguage = language ?? NepaliUtils.currentLanguage;
  return _monthFormatterFor(resolvedLanguage)
      .format(NepaliDateTime.utc(1970, month));
}

Locale? _lastDeviceLocale;
Language _lastDeviceLanguage = .english;

/// The [Language] of the device (phone) locale.
///
/// The result is cached per locale, since this is called for every date the
/// calendar delegate formats.
Language deviceLanguage() {
  final locale = WidgetsBinding.instance.platformDispatcher.locale;
  if (locale != _lastDeviceLocale) {
    _lastDeviceLocale = locale;
    _lastDeviceLanguage = Language.fromLocale(locale.toLanguageTag());
  }
  return _lastDeviceLanguage;
}

/// The [Language] to use for [context] according to [source].
Language languageOf(BuildContext context, LanguageSource source) {
  switch (source) {
    case .app:
      final locale = Localizations.maybeLocaleOf(context);
      if (locale == null) return deviceLanguage();
      return Language.fromLocale(locale.toLanguageTag());
    case .device:
      return deviceLanguage();
  }
}

const _devanagariZero = 0x0966;

/// Replaces the Devanagari digits in [input] with ASCII digits.
String toAsciiDigits(String input) => input.replaceAllMapped(
  RegExp('[०-९]'),
  (match) => '${match[0]!.codeUnitAt(0) - _devanagariZero}',
);

/// Replaces the ASCII digits in [input] with Devanagari digits.
String toDevanagariDigits(String input) => input.replaceAllMapped(
  RegExp('[0-9]'),
  (match) => String.fromCharCode(int.parse(match[0]!) + _devanagariZero),
);

/// The first day of the month of [date], or null if [date] is null.
///
/// Reads the fields of [date], so its time and time zone don't matter.
NepaliDateTime? monthOf(NepaliDateTime? date) =>
    date == null ? null : NepaliDateTime(date.year, date.month);

/// Whether [a] and [b] are in the same month, or both null.
bool isSameMonth(NepaliDateTime? a, NepaliDateTime? b) =>
    a?.year == b?.year && a?.month == b?.month;

/// The text that asks the user to select a month, which Material lacks.
String selectMonthText(Language language) =>
    language == .nepali ? 'महिना छान्नुहोस्' : 'Select month';
