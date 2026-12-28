// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/services.dart';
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
  testWidgets('escape closes the calendar from the button, the field and the days', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildPicker());
    await openPanel(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(panel, findsNothing);

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(panel, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(panel, findsNothing);

    await openPanel(tester);
    for (var i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    expect(Focus.of(tester.element(find.text('OK'))).hasFocus, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
  });

  testWidgets('escape closes a dialog only when the calendar is closed', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));
    showDialog<void>(
      context: tester.element(find.byType(Scaffold)),
      builder: (BuildContext context) => Dialog(
        child: DockedDatePicker(firstDate: DateTime(2020), lastDate: DateTime(2030)),
      ),
    ).ignore();
    await tester.pumpAndSettle();
    await openPanel(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
    expect(find.byType(Dialog), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('tab moves from the field to the button and into the calendar', (
    WidgetTester tester,
  ) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(buildPicker(focusNode: focusNode));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(focusNode.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(Focus.of(tester.element(button)).hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(
      find.descendant(
        of: panel,
        matching: find.byElementPredicate(
          (Element element) => element == FocusManager.instance.primaryFocus!.context,
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('arrow keys stop at the end of the supported range', (WidgetTester tester) async {
    final dates = <DateTime>[];
    await tester.pumpWidget(
      buildPicker(
        initialDate: DateTime(2026, 8, 30),
        lastDate: DateTime(2026, 8, 31),
        onDateChanged: dates.add,
      ),
    );
    await openPanel(tester);
    for (var i = 0; i < 12 && !_isGridFocused(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    expect(_isGridFocused(), isTrue);
    for (var i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(dates, <DateTime>[DateTime(2026, 8, 31)]);
  });

  testWidgets('enter picks the focused day without confirmation', (WidgetTester tester) async {
    final dates = <DateTime>[];
    await tester.pumpWidget(buildPicker(onDateChanged: dates.add, requireConfirmation: false));
    await openPanel(tester);
    for (var i = 0; i < 12 && !_isGridFocused(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    expect(_isGridFocused(), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(dates, isEmpty);
    expect(panel, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(dates, <DateTime>[DateTime(2026, 8, 18)]);
    expect(panel, findsNothing);
    expect(Focus.of(tester.element(button)).hasFocus, isTrue);
  });
}

/// Whether a day of the calendar has the focus.
bool _isGridFocused() {
  return FocusManager.instance.primaryFocus?.debugLabel?.startsWith('Day ') ?? false;
}
