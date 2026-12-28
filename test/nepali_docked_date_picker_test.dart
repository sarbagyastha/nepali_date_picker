import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/docked_date_picker.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

// 2081-01-01 BS is 2024-04-13 AD.
Widget _app(Widget picker, {Locale locale = const Locale('en', 'US')}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: const [Locale('en', 'US'), Locale('ne', 'NP')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(
      body: Align(
        alignment: .topLeft,
        child: SizedBox(width: 360, child: picker),
      ),
    ),
  );
}

Widget _picker({
  ValueChanged<NepaliDateTime>? onDateChanged,
  ValueChanged<CalendarSystem>? onCalendarSystemChanged,
  CalendarSystem initialCalendarSystem = .bs,
  bool Function(NepaliDateTime)? selectableDayPredicate,
  NepaliDockedDatePickerHeaderBuilder? headerBuilder,
  bool showCalendarSwitch = true,
  NepaliDateTime? initialDate,
  bool requireConfirmation = true,
}) {
  return NepaliDockedDatePicker(
    initialDate: initialDate ?? NepaliDateTime(2081),
    firstDate: NepaliDateTime(1970),
    lastDate: NepaliDateTime(2250, 12, 30),
    currentDate: NepaliDateTime(2081, 1, 5),
    onDateChanged: onDateChanged,
    onCalendarSystemChanged: onCalendarSystemChanged,
    initialCalendarSystem: initialCalendarSystem,
    selectableDayPredicate: selectableDayPredicate,
    headerBuilder: headerBuilder,
    showCalendarSwitch: showCalendarSwitch,
    requireConfirmation: requireConfirmation,
  );
}

final _panel = find.byType(DockedDatePickerPanel);

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.calendar_today_outlined));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

(int, int, int) _ymd(DateTime date) => (date.year, date.month, date.day);

