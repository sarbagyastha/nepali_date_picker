// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/docked_date_picker.dart';

Widget buildPicker({
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
  ValueChanged<DateTime>? onDateChanged,
  SelectableDayPredicate? selectableDayPredicate,
  DockedDatePickerHeaderBuilder? headerBuilder,
  ThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
  TextScaler textScaler = TextScaler.noScaling,
  AlignmentGeometry alignment = Alignment.topLeft,
  FocusNode? focusNode,
  bool requireConfirmation = true,
}) {
  return MaterialApp(
    theme: theme,
    builder: (BuildContext context, Widget? child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: textScaler),
      child: Directionality(textDirection: textDirection, child: child!),
    ),
    home: Scaffold(
      body: Align(
        alignment: alignment,
        child: SizedBox(
          width: 360.0,
          child: DockedDatePicker(
            initialDate: initialDate ?? DateTime(2026, 8, 17),
            firstDate: firstDate ?? DateTime(2020),
            lastDate: lastDate ?? DateTime(2030, 12, 31),
            currentDate: DateTime(2026, 8, 5),
            onDateChanged: onDateChanged,
            selectableDayPredicate: selectableDayPredicate,
            headerBuilder: headerBuilder,
            focusNode: focusNode,
            requireConfirmation: requireConfirmation,
          ),
        ),
      ),
    ),
  );
}

final Finder panel = find.byType(DockedDatePickerPanel);
final Finder button = find.byIcon(Icons.calendar_today_outlined);

