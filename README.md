<picture>
  <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/sarbagyastha/nepali_date_picker/main/assets/ndp-banner-dark.png">
  <img alt="nepali_date_picker: Bikram Sambat date picker for Flutter" src="https://raw.githubusercontent.com/sarbagyastha/nepali_date_picker/main/assets/ndp-banner-light.png">
</picture>

<p align="center">
  <a href="https://pub.dev/packages/nepali_date_picker"><img src="https://img.shields.io/pub/v/nepali_date_picker?logo=dart&color=0175C2" alt="Pub Version"></a>
  <a href="https://pub.dev/packages/nepali_date_picker/score"><img src="https://img.shields.io/pub/likes/nepali_date_picker?logo=flutter" alt="Pub Likes"></a>
  <a href="https://pub.dev/packages/nepali_date_picker/score"><img src="https://img.shields.io/pub/points/nepali_date_picker?logo=dart" alt="Pub Points"></a>
  <a href="https://github.com/sarbagyastha/nepali_date_picker/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-BSD--3-orange.svg" alt="License"></a>
  <a href="https://date.sarbagyastha.com.np"><img src="https://img.shields.io/badge/demo-web-blueviolet.svg?logo=googlechrome&logoColor=white" alt="Web Demo"></a>
</p>

<p align="center">
  🇳🇵 A customizable, fully localized date picker for Flutter, built for the <b>Nepali (Bikram Sambat)</b> calendar.
</p>

---

## ✨ Features

