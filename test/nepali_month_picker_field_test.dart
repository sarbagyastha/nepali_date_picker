import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

final _picker = find.byType(NepaliMonthPicker);
final _dialog = find.byType(Dialog);
final _field = find.byType(TextField);

(int, int, int) _ymd(DateTime date) => (date.year, date.month, date.day);

String _name(int month) =>
    NepaliDateFormat.MMMM(.english).format(NepaliDateTime(2081, month));

void _resize(WidgetTester tester, double width) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 900);
  addTearDown(tester.view.reset);
}

Future<void> _pump(
  WidgetTester tester, {
  NepaliDateTime? initialMonth,
  NepaliDatePickerMode mode = .adaptive,
  ValueChanged<NepaliDateTime>? onMonthChanged,
  ValueChanged<NepaliDateTime>? onMonthSaved,
  FormFieldValidator<NepaliDateTime>? validator,
  GlobalKey<FormState>? formKey,
  bool enabled = true,
  bool requireConfirmation = true,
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
              child: NepaliMonthPickerField(
                initialMonth: initialMonth,
                firstMonth: NepaliDateTime(2070),
                lastMonth: NepaliDateTime(2090, 12),
                currentMonth: NepaliDateTime(2081, 2),
                mode: mode,
                enabled: enabled,
                requireConfirmation: requireConfirmation,
                onMonthChanged: onMonthChanged,
                onMonthSaved: onMonthSaved,
                validator: validator,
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

String _text(WidgetTester tester) =>
    tester.widget<TextField>(_field).controller!.text;

void main() {
  for (final (width, isDocked) in [(599.0, false), (600.0, true)]) {
    testWidgets('picks a month in a window of $width', (tester) async {
      _resize(tester, width);
      final picked = <NepaliDateTime>[];
      await _pump(
        tester,
        initialMonth: NepaliDateTime(2081, 4, 12),
        onMonthChanged: picked.add,
      );
      expect(_text(tester), '${_name(4)} 2081');

      await _tap(tester, _field);
      expect(_picker, findsOneWidget);
      expect(_dialog, isDocked ? findsNothing : findsOneWidget);
      await _tap(tester, find.text(_name(7)));
      expect(picked, isEmpty);
      await _tap(tester, find.text('OK'));
      expect(_picker, findsNothing);
      expect(picked.map(_ymd), [(2081, 7, 1)]);
      expect(_text(tester), '${_name(7)} 2081');
    });
  }

  final dismissals = <String, Future<void> Function(WidgetTester)>{
    'Cancel': (tester) => tester.tap(find.text('Cancel')),
    'Escape': (tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape),
    'a tap outside': (tester) => tester.tapAt(const Offset(780, 880)),
  };
  for (final MapEntry(key: name, value: dismiss) in dismissals.entries) {
    testWidgets('$name discards the selection of the docked panel', (
      tester,
    ) async {
      _resize(tester, 800);
      final picked = <NepaliDateTime>[];
      await _pump(
        tester,
        initialMonth: NepaliDateTime(2081, 4),
        onMonthChanged: picked.add,
      );
      await _tap(tester, _field);
      await _tap(tester, find.text(_name(7)));
      await dismiss(tester);
      await tester.pumpAndSettle();
      expect(_picker, findsNothing);
      expect(picked, isEmpty);

      await _tap(tester, _field);
      await _tap(tester, find.text('OK'));
      expect(picked.map(_ymd), [(2081, 4, 1)]);
    });
  }

  testWidgets('closes the docked panel when the window gets narrow', (
    tester,
  ) async {
    _resize(tester, 800);
    await _pump(tester, initialMonth: NepaliDateTime(2081, 4));
    await _tap(tester, _field);
    tester.view.physicalSize = const Size(500, 900);
    await tester.pumpAndSettle();
    expect(_picker, findsNothing);
    expect(_text(tester), '${_name(4)} 2081');
  });

  testWidgets('the button toggles the docked panel', (tester) async {
    _resize(tester, 800);
    await _pump(tester);
    final button = find.byIcon(Icons.calendar_month_outlined);
    await _tap(tester, button);
    expect(_picker, findsOneWidget);
    await _tap(tester, button);
    expect(_picker, findsNothing);
  });

  testWidgets('validates, saves and resets with a form', (tester) async {
    _resize(tester, 800);
    final formKey = GlobalKey<FormState>();
    final saved = <NepaliDateTime>[];
    await _pump(
      tester,
      formKey: formKey,
      onMonthSaved: saved.add,
      validator: (month) => month == null ? 'Required' : null,
    );
    formKey.currentState!.save();
    expect(saved, isEmpty);
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsOneWidget);

    await _tap(tester, _field);
    await _tap(tester, find.text(_name(3)));
    await _tap(tester, find.text('OK'));
    expect(formKey.currentState!.validate(), isTrue);
    formKey.currentState!.save();
    expect(saved.map(_ymd), [(2081, 3, 1)]);

    formKey.currentState!.reset();
    await tester.pumpAndSettle();
    expect(_text(tester), '');
    // The picker is reset too.
    await _tap(tester, _field);
    expect(tester.widget<NepaliMonthPicker>(_picker).initialMonth, isNull);
  });

  testWidgets('follows a new initial month', (tester) async {
    final formKey = GlobalKey<FormState>();
    String? validator(NepaliDateTime? month) =>
        month == null ? 'Required' : null;
    await _pump(tester, formKey: formKey, validator: validator);
    formKey.currentState!.validate();
    await tester.pumpAndSettle();
    await _pump(
      tester,
      formKey: formKey,
      validator: validator,
      initialMonth: NepaliDateTime(2085, 2),
    );
    expect(_text(tester), '${_name(2)} 2085');
    expect(find.text('Required'), findsNothing);
  });

  testWidgets('follows the language', (tester) async {
    await _pump(tester, initialMonth: NepaliDateTime(2081, 4));
    await _pump(
      tester,
      initialMonth: NepaliDateTime(2081, 4),
      locale: const Locale('ne', 'NP'),
    );
    expect(
      _text(tester),
      NepaliDateFormat.yMMMM(.nepali).format(NepaliDateTime(2081, 4)),
    );
  });

  testWidgets('does not open if it is disabled', (tester) async {
    await _pump(tester, enabled: false);
    await tester.tap(_field, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(_picker, findsNothing);
  });

  testWidgets('NepaliMonthPickerAnchor tells its builder what is open', (
    tester,
  ) async {
    _resize(tester, 800);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: .topLeft,
            child: NepaliMonthPickerAnchor(
              firstMonth: NepaliDateTime(2070),
              lastMonth: NepaliDateTime(2090, 12),
              currentMonth: NepaliDateTime(2081, 2),
              builder: (context, details) => TextButton(
                onPressed: details.toggle,
                child: Text(
                  '${details.month?.month} ${details.isOpen} '
                  '${details.isDocked}',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await _tap(tester, find.text('null false true'));
    expect(find.text('null true true'), findsOneWidget);
    await _tap(tester, find.text(_name(5)));
    await _tap(tester, find.text('OK'));
    expect(find.text('5 false true'), findsOneWidget);
  });

  testWidgets('changes the language in a form', (tester) async {
    final month = NepaliDateTime(2081, 4);
    await _pump(tester, initialMonth: month);
    final english = _text(tester);
    await _pump(tester, initialMonth: month, locale: const Locale('ne', 'NP'));
    expect(tester.takeException(), isNull);
    expect(_text(tester), isNot(english));
    expect(_text(tester), contains('२०८१'));
  });

  testWidgets('only the docked panel can skip the confirmation', (
    tester,
  ) async {
    _resize(tester, 800);
    final picked = <NepaliDateTime>[];
    await _pump(
      tester,
      initialMonth: NepaliDateTime(2081, 4),
      onMonthChanged: picked.add,
      requireConfirmation: false,
    );
    await _tap(tester, _field);
    expect(find.text('OK'), findsNothing);
    await _tap(tester, find.byIcon(Icons.chevron_right));
    expect(_picker, findsOneWidget);
    expect(picked, isEmpty);
    await _tap(tester, find.text(_name(7)));
    expect(_picker, findsNothing);
    expect(picked.map(_ymd), [(2082, 7, 1)]);
    expect(_text(tester), '${_name(7)} 2082');

    _resize(tester, 400);
    await tester.pumpAndSettle();
    await _tap(tester, _field);
    await _tap(tester, find.text(_name(8)));
    expect(_dialog, findsOneWidget);
    expect(picked, hasLength(1));
    await _tap(tester, find.text('OK'));
    expect(picked.map(_ymd), [(2082, 7, 1), (2082, 8, 1)]);
  });
}
