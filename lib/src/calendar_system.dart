// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// @docImport 'material.dart';
/// @docImport 'nepali_docked_date_picker.dart';
library;

import 'package:material_ui/material_ui.dart';

import 'language_source.dart';
import 'utils.dart';

/// A calendar that the date pickers can show.
enum CalendarSystem {
  /// The Bikram Sambat calendar.
  bs,

  /// The Gregorian calendar.
  ad,
}

/// A button to switch between the Bikram Sambat and the Gregorian calendar.
///
/// [NepaliDockedDatePicker] shows it by default, and [showNepaliDatePicker] if
/// its `showCalendarSwitch` is true. Use it directly to add it to a custom
/// [NepaliDockedDatePicker.headerBuilder].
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
