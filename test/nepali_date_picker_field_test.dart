import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/docked_date_picker.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

final _panel = find.byType(DockedDatePickerPanel);
final _dialog = find.byType(Dialog);
final _field = find.byType(TextField);
final _button = find.byIcon(Icons.calendar_today_outlined);

(int, int, int) _ymd(DateTime date) => (date.year, date.month, date.day);

void _resize(WidgetTester tester, double width) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 900);
  addTearDown(tester.view.reset);
}

// 2081-01-01 BS is 2024-04-13 AD.
Future<void> _pump(
  WidgetTester tester, {
  bool hasDate = true,
  NepaliDateTime? initialDate,
  NepaliDatePickerMode mode = .adaptive,
  double dockedBreakpoint = kDockedDatePickerBreakpoint,
  bool canType = false,
  bool acceptEmptyDate = false,
  ValueChanged<NepaliDateTime>? onDateChanged,
  ValueChanged<NepaliDateTime>? onDateSaved,
  ValueChanged<CalendarSystem>? onCalendarSystemChanged,
  bool Function(NepaliDateTime)? selectableDayPredicate,
  bool requireConfirmation = true,
  GlobalKey<FormState>? formKey,
  Locale locale = const Locale('en', 'US'),
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      supportedLocales: const [Locale('en', 'US'), Locale('ne', 'NP')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(
        body: Form(
          key: formKey,
          child: Align(
            alignment: .topLeft,
            child: SizedBox(
              width: 360,
              child: NepaliDatePickerField(
                initialDate: hasDate
                    ? initialDate ?? NepaliDateTime(2081)
                    : null,
                firstDate: NepaliDateTime(1970),
                lastDate: NepaliDateTime(2250, 12, 30),
                currentDate: NepaliDateTime(2081, 1, 5),
                mode: mode,
                dockedBreakpoint: dockedBreakpoint,
                canTypeInDialogMode: canType,
                acceptEmptyDate: acceptEmptyDate,
                onDateChanged: onDateChanged,
                onDateSaved: onDateSaved,
                onCalendarSystemChanged: onCalendarSystemChanged,
                selectableDayPredicate: selectableDayPredicate,
                requireConfirmation: requireConfirmation,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('opens a dialog below the breakpoint', (tester) async {
    _resize(tester, 599);
    await _pump(tester);
    await _tap(tester, _field);
    expect(_dialog, findsOneWidget);
    expect(_panel, findsNothing);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('opens a docked calendar from the breakpoint', (tester) async {
    _resize(tester, 600);
    await _pump(tester);
    await _tap(tester, _field);
    expect(_panel, findsOneWidget);
    expect(_dialog, findsNothing);
  });

  testWidgets('the breakpoint and the mode can be changed', (tester) async {
    _resize(tester, 800);
    await _pump(tester, dockedBreakpoint: 900);
    expect(find.byType(NepaliDockedDatePicker), findsNothing);
    await _pump(tester, mode: .docked, dockedBreakpoint: 900);
    expect(find.byType(NepaliDockedDatePicker), findsOneWidget);
    await _pump(tester, mode: .dialog);
    expect(find.byType(NepaliDockedDatePicker), findsNothing);
  });

  testWidgets('confirming the dialog updates the field', (tester) async {
    _resize(tester, 400);
    final dates = <NepaliDateTime>[];
    await _pump(tester, onDateChanged: dates.add);
    await _tap(tester, _button);
    expect(_dialog, findsOneWidget);
    await _tap(tester, find.text('20'));
    await _tap(tester, find.text('OK'));
    expect(_dialog, findsNothing);
    expect(find.text('2081-01-20'), findsOneWidget);
    expect(dates.map(_ymd), [(2081, 1, 20)]);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('canceling the dialog keeps the date', (tester) async {
    _resize(tester, 400);
    final dates = <NepaliDateTime>[];
    await _pump(tester, onDateChanged: dates.add);
    await _tap(tester, _field);
    await _tap(tester, find.text('20'));
    await _tap(tester, find.text('Cancel'));
    expect(find.text('2081-01-01'), findsOneWidget);
    expect(dates, isEmpty);
    // It can be opened again.
    await _tap(tester, _field);
    expect(_dialog, findsOneWidget);
  });

  testWidgets('can type in the field of the dialog', (tester) async {
    _resize(tester, 400);
    final dates = <NepaliDateTime>[];
    await _pump(tester, canType: true, onDateChanged: dates.add);
    await _tap(tester, _field);
    expect(_dialog, findsNothing);
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.enterText(_field, '2081-01-10');
    await tester.testTextInput.receiveAction(.done);
    await tester.pumpAndSettle();
    expect(dates.map(_ymd), [(2081, 1, 10)]);

    // The dialog opens with a date that is not submitted.
    await tester.enterText(_field, '2081-01-15');
    await tester.pump();
    await _tap(tester, _button);
    expect(_dialog, findsOneWidget);
    await _tap(tester, find.text('OK'));
    expect(dates.map(_ymd), [(2081, 1, 10), (2081, 1, 15)]);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('canceling the dialog keeps the typed text', (tester) async {
    _resize(tester, 400);
    await _pump(tester, canType: true);
    await tester.enterText(_field, '2081-01-');
    await _tap(tester, _button);
    await _tap(tester, find.text('Cancel'));
    expect(find.text('2081-01-'), findsOneWidget);
  });

  testWidgets('switching the calendar in the dialog changes the field', (
    tester,
  ) async {
    _resize(tester, 400);
    final dates = <NepaliDateTime>[];
    final systems = <CalendarSystem>[];
    await _pump(
      tester,
      onDateChanged: dates.add,
      onCalendarSystemChanged: systems.add,
    );
    await _tap(tester, _field);
    await _tap(tester, find.text('AD'));
    expect(systems, [CalendarSystem.ad]);
    await _tap(tester, find.text('14'));
    await _tap(tester, find.text('OK'));
    expect(find.text('4/14/2024'), findsOneWidget);
    expect(dates.map(_ymd), [(2081, 1, 2)]);
  });

  testWidgets('resizing keeps the date and the calendar', (tester) async {
    _resize(tester, 400);
    await _pump(tester);
    await _tap(tester, _field);
    await _tap(tester, find.text('AD'));
    await _tap(tester, find.text('14'));
    await _tap(tester, find.text('OK'));

    _resize(tester, 800);
    await tester.pumpAndSettle();
    expect(find.byType(NepaliDockedDatePicker), findsOneWidget);
    expect(find.text('4/14/2024'), findsOneWidget);
    await _tap(tester, _button);
    await _tap(tester, find.text('BS'));
    await _tap(tester, find.text('20'));
    await _tap(tester, find.text('OK'));
    expect(find.text('2081-01-20'), findsOneWidget);

    // Also while the docked calendar is open.
    await _tap(tester, _button);
    _resize(tester, 400);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_panel, findsNothing);
    expect(find.text('2081-01-20'), findsOneWidget);
  });

  testWidgets('the field has the same size in both modes', (tester) async {
    _resize(tester, 800);
    await _pump(tester, mode: .dialog);
    final field = tester.getRect(_field);
    final button = tester.getCenter(_button);
    await _pump(tester, mode: .docked);
    expect(tester.getRect(_field), field);
    expect((tester.getCenter(_button) - button).distance, lessThan(4));
  });

  testWidgets('resizing keeps a valid typed date', (tester) async {
    _resize(tester, 400);
    final dates = <NepaliDateTime>[];
    await _pump(tester, canType: true, onDateChanged: dates.add);
    await tester.enterText(_field, '2081-01-15');
    _resize(tester, 800);
    await tester.pumpAndSettle();
    _resize(tester, 400);
    await tester.pumpAndSettle();
    expect(find.text('2081-01-15'), findsOneWidget);
    await _tap(tester, _button);
    await _tap(tester, find.text('OK'));
    expect(dates.map(_ymd), [(2081, 1, 15)]);
  });

  for (final width in [400.0, 800.0]) {
    testWidgets('works in a form at width $width', (tester) async {
      _resize(tester, width);
      final formKey = GlobalKey<FormState>();
      final saved = <NepaliDateTime>[];
      await _pump(
        tester,
        hasDate: false,
        formKey: formKey,
        onDateSaved: saved.add,
      );
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pumpAndSettle();
      expect(find.text('Invalid format.'), findsOneWidget);

      await _tap(tester, _button);
      await _tap(tester, find.text('20'));
      await _tap(tester, find.text('OK'));
      expect(find.text('Invalid format.'), findsNothing);
      expect(formKey.currentState!.validate(), isTrue);
      formKey.currentState!.save();
      await tester.pumpAndSettle();
      expect(saved.map(_ymd), [(2081, 1, 20)]);
    });

    testWidgets('shows a new initialDate at width $width', (tester) async {
      _resize(tester, width);
      await _pump(tester);
      await _pump(tester, initialDate: NepaliDateTime(2082, 2, 10));
      expect(find.text('2082-02-10'), findsOneWidget);
    });
  }

  testWidgets('an empty field can be valid', (tester) async {
    _resize(tester, 400);
    final formKey = GlobalKey<FormState>();
    await _pump(
      tester,
      hasDate: false,
      acceptEmptyDate: true,
      formKey: formKey,
    );
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('the predicate applies to the dialog and the field', (
    tester,
  ) async {
    _resize(tester, 400);
    final dates = <NepaliDateTime>[];
    await _pump(
      tester,
      canType: true,
      onDateChanged: dates.add,
      selectableDayPredicate: (date) => date.day != 20,
    );
    await tester.enterText(_field, '2081-01-20');
    await tester.testTextInput.receiveAction(.done);
    await tester.pumpAndSettle();
    expect(dates, isEmpty);
    await _tap(tester, _button);
    await _tap(tester, find.text('20'));
    await _tap(tester, find.text('OK'));
    expect(dates.map(_ymd), [(2081, 1, 1)]);
  });

  for (final width in [400.0, 800.0]) {
    testWidgets('changes the language in a form at width $width', (
      tester,
    ) async {
      _resize(tester, width);
      final formKey = GlobalKey<FormState>();
      await _pump(tester, formKey: formKey, canType: true);
      await _pump(
        tester,
        formKey: formKey,
        canType: true,
        locale: const Locale('ne', 'NP'),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('२०८१-०१-०१'), findsOneWidget);
      expect(formKey.currentState!.validate(), isTrue);

      // Text that is not submitted is kept.
      await tester.enterText(_field, '2081-01');
      await _pump(tester, formKey: formKey, canType: true);
      expect(tester.takeException(), isNull);
      expect(find.text('2081-01'), findsOneWidget);
    });
  }

  testWidgets('is localized in Nepali', (tester) async {
    _resize(tester, 400);
    await _pump(tester, locale: const Locale('ne', 'NP'));
    expect(find.text('२०८१-०१-०१'), findsOneWidget);
    await _tap(tester, _field);
    await _tap(tester, find.text('ई.सं.'));
    expect(find.text('२०२४-०४-१३'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('only the docked calendar can skip the confirmation', (
    tester,
  ) async {
    _resize(tester, 800);
    final dates = <NepaliDateTime>[];
    await _pump(tester, onDateChanged: dates.add, requireConfirmation: false);
    await _tap(tester, _button);
    expect(find.text('OK'), findsNothing);
    await _tap(tester, find.text('20'));
    expect(_panel, findsNothing);
    expect(dates.map(_ymd), [(2081, 1, 20)]);
    expect(find.text('2081-01-20'), findsOneWidget);

    _resize(tester, 400);
    await tester.pumpAndSettle();
    await _tap(tester, _button);
    await _tap(tester, find.text('21'));
    expect(_dialog, findsOneWidget);
    expect(dates, hasLength(1));
    await _tap(tester, find.text('OK'));
    expect(dates.map(_ymd), [(2081, 1, 20), (2081, 1, 21)]);
  });
}