void main() {
  testWidgets('the calendar follows typed BS and AD dates', (tester) async {
    final dates = <NepaliDateTime>[];
    await tester.pumpWidget(_app(_picker(onDateChanged: dates.add)));
    await _open(tester);
    await tester.enterText(find.byType(TextField), '2082-02-10');
    await tester.pumpAndSettle();
    expect(find.text('2082'), findsOneWidget);

    await _tap(tester, 'AD');
    expect(find.text('5/24/2025'), findsOneWidget);
    expect(find.text('2025'), findsOneWidget);
    expect(find.text('May'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '04/14/2024');
    await tester.pumpAndSettle();
    expect(find.text('2024'), findsOneWidget);
    expect(find.text('Apr'), findsOneWidget);
    expect(dates, isEmpty);
    await _tap(tester, 'OK');
    expect(dates.map(_ymd), [(2081, 1, 2)]);
  });

  testWidgets('a typed date survives switching and closing', (tester) async {
    final dates = <NepaliDateTime>[];
    await tester.pumpWidget(_app(_picker(onDateChanged: dates.add)));
    await _open(tester);
    await tester.enterText(find.byType(TextField), '2082-02-10');
    await tester.pumpAndSettle();
    await _tap(tester, 'AD');
    await _tap(tester, 'BS');
    expect(find.text('2082-02-10'), findsOneWidget);
    await _tap(tester, 'AD');
    await _tap(tester, 'Cancel');
    expect(_panel, findsNothing);
    expect(find.text('5/24/2025'), findsOneWidget);
    await _open(tester);
    expect(find.text('May'), findsOneWidget);
    expect(dates, isEmpty);
    await _tap(tester, 'OK');
    expect(dates.map(_ymd), [(2082, 2, 10)]);
  });

  testWidgets('a selected day stays in the field when switching', (tester) async {
    await tester.pumpWidget(_app(_picker()));
    await _open(tester);
    await _tap(tester, '20');
    expect(find.text('2081-01-20'), findsOneWidget);
    await _tap(tester, 'AD');
    expect(find.text('5/2/2024'), findsOneWidget);
    await _tap(tester, 'Cancel');
    expect(find.text('4/13/2024'), findsOneWidget);
  });

  testWidgets('switching discards text that is not a date', (tester) async {
    await tester.pumpWidget(_app(_picker()));
    await _open(tester);
    await tester.enterText(find.byType(TextField), '2082-');
    await tester.pumpAndSettle();
    await _tap(tester, 'AD');
    expect(find.text('4/13/2024'), findsOneWidget);
  });

  testWidgets('a new initialDate replaces text typed after switching', (tester) async {
    await tester.pumpWidget(_app(_picker()));
    await _open(tester);
    await tester.enterText(find.byType(TextField), '2082-02-10');
    await tester.pumpAndSettle();
    await _tap(tester, 'AD');
    await tester.enterText(find.byType(TextField), '6/1/2025');
    await tester.pumpAndSettle();
    await tester.pumpWidget(_app(_picker(initialDate: NepaliDateTime(2082, 2, 10))));
    await tester.pumpAndSettle();
    expect(find.text('5/24/2025'), findsOneWidget);
  });

  testWidgets('switches between BS and AD while it is open', (tester) async {
    final systems = <CalendarSystem>[];
    await tester.pumpWidget(
      _app(_picker(onCalendarSystemChanged: systems.add)),
    );
    expect(find.text('2081-01-01'), findsOneWidget);
    await _open(tester);
    expect(find.text('2081'), findsOneWidget);

    await _tap(tester, 'AD');
    expect(_panel, findsOneWidget);
    expect(find.text('4/13/2024'), findsOneWidget);
    expect(find.text('Apr'), findsOneWidget);
    expect(find.text('2024'), findsOneWidget);

    await _tap(tester, 'BS');
    expect(find.text('2081-01-01'), findsOneWidget);
    expect(find.text('2081'), findsOneWidget);
    expect(systems, [CalendarSystem.ad, CalendarSystem.bs]);
  });

  testWidgets('switching keeps the pending day', (tester) async {
    final dates = <NepaliDateTime>[];
    await tester.pumpWidget(_app(_picker(onDateChanged: dates.add)));
    await _open(tester);
    await _tap(tester, '10');
    await _tap(tester, 'AD');
    expect(dates, isEmpty);
    expect(find.text('4/22/2024'), findsOneWidget);
    await _tap(tester, 'OK');
    expect(find.text('4/22/2024'), findsOneWidget);
    expect(_ymd(dates.single), (2081, 1, 10));
  });

  testWidgets('returns a NepaliDateTime for a day picked in AD', (
    tester,
  ) async {
    final dates = <NepaliDateTime>[];
    await tester.pumpWidget(
      _app(_picker(onDateChanged: dates.add, initialCalendarSystem: .ad)),
    );
    await _open(tester);
    await _tap(tester, '14');
    await _tap(tester, 'OK');
    expect(_ymd(dates.single), (2081, 1, 2));
    expect(_ymd(dates.single.toDateTime()), (2024, 4, 14));
  });

  testWidgets('switching keeps the displayed month', (tester) async {
    await tester.pumpWidget(_app(_picker()));
    await _open(tester);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
    }
    final month = NepaliDateFormat('MMM').format(NepaliDateTime(2081, 4));
    expect(find.text(month), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await _tap(tester, 'AD');
      await _tap(tester, 'BS');
      expect(find.text(month), findsOneWidget);
    }
  });

  testWidgets('switching shows the month of a day that was just picked', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_picker()));
    await _open(tester);
    await _tap(tester, 'AD');
    // 2024-04-10 AD is in the last month of 2080 BS.
    await tester.tap(find.text('10').first);
    await _tap(tester, 'BS');
    expect(find.text('2080'), findsOneWidget);
  });

  testWidgets('the field stays connected to the keyboard after switching', (
    tester,
  ) async {
    final dates = <NepaliDateTime>[];
    await tester.pumpWidget(_app(_picker(onDateChanged: dates.add)));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await _tap(tester, 'AD');
    await tester.enterText(find.byType(TextField), '04/14/2024');
    await tester.testTextInput.receiveAction(.done);
    await tester.pumpAndSettle();
    expect(_ymd(dates.single), (2081, 1, 2));
  });

  testWidgets('the predicate gets a NepaliDateTime in both calendars', (
    tester,
  ) async {
    final dates = <NepaliDateTime>[];
    await tester.pumpWidget(
      _app(
        _picker(
          onDateChanged: dates.add,
          selectableDayPredicate: (date) => date.day != 2,
        ),
      ),
    );
    await _open(tester);
    await tester.tap(find.text('2').first);
    await _tap(tester, 'AD');
    await _tap(tester, '14');
    await _tap(tester, 'OK');
    expect(_ymd(dates.single), (2081, 1, 1));
  });

  for (final (name, date) in [
    ('first', NepaliDateTime(1970)),
    ('last', NepaliDateTime(2250, 12, 30)),
  ]) {
    testWidgets('supports the $name supported date', (tester) async {
      await tester.pumpWidget(_app(_picker(initialDate: date)));
      await _open(tester);
      await _tap(tester, 'AD');
      await _tap(tester, 'BS');
      expect(tester.takeException(), isNull);
      expect(find.text('${date.year}'), findsOneWidget);
    });
  }

  testWidgets('is localized in Nepali and accepts both kinds of digits', (
    tester,
  ) async {
    final dates = <NepaliDateTime>[];
    await tester.pumpWidget(
      _app(_picker(onDateChanged: dates.add), locale: const Locale('ne', 'NP')),
    );
    await tester.pumpAndSettle();
    expect(find.text('२०८१-०१-०१'), findsOneWidget);
    Future<void> submit(String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.testTextInput.receiveAction(.done);
      await tester.pumpAndSettle();
    }

    await submit('२०८१-०१-०५');
    await submit('2081-01-06');
    await _open(tester);
    expect(find.text('बै'), findsOneWidget);
    await _tap(tester, 'ई.सं.');
    expect(find.text('२०२४-०४-१८'), findsOneWidget);
    await submit('2024/04/19');
    await submit('२०२४-०४-२०');
    expect(dates.map((date) => date.day), [5, 6, 7, 8]);
  });

  testWidgets('a custom header can switch the calendar', (tester) async {
    late NepaliDockedDatePickerHeaderDetails latest;
    await tester.pumpWidget(
      _app(
        _picker(
          headerBuilder: (context, details) {
            latest = details;
            return TextButton(
              onPressed: () => details.onCalendarSystemChanged(.ad),
              child: const Text('Use Gregorian'),
            );
          },
        ),
      ),
    );
    await _open(tester);
    expect(find.byType(CalendarSystemSwitch), findsNothing);
    expect(latest.displayedMonth, isA<NepaliDateTime>());
    await _tap(tester, 'Use Gregorian');
    expect(latest.calendarSystem, CalendarSystem.ad);
    expect(latest.displayedMonth, isNot(isA<NepaliDateTime>()));
    expect(_ymd(latest.selectedDate!), (2081, 1, 1));
  });

  testWidgets('the switch can be hidden', (tester) async {
    await tester.pumpWidget(_app(_picker(showCalendarSwitch: false)));
    await _open(tester);
    expect(find.byType(CalendarSystemSwitch), findsNothing);
  });

  testWidgets('a tap picks a BS or AD day without confirmation', (
    tester,
  ) async {
    final dates = <NepaliDateTime>[];
    await tester.pumpWidget(
      _app(_picker(onDateChanged: dates.add, requireConfirmation: false)),
    );
    await _open(tester);
    await _tap(tester, '20');
    expect(_panel, findsNothing);
    expect(dates.map(_ymd), [(2081, 1, 20)]);

    await _open(tester);
    await _tap(tester, 'AD');
    expect(_panel, findsOneWidget);
    expect(dates, hasLength(1));
    // 2024-05-15 AD is 2081-02-02 BS.
    await _tap(tester, '15');
    expect(_panel, findsNothing);
    expect(dates.map(_ymd), [(2081, 1, 20), (2081, 2, 2)]);
  });
}
