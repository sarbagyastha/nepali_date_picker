// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';

import 'utils.dart';

/// A Gregorian calendar that also accepts dates typed with ASCII digits or
/// slashes in Nepali, where [MaterialLocalizations] only accepts the likes of
/// `२०२४-०४-२७` although its help text is `yyyy/mm/dd`.
class const LenientGregorianDelegate() extends GregorianCalendarDelegate {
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
