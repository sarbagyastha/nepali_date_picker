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

Future<void> openPanel(WidgetTester tester) async {
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('has the size of the specification', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(600.0, 800.0);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildPicker());
    expect(panel, findsNothing);
    await openPanel(tester);
    expect(tester.getSize(panel), const Size(360.0, 456.0));
  });

  testWidgets('a header adds its own height', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(600.0, 800.0);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      buildPicker(headerBuilder: (_, _) => const SizedBox(key: Key('header'), height: 40.0)),
    );
    await openPanel(tester);
    expect(tester.getSize(panel).height, 496.0);
    expect(tester.getTopLeft(find.byKey(const Key('header'))).dy, tester.getTopLeft(panel).dy);
  });

  testWidgets('opens below the field, or above it at the bottom', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000.0, 1000.0);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildPicker());
    await openPanel(tester);
    expect(
      tester.getTopLeft(panel).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(find.byType(TextField)).dy),
    );

    await tester.pumpWidget(buildPicker(alignment: Alignment.bottomRight));
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(panel).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(TextField)).dy),
    );
    expect(tester.getTopRight(panel).dx, lessThanOrEqualTo(1000.0 - 8.0));
  });

  testWidgets('aligns with the end of the field in RTL', (WidgetTester tester) async {
    await tester.pumpWidget(
      buildPicker(textDirection: TextDirection.rtl, alignment: Alignment.topCenter),
    );
    await openPanel(tester);
    expect(tester.getTopRight(panel).dx, tester.getTopRight(find.byType(TextField)).dx);
    expect(tester.getCenter(button).dx, lessThan(tester.getCenter(find.byType(TextField)).dx));
  });

  for (final size in <Size>[const Size(320.0, 568.0), const Size(640.0, 320.0)]) {
    testWidgets('stays on a screen of $size with the keyboard', (WidgetTester tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(buildPicker());
      await openPanel(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 160.0);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final Rect rect = tester.getRect(panel);
      expect(rect.left, greaterThanOrEqualTo(8.0));
      expect(rect.right, lessThanOrEqualTo(size.width - 8.0));
      expect(rect.top, greaterThanOrEqualTo(8.0));
      expect(rect.bottom, lessThanOrEqualTo(size.height - 168.0));
      await tester.ensureVisible(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('OK').hitTestable(), findsOneWidget);
    });
  }

  testWidgets('supports a text scale of 3', (WidgetTester tester) async {
    await tester.pumpWidget(buildPicker(textScaler: const TextScaler.linear(3.0)));
    await openPanel(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Aug'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('centers the button in the input box', (WidgetTester tester) async {
    for (final theme in <ThemeData>[
      ThemeData(),
      ThemeData(useMaterial3: false),
      ThemeData(visualDensity: VisualDensity.compact),
      ThemeData(inputDecorationTheme: const InputDecorationThemeData(filled: true, isDense: true)),
      ThemeData(
        inputDecorationTheme: const InputDecorationThemeData(border: UnderlineInputBorder()),
      ),
      ThemeData(inputDecorationTheme: const InputDecorationThemeData(border: OutlineInputBorder())),
    ]) {
      await tester.pumpWidget(buildPicker(theme: theme));
      await tester.pumpAndSettle();
      final double fieldCenter = tester.getCenter(find.byType(TextField)).dy;
      expect(tester.getCenter(button).dy, moreOrLessEquals(fieldCenter, epsilon: 1.0));
    }
  });
}
