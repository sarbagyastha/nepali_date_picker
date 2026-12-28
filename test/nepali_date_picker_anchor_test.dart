import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/docked_date_picker.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

final _panel = find.byType(DockedDatePickerPanel);
final _dialog = find.byType(Dialog);
final _button = find.byType(FilledButton);

(int, int, int) _ymd(DateTime date) => (date.year, date.month, date.day);

void _resize(WidgetTester tester, double width) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 900);
  addTearDown(tester.view.reset);
}

// 2081-01-01 BS is 2024-04-13 AD.
Future<NepaliDatePickerAnchorDetails Function()> _pump(
  WidgetTester tester, {
  NepaliDateTime? initialDate,
  NepaliDatePickerMode mode = .adaptive,
  double dockedBreakpoint = kDockedDatePickerBreakpoint,
  ValueChanged<NepaliDateTime>? onDateChanged,
  bool Function(NepaliDateTime)? selectableDayPredicate,
  bool requireConfirmation = true,
}) async {
  late NepaliDatePickerAnchorDetails latest;
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: .topLeft,
          child: NepaliDatePickerAnchor(
            initialDate: initialDate,
            firstDate: NepaliDateTime(1970),
            lastDate: NepaliDateTime(2250, 12, 30),
            currentDate: NepaliDateTime(2081, 1, 5),
            mode: mode,
            dockedBreakpoint: dockedBreakpoint,
            onDateChanged: onDateChanged,
            selectableDayPredicate: selectableDayPredicate,
            requireConfirmation: requireConfirmation,
            builder: (context, details) {
              latest = details;
              return FilledButton(
                onPressed: details.toggle,
                child: const Text('Pick'),
              );
            },
          ),
        ),
      ),
    ),
  );
  return () => latest;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  for (final (width, shown, hidden) in [
    (599.0, _dialog, _panel),
    (600.0, _panel, _dialog),
  ]) {
    testWidgets('picks a date at width $width', (tester) async {
      _resize(tester, width);
      final dates = <NepaliDateTime>[];
      final details = await _pump(tester, onDateChanged: dates.add);
      expect(details().date, isNull);
      expect(details().isOpen, isFalse);

      await _tap(tester, _button);
      expect(shown, findsOneWidget);
      expect(hidden, findsNothing);
      expect(details().isOpen, isTrue);
      await _tap(tester, find.text('20'));
      expect(dates, isEmpty);
      await _tap(tester, find.text('OK'));

      expect(shown, findsNothing);
      expect(details().isOpen, isFalse);
      expect(_ymd(details().date!), (2081, 1, 20));
      expect(dates.map(_ymd), [(2081, 1, 20)]);
    });

    testWidgets('canceling keeps the date at width $width', (tester) async {
      _resize(tester, width);
      final dates = <NepaliDateTime>[];
      final details = await _pump(
        tester,
        initialDate: NepaliDateTime(2081),
        onDateChanged: dates.add,
      );
      await _tap(tester, _button);
      await _tap(tester, find.text('20'));
      await _tap(tester, find.text('Cancel'));
      expect(shown, findsNothing);
      expect(_ymd(details().date!), (2081, 1, 1));
      expect(dates, isEmpty);
    });

    testWidgets('switches the calendar at width $width', (tester) async {
      _resize(tester, width);
      final details = await _pump(tester, initialDate: NepaliDateTime(2081));
      await _tap(tester, _button);
      await _tap(tester, find.text('AD'));
      expect(details().calendarSystem, CalendarSystem.ad);
      await _tap(tester, find.text('14'));
      await _tap(tester, find.text('OK'));
      expect(_ymd(details().date!), (2081, 1, 2));
    });

    testWidgets('uses the predicate at width $width', (tester) async {
      _resize(tester, width);
      final details = await _pump(
        tester,
        initialDate: NepaliDateTime(2081),
        selectableDayPredicate: (date) => date.day != 20,
      );
      await _tap(tester, _button);
      await _tap(tester, find.text('20'));
      await _tap(tester, find.text('OK'));
      expect(_ymd(details().date!), (2081, 1, 1));
    });
  }

  testWidgets('the breakpoint and the mode can be changed', (tester) async {
    _resize(tester, 800);
    final details = await _pump(tester, dockedBreakpoint: 801);
    expect(details().isDocked, isFalse);
    expect((await _pump(tester, dockedBreakpoint: 800))().isDocked, isTrue);
    expect((await _pump(tester, mode: .dialog))().isDocked, isFalse);
    _resize(tester, 300);
    expect((await _pump(tester, mode: .docked))().isDocked, isTrue);
  });

  testWidgets('a docked calendar opens below the widget', (tester) async {
    _resize(tester, 800);
    await _pump(tester);
    await _tap(tester, _button);
    expect(
      tester.getTopLeft(_panel).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(_button).dy),
    );
  });

  testWidgets('the docked calendar can be closed', (tester) async {
    _resize(tester, 800);
    await _pump(tester);
    await _tap(tester, _button);
    await _tap(tester, _button);
    expect(_panel, findsNothing);

    await _tap(tester, _button);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(_panel, findsNothing);

    await _tap(tester, _button);
    await tester.tapAt(const Offset(780, 880));
    await tester.pumpAndSettle();
    expect(_panel, findsNothing);

    await _tap(tester, _button);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_panel, findsNothing);
    expect(_button, findsOneWidget);
  });

  testWidgets('works with the keyboard', (tester) async {
    _resize(tester, 800);
    await _pump(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_panel, findsOneWidget);
    bool isFocusIn(Finder finder) => find
        .descendant(
          of: finder,
          matching: find.byElementPredicate(
            (element) => element == primaryFocus?.context,
          ),
        )
        .evaluate()
        .isNotEmpty;
    expect(isFocusIn(_button), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(isFocusIn(_panel), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(_panel, findsNothing);
    expect(isFocusIn(_button), isTrue);
  });

  testWidgets('resizing keeps the date and closes the docked calendar', (
    tester,
  ) async {
    _resize(tester, 800);
    final details = await _pump(tester);
    await _tap(tester, _button);
    await _tap(tester, find.text('20'));
    await _tap(tester, find.text('OK'));
    await _tap(tester, _button);
    _resize(tester, 400);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_panel, findsNothing);
    expect(details().isDocked, isFalse);
    expect(details().isOpen, isFalse);
    expect(_ymd(details().date!), (2081, 1, 20));
    _resize(tester, 800);
    await tester.pumpAndSettle();
    expect(_panel, findsNothing);
  });

  testWidgets('a new initialDate replaces the date', (tester) async {
    await _pump(tester, initialDate: NepaliDateTime(2081));
    final details = await _pump(tester, initialDate: NepaliDateTime(2082));
    expect(_ymd(details().date!), (2082, 1, 1));
  });

  testWidgets('can be removed while the dialog is open', (tester) async {
    _resize(tester, 400);
    final dates = <NepaliDateTime>[];
    final navigator = GlobalKey<NavigatorState>();
    Widget app(Widget home) => MaterialApp(
      navigatorKey: navigator,
      home: Scaffold(body: home),
    );
    await tester.pumpWidget(
      app(
        NepaliDatePickerAnchor(
          initialDate: NepaliDateTime(2081),
          firstDate: NepaliDateTime(1970),
          lastDate: NepaliDateTime(2250, 12, 30),
          onDateChanged: dates.add,
          builder: (context, details) => FilledButton(
            onPressed: details.toggle,
            child: const Text('Pick'),
          ),
        ),
      ),
    );
    await _tap(tester, _button);
    await tester.pumpWidget(app(const SizedBox()));
    await _tap(tester, find.text('AD'));
    await _tap(tester, find.text('OK'));
    expect(tester.takeException(), isNull);
    expect(dates, isEmpty);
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
