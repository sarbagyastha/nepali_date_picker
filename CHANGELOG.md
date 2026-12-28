## 9.1.0
**Dec 28, 2026**
- Adds `NepaliDockedDatePicker`, a Material 3 docked date picker that can switch between the Bikram Sambat and the Gregorian calendar.
- Adds `NepaliDatePickerField`, a date field that opens a dialog on mobile screens and a docked calendar on desktop screens.
- Adds `NepaliDatePickerAnchor`, which adds the same dialog and docked calendar to any widget, to build your own component.
- The date field and the calendar of the docked picker follow each other while you type or select a day.
- Adds `showCalendarSwitch`, `initialCalendarSystem` and `onCalendarSystemChanged` to `showNepaliDatePicker`, to switch between BS and AD in the header of the dialog.
- Adds `CalendarSystemSwitch`, the BS/AD button, to use in a custom header.
- Adds `showNepaliMonthPicker`, a dialog to pick a month and a year, and `NepaliMonthPicker`, the same picker without a dialog.
- Adds `NepaliMonthPickerField` and `NepaliMonthPickerAnchor`, which open the month picker in a dialog on mobile screens and docked on desktop screens.
- Adds `DockedDatePicker` and `DockedDatePickerPanel` for the Gregorian or any other calendar, in `package:nepali_date_picker/docked_date_picker.dart`.
- Adds `requireConfirmation` to the docked date and month pickers. Set it to `false` to pick a day or a month with a single tap, without the Cancel and OK buttons.
- Adds `formatMonth` and `fromDateTime` to `NepaliCalendarDelegate`.
- Supports the Material 3 Expressive button styles of `material_ui` in the Material pickers, including the month and year buttons of the docked picker. Opt in with the `variant` of your app's button themes.
- Fixes `parseCompactDate` rejecting dates with Devanagari digits, such as the ones shown in the input mode of the date picker in Nepali.
- Fixes the year list of the Material date picker throwing an error for short date ranges near the first or the last supported year.
- Requires `material_ui` 1.14.0 and `cupertino_ui` 1.1.8.

## 9.0.0
**Nov 22, 2026**
**Breaking Change**
- Migrates to `nepali_utils` 4.0.
- "Today" in the pickers is now the device's local date (`NepaliDateTime.now()` is local in `nepali_utils` 4.0). Pass `useNepalTime: true` to use the current date in Nepal instead.
- `language` on `NepaliCupertinoDatePicker`, `showCupertinoDatePicker` and `showAdaptiveDatePicker` is now optional and defaults to the locale instead of English.
- Adds `LanguageSource` (`app` / `device`) to choose whether the default language comes from the app's locale or the device locale.
- Adds `useNepalTime` and `languageSource` to `NepaliCalendarDelegate`, `showNepaliDatePicker`, `showNepaliDateRangePicker` and `showAdaptiveDatePicker`.
- Improves `NepaliCalendarDelegate` performance: cached formatters, time-zone-free calendar lookups and a fast path in `dateOnly`.
- Fixes `addDaysToDate` across daylight saving transitions.
- Fixes `parseCompactDate` rejecting valid Bikram Sambat dates (e.g. day 32).
- The Cupertino year picker is limited to the years supported by `nepali_utils` (`NepaliDateTime.minYear`-`NepaliDateTime.maxYear`).
- Fixes the Material calendar grid being misaligned for locales whose week doesn't start on Sunday (e.g. `en_GB`).
- Fixes `showAdaptiveDatePicker` on iOS/macOS returning `null` when DONE is tapped without scrolling, or after the sheet rebuilds.
- Fixes `NepaliCupertinoDatePicker` discarding inherited `MediaQuery` data (padding, brightness) when disabling text scaling.
- Date-range asserts now use the supported range (`NepaliDateTime.minYear`-`NepaliDateTime.maxYear`) consistently.
- Improves `NepaliCupertinoDatePicker` performance: the language is resolved once instead of per item, column widths are measured lazily and recomputed on language change, and relayouts and rebuilds on scroll end are avoided.

## 8.0.0
**Sep 8, 2026**
**Breaking Change**
- Replaces `package:flutter/material.dart` and `package:flutter/cupertino.dart` with `material_ui`/`cupertino_ui` across the entire picker implementation.
- Requires `flutter >= 3.47.0` and `dart >= 3.13.0`.

