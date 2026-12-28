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
  Material panelMaterial(WidgetTester tester) =>
      tester.widget<Material>(find.descendant(of: panel, matching: find.byType(Material)).first);

  testWidgets('uses the docked defaults', (WidgetTester tester) async {
    final theme = ThemeData();
    await tester.pumpWidget(buildPicker(theme: theme));
    await openPanel(tester);
    final Material material = panelMaterial(tester);
    expect(material.color, theme.colorScheme.surfaceContainerHigh);
    expect(material.elevation, 6.0);
    expect(
      material.shape,
      const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16.0))),
    );
  });

  testWidgets('DatePickerTheme overrides the defaults', (WidgetTester tester) async {
    await tester.pumpWidget(
      buildPicker(
        theme: ThemeData(
          datePickerTheme: const DatePickerThemeData(
            backgroundColor: Color(0xff123456),
            elevation: 2.0,
            shape: StadiumBorder(),
          ),
        ),
      ),
    );
    await openPanel(tester);
    final Material material = panelMaterial(tester);
    expect(material.color, const Color(0xff123456));
    expect(material.elevation, 2.0);
    expect(material.shape, const StadiumBorder());
  });
}
