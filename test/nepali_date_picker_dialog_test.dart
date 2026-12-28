import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

(int, int, int) _ymd(DateTime date) => (date.year, date.month, date.day);

/// The result of the dialog, once it is closed.
class _Result {
  bool closed = false;
  NepaliDateTime? date;
}

// 2081-01-01 BS is 2024-04-13 AD.
Future<_Result> _open(
  WidgetTester tester, {
  bool showCalendarSwitch = true,
  bool hasInitialDate = true,
  CalendarSystem initialCalendarSystem = .bs,
  ValueChanged<CalendarSystem>? onCalendarSystemChanged,
  DatePickerEntryMode initialEntryMode = .calendar,
  SelectableDayPredicate? selectableDayPredicate,
  NepaliDateTime? initialDate,
  Locale? locale,
  ThemeData? theme,
  double textScale = 1,
  Size size = const Size(400, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final result = _Result();
  await tester.pumpWidget(
    MaterialApp(
      theme: theme,
      supportedLocales: const [Locale('en', 'US'), Locale('ne', 'NP')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              result.date = await showNepaliDatePicker(
                context: context,
                initialDate: hasInitialDate
                    ? initialDate ?? NepaliDateTime(2081)
                    : null,
                firstDate: NepaliDateTime(1970),
                lastDate: NepaliDateTime(2250, 12, 30),
                currentDate: NepaliDateTime(2081, 1, 5),
                locale: locale,
                initialEntryMode: initialEntryMode,
                selectableDayPredicate: selectableDayPredicate,
                showCalendarSwitch: showCalendarSwitch,
                initialCalendarSystem: initialCalendarSystem,
                onCalendarSystemChanged: onCalendarSystemChanged,
              );
              result.closed = true;
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await _tap(tester, 'open');
  return result;
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('has no switch by default', (tester) async {
    await _open(tester, showCalendarSwitch: false);
    expect(find.byType(DatePickerDialog), findsOneWidget);
    expect(find.byType(CalendarSystemSwitch), findsNothing);
  });

  testWidgets('switching shows the selected day in the other calendar', (
    tester,
  ) async {
    final systems = <CalendarSystem>[];
    final result = await _open(tester, onCalendarSystemChanged: systems.add);
    expect(find.text('Baishakh 2081'), findsOneWidget);

    await _tap(tester, 'AD');
    expect(find.text('April 2024'), findsOneWidget);
    expect(find.text('Sat, Apr 13'), findsOneWidget);
    await _tap(tester, '14');
    await _tap(tester, 'BS');
    expect(find.text('Baishakh 2081'), findsOneWidget);
    expect(systems, [CalendarSystem.ad, CalendarSystem.bs]);

    await _tap(tester, 'OK');
    expect(_ymd(result.date!), (2081, 1, 2));
  });

  testWidgets('returns a NepaliDateTime from the Gregorian calendar', (
    tester,
  ) async {
    final result = await _open(tester, initialCalendarSystem: .ad);
    await _tap(tester, '20');
    await _tap(tester, 'OK');
    expect(_ymd(result.date!), (2081, 1, 8));
  });

  testWidgets('can show only the Gregorian calendar', (tester) async {
    await _open(tester, initialCalendarSystem: .ad, showCalendarSwitch: false);
    expect(find.text('April 2024'), findsOneWidget);
    expect(find.byType(CalendarSystemSwitch), findsNothing);
  });

  testWidgets('returns null when cancelled after switching', (tester) async {
    final result = await _open(tester);
    await _tap(tester, 'AD');
    await _tap(tester, 'Cancel');
    expect(result.closed, isTrue);
    expect(result.date, isNull);
  });

  testWidgets('switches without a selected day', (tester) async {
    final result = await _open(tester, hasInitialDate: false);
    await _tap(tester, 'AD');
    expect(find.text('April 2024'), findsOneWidget);
    await _tap(tester, 'OK');
    expect(result.closed, isTrue);
    expect(result.date, isNull);
  });

  testWidgets('switching converts a typed date', (tester) async {
    final result = await _open(tester, initialEntryMode: .input);
    await tester.enterText(find.byType(TextField), '2082-02-10');
    await _tap(tester, 'AD');
    expect(find.text('5/24/2025'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '04/14/2024');
    await _tap(tester, 'BS');
    expect(find.text('2081-01-02'), findsOneWidget);
    await _tap(tester, 'OK');
    expect(_ymd(result.date!), (2081, 1, 2));
  });

  testWidgets('switching discards invalid text and its error', (tester) async {
    await _open(tester, initialEntryMode: .input);
    await tester.enterText(find.byType(TextField), 'x');
    await _tap(tester, 'OK');
    expect(find.text('Invalid format.'), findsOneWidget);
    await _tap(tester, 'AD');
    expect(find.text('4/13/2024'), findsOneWidget);
    expect(find.text('Invalid format.'), findsNothing);
  });

  testWidgets('keeps the calendar when toggling the entry mode', (
    tester,
  ) async {
    await _open(tester);
    await _tap(tester, 'AD');
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    expect(find.text('4/13/2024'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.calendar_today));
    await tester.pumpAndSettle();
    expect(find.text('April 2024'), findsOneWidget);
  });

  testWidgets('the predicate gets a NepaliDateTime in both calendars', (
    tester,
  ) async {
    final result = await _open(
      tester,
      selectableDayPredicate: (date) => (date as NepaliDateTime).day != 2,
    );
    await _tap(tester, 'AD');
    // 2024-04-14 is 2081-01-02, which is disabled.
    await _tap(tester, '14');
    await _tap(tester, 'OK');
    expect(_ymd(result.date!), (2081, 1, 1));
  });

  for (final date in [NepaliDateTime(1970), NepaliDateTime(2250, 12, 30)]) {
    testWidgets('supports the limit $date', (tester) async {
      final result = await _open(
        tester,
        initialDate: date,
        selectableDayPredicate: (_) => true,
      );
      await _tap(tester, 'AD');
      await _tap(tester, 'OK');
      expect(_ymd(result.date!), _ymd(date));
    });
  }

  testWidgets('is localized with the locale of the dialog', (tester) async {
    await _open(tester, locale: const Locale('ne', 'NP'));
    expect(find.text('बि.सं.'), findsOneWidget);
    await _tap(tester, 'ई.सं.');
    expect(find.textContaining('२०२४'), findsOneWidget);
  });

  for (final entryMode in [
    DatePickerEntryMode.calendar,
    DatePickerEntryMode.input,
  ]) {
    testWidgets('shows the whole date in landscape, ${entryMode.name}', (
      tester,
    ) async {
      for (final textScale in [1.0, 2.0]) {
        await tester.pumpWidget(const SizedBox());
        await _open(
          tester,
          size: const Size(800, 400),
          initialEntryMode: entryMode,
          initialDate: NepaliDateTime(2081, 1, 12),
          textScale: textScale,
        );
        final title = find.text('Wed,\nBaishakh 12');
        expect(title, findsOneWidget);
        // Includes the scale of the FittedBox.
        final rect = tester.getRect(title);
        final help = tester.getRect(find.text('Select date'));
        final calendarSwitch = tester.getRect(
          find.byType(CalendarSystemSwitch),
        );
        expect(rect.width, lessThanOrEqualTo(120.01));
        expect(rect.top, greaterThanOrEqualTo(help.bottom));
        expect(rect.bottom, lessThanOrEqualTo(calendarSwitch.top + 0.01));
      }
    });
  }

  // A layout overflow is reported as an exception, which fails the test.
  for (final size in const [Size(400, 800), Size(320, 568), Size(800, 400)]) {
    for (final entryMode in DatePickerEntryMode.values) {
      for (final language in const [Locale('en', 'US'), Locale('ne', 'NP')]) {
        for (final material3 in [true, false]) {
          testWidgets(
            'lays out in $size, ${entryMode.name}, $language, M3: $material3',
            (tester) async {
              for (final textScale in [1.0, 1.3, 1.4, 2.0, 3.0]) {
                // The month grid of material_ui fails a rounding assert here,
                // also in its own DatePickerDialog.
                if (textScale == 1.3 && size.width > size.height) continue;
                await tester.pumpWidget(const SizedBox());
                await _open(
                  tester,
                  size: size,
                  initialEntryMode: entryMode,
                  locale: language,
                  theme: ThemeData(useMaterial3: material3),
                  textScale: textScale,
                );
                expect(
                  tester.takeException(),
                  isNull,
                  reason: 'text scale $textScale',
                );
              }
            },
          );
        }
      }
    }
  }
}