Future<void> openPanel(WidgetTester tester) async {
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('only reports a day after OK', (WidgetTester tester) async {
    final dates = <DateTime>[];
    await tester.pumpWidget(buildPicker(onDateChanged: dates.add));
    await openPanel(tester);
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    expect(dates, isEmpty);
    expect(find.text('08/20/2026'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(dates, <DateTime>[DateTime(2026, 8, 20)]);
    expect(panel, findsNothing);
    expect(find.text('08/20/2026'), findsOneWidget);
  });

  testWidgets('cancel and an outside tap discard the day', (WidgetTester tester) async {
    final dates = <DateTime>[];
    await tester.pumpWidget(buildPicker(onDateChanged: dates.add));
    for (final close in <Future<void> Function()>[
      () => tester.tap(find.text('Cancel')),
      () => tester.tapAt(const Offset(780.0, 590.0)),
      () => tester.tap(button),
    ]) {
      await openPanel(tester);
      await tester.tap(find.text('20'));
      await tester.pumpAndSettle();
      await close();
      await tester.pumpAndSettle();
      expect(panel, findsNothing);
      expect(find.text('08/17/2026'), findsOneWidget);
    }
    expect(dates, isEmpty);
  });

  testWidgets('the back button closes the calendar first', (WidgetTester tester) async {
    await tester.pumpWidget(buildPicker());
    await openPanel(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    expect(find.byType(DockedDatePicker), findsOneWidget);
  });

  testWidgets('tapping the field opens the calendar', (WidgetTester tester) async {
    await tester.pumpWidget(buildPicker());
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(panel, findsOneWidget);
    // A tap in the calendar keeps the field focused.
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.hasAnyClients, isTrue);
  });

  testWidgets('selects months and years from the menus', (WidgetTester tester) async {
    final dates = <DateTime>[];
    await tester.pumpWidget(buildPicker(onDateChanged: dates.add));
    await openPanel(tester);
    await tester.tap(find.text('Aug'));
    await tester.pumpAndSettle();
    // The other menu is disabled.
    await tester.tap(find.text('2026'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('August'), findsOneWidget);
    await tester.tap(find.text('October'));
    await tester.pumpAndSettle();
    expect(find.text('Oct'), findsOneWidget);
    await tester.tap(find.text('2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2028'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(dates, <DateTime>[DateTime(2028, 10, 15)]);
  });

  testWidgets('arrows change the month and the year within the range', (WidgetTester tester) async {
    await tester.pumpWidget(
      buildPicker(firstDate: DateTime(2026, 7, 10), lastDate: DateTime(2027, 3, 10)),
    );
    await openPanel(tester);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('Jul'), findsOneWidget);
    expect(find.byTooltip('Previous month'), findsNothing);
    // July 2027 is out of range, so the closest month is shown.
    await tester.tap(find.byTooltip('2027'));
    await tester.pumpAndSettle();
    expect(find.text('Mar'), findsOneWidget);
    expect(find.byTooltip('Next month'), findsNothing);
    await tester.tap(find.text('Mar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('April'));
    await tester.pumpAndSettle();
    expect(find.text('April'), findsOneWidget);
  });

  testWidgets('respects the predicate and ignores outside days', (WidgetTester tester) async {
    final dates = <DateTime>[];
    await tester.pumpWidget(
      buildPicker(
        onDateChanged: dates.add,
        selectableDayPredicate: (DateTime date) => date.day != 20,
      ),
    );
    await openPanel(tester);
    await tester.tap(find.text('20'));
    // August 2026 ends with days of September.
    await tester.tap(find.text('1').last, warnIfMissed: false);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(dates, <DateTime>[DateTime(2026, 8, 17)]);
  });

  testWidgets('stays open when an ancestor scrolls', (WidgetTester tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            controller: controller,
            children: <Widget>[
              const SizedBox(height: 60.0),
              DockedDatePicker(firstDate: DateTime(2020), lastDate: DateTime(2030)),
              const SizedBox(height: 2000.0),
            ],
          ),
        ),
      ),
    );
    await openPanel(tester);
    final double top = tester.getTopLeft(panel).dy;
    controller.jumpTo(30.0);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(panel).dy, top - 30.0);
  });

  testWidgets('shows a new initial date', (WidgetTester tester) async {
    await tester.pumpWidget(buildPicker());
    await openPanel(tester);
    await tester.pumpWidget(buildPicker(initialDate: DateTime(2027, 2, 3)));
    await tester.pumpAndSettle();
    expect(find.text('02/03/2027'), findsOneWidget);
    expect(find.text('Feb'), findsOneWidget);
  });

  testWidgets('works without an initial date', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DockedDatePicker(
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),
            currentDate: DateTime(2026, 8, 5),
          ),
        ),
      ),
    );
    await openPanel(tester);
    expect(find.text('Aug'), findsOneWidget);
    expect(tester.widget<TextButton>(find.widgetWithText(TextButton, 'OK')).onPressed, isNull);
  });

  testWidgets('a tap picks the day without confirmation', (WidgetTester tester) async {
    final dates = <DateTime>[];
    await tester.pumpWidget(buildPicker(onDateChanged: dates.add, requireConfirmation: false));
    await openPanel(tester);
    expect(find.text('OK'), findsNothing);
    expect(find.text('Cancel'), findsNothing);
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    expect(dates, <DateTime>[DateTime(2026, 8, 20)]);
    expect(panel, findsNothing);
    expect(find.text('08/20/2026'), findsOneWidget);

    // The selected day can be picked again.
    await openPanel(tester);
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    expect(dates, <DateTime>[DateTime(2026, 8, 20), DateTime(2026, 8, 20)]);
    expect(panel, findsNothing);
  });

  testWidgets('navigating and closing pick nothing without confirmation', (
    WidgetTester tester,
  ) async {
    final dates = <DateTime>[];
    await tester.pumpWidget(buildPicker(onDateChanged: dates.add, requireConfirmation: false));
    await openPanel(tester);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sep'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('October'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2027'));
    await tester.pumpAndSettle();
    expect(find.text('Oct'), findsOneWidget);
    expect(find.text('2027'), findsOneWidget);
    expect(panel, findsOneWidget);

    await tester.tapAt(const Offset(780.0, 580.0));
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    expect(dates, isEmpty);
    expect(find.text('08/17/2026'), findsOneWidget);
  });
}
