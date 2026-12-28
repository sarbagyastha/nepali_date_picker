// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/docked_date_picker.dart';
import 'package:nepali_date_picker/src/docked/month_grid.dart';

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
          ),
        ),
      ),
    ),
  );
}

final Finder panel = find.byType(DockedDatePickerPanel);
final Finder button = find.byIcon(Icons.calendar_today_outlined);

DateTime? selectedDay(WidgetTester tester) {
  return tester.widget<DockedMonthPicker>(find.byType(DockedMonthPicker)).selectedDate;
}

Future<void> openPanel(WidgetTester tester) async {
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('submitting a typed date reports it, and the calendar follows', (
    WidgetTester tester,
  ) async {
    final dates = <DateTime>[];
    await tester.pumpWidget(buildPicker(onDateChanged: dates.add));
    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), '03/04/2027');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(dates, <DateTime>[DateTime(2027, 3, 4)]);
    if (panel.evaluate().isEmpty) {
      await openPanel(tester);
    }
    expect(find.text('Mar'), findsOneWidget);
  });

  testWidgets('the calendar follows the field while typing', (WidgetTester tester) async {
    final dates = <DateTime>[];
    await tester.pumpWidget(buildPicker(onDateChanged: dates.add));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(selectedDay(tester), DateTime(2026, 8, 17));

    const value = TextEditingValue(
      text: '3/4/2027',
      selection: TextSelection.collapsed(offset: 1),
    );
    tester.testTextInput.updateEditingValue(value);
    await tester.pumpAndSettle();
    expect(find.text('Mar'), findsOneWidget);
    expect(find.text('2027'), findsOneWidget);
    expect(selectedDay(tester), DateTime(2027, 3, 4));
    final EditableText field = tester.widget(find.byType(EditableText));
    expect(field.controller.text, value.text);
    expect(field.controller.selection, value.selection);
    expect(dates, isEmpty);

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(dates, <DateTime>[DateTime(2027, 3, 4)]);
    expect(find.text('03/04/2027'), findsOneWidget);
  });

  testWidgets('the calendar ignores text that is not a valid date', (WidgetTester tester) async {
    await tester.pumpWidget(
      buildPicker(selectableDayPredicate: (DateTime date) => date.day != 13),
    );
    await openPanel(tester);
    await tester.enterText(find.byType(TextField), '03/04/2027');
    await tester.pumpAndSettle();
    for (final text in <String>['', '03/', '03/05/202', 'nonsense', '01/01/2040', '05/13/2027']) {
      await tester.enterText(find.byType(TextField), text);
      await tester.pumpAndSettle();
      expect(selectedDay(tester), DateTime(2027, 3, 4), reason: text);
      expect(find.text('Mar'), findsOneWidget, reason: text);
    }
  });

  testWidgets('typing the same date again replaces a day selected in the calendar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildPicker());
    await openPanel(tester);
    await tester.enterText(find.byType(TextField), '03/04/2027');
    await tester.pumpAndSettle();
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    expect(selectedDay(tester), DateTime(2027, 3, 20));
    await tester.enterText(find.byType(TextField), '03/04/202');
    await tester.enterText(find.byType(TextField), '03/04/2027');
    await tester.pumpAndSettle();
    expect(selectedDay(tester), DateTime(2027, 3, 4));
  });

  testWidgets('canceling keeps the typed date but discards a selected day', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildPicker());
    await openPanel(tester);
    await tester.enterText(find.byType(TextField), '03/04/2027');
    await tester.pumpAndSettle();
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    expect(find.text('03/04/2027'), findsOneWidget);
    await openPanel(tester);
    expect(selectedDay(tester), DateTime(2027, 3, 4));
  });

  testWidgets('the field follows the calendar until it is canceled', (WidgetTester tester) async {
    final dates = <DateTime>[];
    await tester.pumpWidget(buildPicker(onDateChanged: dates.add));
    await openPanel(tester);
    for (final day in <String>['20', '21']) {
      await tester.tap(find.text(day));
      await tester.pumpAndSettle();
      expect(find.text('08/$day/2026'), findsOneWidget);
    }
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('08/17/2026'), findsOneWidget);
    expect(dates, isEmpty);

    await openPanel(tester);
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(790.0, 590.0));
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    expect(find.text('08/17/2026'), findsOneWidget);

    await openPanel(tester);
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('08/20/2026'), findsOneWidget);
    expect(dates, <DateTime>[DateTime(2026, 8, 20)]);
  });

  testWidgets('selecting a day replaces invalid text and its error', (WidgetTester tester) async {
    final formKey = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: formKey,
            child: DockedDatePicker(
              initialDate: DateTime(2026, 8, 17),
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
              errorFormatText: 'bad format',
            ),
          ),
        ),
      ),
    );
    await openPanel(tester);
    await tester.enterText(find.byType(TextField), 'nonsense');
    formKey.currentState!.validate();
    await tester.pumpAndSettle();
    expect(find.text('bad format'), findsOneWidget);
    await tester.tap(find.text('17'));
    await tester.pumpAndSettle();
    expect(find.text('08/17/2026'), findsOneWidget);
    expect(find.text('bad format'), findsNothing);
  });

  testWidgets('a typed date that is no longer in range is not selected', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildPicker());
    await openPanel(tester);
    await tester.enterText(find.byType(TextField), '03/04/2027');
    await tester.pumpAndSettle();
    await tester.pumpWidget(buildPicker(lastDate: DateTime(2026, 12, 31)));
    await tester.pumpAndSettle();
    expect(selectedDay(tester), isNull);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await openPanel(tester);
    expect(selectedDay(tester), DateTime(2026, 8, 17));
  });

  testWidgets('confirming replaces typed text', (WidgetTester tester) async {
    await tester.pumpWidget(buildPicker());
    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'nonsense');
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('nonsense'), findsNothing);
    expect(find.text('08/17/2026'), findsOneWidget);
  });

  testWidgets('a form validates and saves the date', (WidgetTester tester) async {
    final formKey = GlobalKey<FormState>();
    final saved = <DateTime>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: formKey,
            child: DockedDatePicker(
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
              errorFormatText: 'bad format',
              errorInvalidText: 'out of range',
              onDateSaved: saved.add,
            ),
          ),
        ),
      ),
    );
    final double buttonTop = tester.getTopLeft(button).dy;
    await tester.enterText(find.byType(TextField), 'nonsense');
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('bad format'), findsOneWidget);
    expect(tester.getTopLeft(button).dy, buttonTop);
    await tester.enterText(find.byType(TextField), '01/01/2040');
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('out of range'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '01/02/2025');
    expect(formKey.currentState!.validate(), isTrue);
    formKey.currentState!.save();
    expect(saved, <DateTime>[DateTime(2025, 1, 2)]);
  });
}