## 7.0.1
**Aug 18, 2025**
- Fixes issue with `flutter >= 3.35.0`.

## 7.0.0
**May 21, 2025**
- Upgrades to Material 3 styled date picker using the newly introduced [CalendarDelegate](https://github.com/flutter/flutter/pull/161874).
- Supports `flutter >= 3.32.0`.

## 6.0.2
**May 7, 2025**
- Bumps dependencies to latest version.
- Fixes date for year 2082 & 2093.

## 6.0.1
**Apr 27, 2024**
- Adds support for Bikram Sambat support up to 2250 BS.

## 6.0.0
**Nov 21, 2023**
- Requires `flutter >= 3.16.0`.

## 5.3.3
**Nov 21, 2023**
- Supports `flutter < 3.16.0`.

## 5.3.2
**Nov 21, 2023**
-Bumps dependencies to latest version.

## 5.3.1
**Jan 29, 2023**
- Made changes necessary for Flutter 3.7
- Added screenshots for pub.dev

## 5.3.0
**May 16, 2022**
- Updated minimum flutter version to `v3.0.0`

## 5.2.0
**Sept 9, 2021**
- Fixed issue where validation error was not being shown for the first time in Input Date Picker.
- Added day validation to Input Date Picker.
- Fixed issue where day 10 & 20 could not be entered in input date picker [#12](https://github.com/sarbagyastha/nepali_date_picker/pull/12). Thanks to [@AmritAcharya](https://github.com/Amritacharya).

## 5.1.0
**May 19, 2021**
- Compatible with `flutter >= 2.1.0`

## [5.1.0-dev.0] - Feb 23, 2021
- Temporary Fix to support for Flutter 2.1.0+

## [5.0.0] - Feb 23, 2021
**Breaking Change**
- Migrated to null safety
-Extended Support for BS Calendar from 1970 to 2100.

## [4.2.0+1] - Oct 4, 2020
* Added `CalendarDateRangePicker` widget.
* Added `showMaterialDateRangePicker` method.
* Added keyboard navigation support.
* Synced with latest material specs.

## [4.1.0+1] - Jun 22, 2020
* Added `CalendarDatePicker` widget with `dayBuilder`, `selectedDayDecoration` and `todayDecoration`.
* Added Calender picker demo to example app.

## [4.0.0+3] - May 3, 2020
* Updated material picker's design to match [Material Spec](https://material.io/components/pickers).
* Added web demo.

## [3.3.0-beta.1] - January 25, 2020
* Fixed shutter while changing months
* Compatible with `flutter >= 1.14.5-pre.24`

## [3.2.0+1] - January 25, 2020
* Updated `nepali_utils` to latest version.
* Memory Optimizations

## [3.2.0] - November 21, 2019
* **[Improvement]** Code Refactor.

## [3.1.0+1] - August 3, 2019
* Update to support up to 2099 B.S.
* Updated `nepali_utils` dependency.
* Minor layout related fixes.
* Example updated with time picker

## [3.0.1] -July 30, 2019
* **FIXED** Resolved selected date being overflowed.
* **FIXED** Added Nepali Language support to Year Picker.

## [3.0.0] - June 16, 2019
Version 3 introduces Cupertino style Date picker.

* **BREAKING CHANGES** In order to maintain consistency.
`showNepaliDatePicker` is now replace with `showMaterialDatePicker`.
* **[Feature Added]** `showCupertinoDatePicker` and `showAdaptiveDatePicker` added.

## [2.0.0] - May 19, 2019
This is a completely re-written version, so include **BREAKING
CHANGES**.
* **[Improved]** Works on any screen sizes without layout problems.
* **[Feature Added]** Includes semantics i.e ease of access.
* **[Improved]** Now backed by
  [nepali_utils](https://pub.dev/packages/nepali_utils).
* **[Feature Added]** Fuchsia Compatible.

## [1.2.2] - April 25, 2019

* Added buttons to adjust month.
* **Breaking Change** Dart constraint is now `>=2.1.0 <3.0.0`

## [1.2.1] - December 24, 2018

* Documentation adn Example Added. 

## [1.2.0] - December 23, 2018

* Changes in ReadMe

## [1.1.0] - December 23, 2018

* Initial Release