| | |
|---|---|
| 🗓️ **Bikram Sambat calendar** | Full support from **1970 BS** to **2250 BS** |
| 📱 **Three styles** | Material, Cupertino, and adaptive pickers |
| 📌 **Docked picker** | A Material 3 date field with a dropdown calendar and a BS/AD switch |
| 🖥️ **Adaptive date field** | Opens a dialog on mobile screens and a docked calendar on desktop screens |
| 🎯 **Single & range selection** | Pick one date or a whole range, in a dialog or inline |
| 🌐 **Localized** | English and Nepali (नेपाली), following the phone's locale by default |
| 🕒 **Time zone aware** | "Today" follows the device, or Nepal time with one flag |
| 🔄 **BS ⇄ AD** | Effortless conversion between Bikram Sambat and Gregorian dates |
| 🎨 **Themeable** | Inherits your app's Material theme, light and dark |
| ⚡ **Fast** | A lightweight `CalendarDelegate` built on [`nepali_utils`](https://pub.dev/packages/nepali_utils) 4.0 |

## 📸 Screenshots

| 🇬🇧 English · Light | 🇳🇵 Nepali · Dark | 📆 Range · Light |
|:---:|:---:|:---:|
| <img src="https://raw.githubusercontent.com/sarbagyastha/nepali_date_picker/main/screenshot/material/date-en-light.png" width="240"> | <img src="https://raw.githubusercontent.com/sarbagyastha/nepali_date_picker/main/screenshot/material/date-np-dark.png" width="240"> | <img src="https://raw.githubusercontent.com/sarbagyastha/nepali_date_picker/main/screenshot/material/range-en-light.png" width="240"> |

## 🚀 Getting Started

Add the package to your `pubspec.yaml`:

```yaml
dependencies:
  nepali_date_picker: ^9.1.0
```

Then fetch it:

```bash
flutter pub get
```

And import it. `nepali_utils` comes along, so `NepaliDateTime` and friends are ready to use:

```dart
import 'package:nepali_date_picker/nepali_date_picker.dart';
```

## 🧑‍💻 Usage

### 📅 Single date

```dart
final date = await showNepaliDatePicker(
  context: context,
  initialDate: NepaliDateTime.now(),
  firstDate: NepaliDateTime(1970, 2, 5),
  lastDate: NepaliDateTime(2250, 11, 6),
);
```

Pass `showCalendarSwitch: true` to let the user switch between **BS** and **AD** in the header. You always get a `NepaliDateTime`; call `toDateTime()` for the Gregorian date:

```dart
final date = await showNepaliDatePicker(
  /* ... */
  showCalendarSwitch: true,
);
```

### 📆 Date range

```dart
final range = await showNepaliDateRangePicker(
  context: context,
  firstDate: NepaliDateTime(1970, 2, 5),
  lastDate: NepaliDateTime(2250, 11, 6),
);
```

### 🍎 Adaptive (Material on Android, Cupertino on iOS)

```dart
final date = await showAdaptiveDatePicker(
  context: context,
  initialDate: NepaliDateTime.now(),
  firstDate: NepaliDateTime(2000),
  lastDate: NepaliDateTime(2099),
);
```

> 💡 On iOS and macOS, `showAdaptiveDatePicker` supports years **2000 BS to 2099 BS**.

### 📌 Docked (date field with a dropdown calendar)

```dart
NepaliDockedDatePicker(
  initialDate: NepaliDateTime.now(),
  firstDate: NepaliDateTime(2070),
  lastDate: NepaliDateTime(2090, 12, 30),
  onDateChanged: (date) => print(date),
);
```

The user can switch between **BS** and **AD**. You always get a `NepaliDateTime`; call `toDateTime()` for the Gregorian date. Pass `showCalendarSwitch: false` to hide the switch, or build your own header:

```dart
NepaliDockedDatePicker(
  /* ... */
  headerBuilder: (context, details) => ListTile(
    title: const Text('Select a date'),
    trailing: CalendarSystemSwitch(
      value: details.calendarSystem,
      onChanged: details.onCalendarSystemChanged,
    ),
  ),
);
```

By default, the user confirms the selected day with **OK**. Pass `requireConfirmation: false` to pick a day with a single tap, which also closes the calendar:

```dart
NepaliDockedDatePicker(
  /* ... */
  requireConfirmation: false,
);
```

For a picker with only the Gregorian calendar, or another `CalendarDelegate`, use the separate import:

```dart
import 'package:nepali_date_picker/docked_date_picker.dart';

DockedDatePicker(
  initialDate: DateTime.now(),
  firstDate: DateTime(2020),
  lastDate: DateTime(2030, 12, 31),
  onDateChanged: (date) => print(date),
);
```

> 💡 Switching the calendar also converts a typed date. Text that isn't a valid date is discarded. Wrap the picker in a `Form` to show errors for invalid dates.

### 🖥️ Date field for mobile and desktop

`NepaliDatePickerField` opens a dialog in windows narrower than 600 logical pixels, and a docked calendar in wider ones:

```dart
NepaliDatePickerField(
  initialDate: NepaliDateTime.now(),
  firstDate: NepaliDateTime(2070),
  lastDate: NepaliDateTime(2090, 12, 30),
  onDateChanged: (date) => print(date),
);
```

| Parameter | Default | |
|---|---|---|
| `mode` | `.adaptive` | `.dialog` or `.docked` to always use one of them |
| `dockedBreakpoint` | `600` | The window width from which the calendar is docked |
| `requireConfirmation` | `true` | `false` to pick a day in the docked calendar with a single tap, without **OK**. The dialog always has the buttons |
| `canTypeInDialogMode` | `false` | `true` to type in the field on mobile, and open the dialog only with the calendar button |

To build your own component, use `NepaliDatePickerAnchor`. It keeps the picked date, chooses between the dialog and the docked calendar, and opens and closes it. You only build the widget that the user taps:

```dart
NepaliDatePickerAnchor(
  firstDate: NepaliDateTime(2070),
  lastDate: NepaliDateTime(2090, 12, 30),
  onDateChanged: (date) => print(date),
  builder: (context, details) => FilledButton(
    onPressed: details.toggle,
    child: Text(
      switch (details.date) {
        null => 'Select a date',
        final date => NepaliDateFormat.yMMMMd().format(date),
      },
    ),
  ),
);
```

It takes the same `mode`, `dockedBreakpoint` and `requireConfirmation`. To switch by platform instead of width, pass the `mode` yourself. The `details` also tell you the `calendarSystem`, and whether the calendar `isOpen` and `isDocked`.

### 🗓️ Month picker

Pick only a month and a year, for example for a billing period. You get a `NepaliDateTime` on the first day of the month:

```dart
final month = await showNepaliMonthPicker(
  context: context,
  initialMonth: NepaliDateTime.now(),
  firstMonth: NepaliDateTime(2070),
  lastMonth: NepaliDateTime(2090, 12),
);
```

`NepaliMonthPickerField` is a form field that opens a dialog on mobile and a docked panel on desktop, with the same `mode`, `dockedBreakpoint` and `requireConfirmation` as `NepaliDatePickerField`:

```dart
NepaliMonthPickerField(
  firstMonth: NepaliDateTime(2070),
  lastMonth: NepaliDateTime(2090, 12),
  validator: (month) => month == null ? 'Select a month' : null,
  onMonthChanged: (month) => print(month),
);
```

Use `NepaliMonthPicker` to show the months directly in your page, or `NepaliMonthPickerAnchor` to open the picker from your own widget. Pass a `selectableMonthPredicate` to any of them to disable some months.

### 🧩 Inline calendar

Plug `NepaliCalendarDelegate` into Flutter's own calendar widgets:

```dart
CalendarDatePicker(
  initialDate: NepaliDateTime.now(),
  firstDate: NepaliDateTime(2070),
  lastDate: NepaliDateTime(2090),
  calendarDelegate: const NepaliCalendarDelegate(),
  onDateChanged: (date) => print(date as NepaliDateTime),
);
```

A `CalendarDateRangePicker` is also included for inline range selection.

## ⚙️ Configuration

### 🌐 Language

By default the picker uses the **app's locale**, which Flutter resolves from the phone's locale. You can change that:

```dart
// Always use the device (phone) locale, even if the app's locale differs.
showNepaliDatePicker(/* ... */, languageSource: LanguageSource.device);

// Or force a language (Cupertino and adaptive pickers).
showAdaptiveDatePicker(/* ... */, language: Language.nepali);
```

| `LanguageSource` | Reads the language from |
|---|---|
| `app` *(default)* | `Localizations.localeOf(context)`, falling back to the device |
| `device` | The phone's locale |

### 🕒 What is "today"?

"Today" follows the **device's local time** by default. For apps that care about the date in Nepal (deadlines, festivals, offices), use Nepal time instead:

```dart
showNepaliDatePicker(/* ... */, useNepalTime: true);

const NepaliCalendarDelegate(useNepalTime: true);
```

### 🎨 Material 3 Expressive

The buttons in the Material pickers follow your app's theme, so they use the Material 3 Expressive style when you opt in:

```dart
MaterialApp(
  theme: ThemeData(
    typography: Typography.material2025(),
    textButtonTheme: const TextButtonThemeData(variant: StyleVariant.material3Expressive),
    iconButtonTheme: const IconButtonThemeData(variant: StyleVariant.material3Expressive),
  ),
);
```

The calendar grid and the BS/AD switch keep the Material 3 style, since `material_ui` has no Expressive version of them yet. Expressive support in `material_ui` is still under development, so the look may change between its releases.

## 🔄 Converting dates

```dart
final bs = DateTime(2023, 4, 28).toNepaliDateTime(); // 2080-01-15
final ad = NepaliDateTime(2080, 1, 15).toDateTime(); // 2023-04-28

NepaliDateFormat('EEEE, MMMM d, y').format(bs);       // Friday, Baishakh 15, 2080
```

## 🌍 Demo

👉 Try it live at **[date.sarbagyastha.com.np](https://date.sarbagyastha.com.np)**, or browse the [example app](https://github.com/sarbagyastha/nepali_date_picker/tree/main/example) for a complete integration.

## 🧰 Related Package

Need more Nepali date and text utilities? [**nepali_utils**](https://pub.dev/packages/nepali_utils) handles date formatting, number formatting, Unicode/Preeti conversion, relative time and more, and it pairs perfectly with this package.

## 🤝 Contributing

Contributions are welcome! 🙌 Found a bug or have an idea? [Open an issue](https://github.com/sarbagyastha/nepali_date_picker/issues) or submit a [pull request](https://github.com/sarbagyastha/nepali_date_picker/pulls).

If this package helps you, consider giving it a ⭐ on [GitHub](https://github.com/sarbagyastha/nepali_date_picker) and a 👍 on [pub.dev](https://pub.dev/packages/nepali_date_picker).

## 📄 License

Licensed under the [BSD-3 License](https://github.com/sarbagyastha/nepali_date_picker/blob/main/LICENSE).

<p align="center">Made with ❤️ in Nepal 🇳🇵</p>
