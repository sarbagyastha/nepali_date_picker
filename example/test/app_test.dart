// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/docked_date_picker.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';
import 'package:nepali_date_picker_example/dates.dart';
import 'package:nepali_date_picker_example/widgets/code_view.dart';
import 'package:nepali_date_picker_example/widgets/demo_scaffold.dart';
import 'package:nepali_date_picker_example/widgets/result_card.dart';

import 'utils.dart';

String _code(WidgetTester tester) =>
    tester.widget<CodeView>(find.byType(CodeView)).code;

List<(String, String)> _result(WidgetTester tester) =>
    tester.widget<ResultCard>(find.byType(ResultCard)).dates;

void main() {
  testWidgets('has a link for each demo', (tester) async {
    await pumpApp(tester, route: '/month-picker');
    expect(
      tester.widget<DemoScaffold>(find.byType(DemoScaffold)).demo.route,
      '/month-picker',
    );
  });

  testWidgets('changes the dates of an open demo to Nepali', (tester) async {
    await pumpApp(tester, route: '/date-dialog');
    final english = _result(tester).single.$1;
    await tap(tester, find.byTooltip('नेपाली'));
    expect(_result(tester).single.$1, isNot(english));
    expect(
      _result(tester).single.$1,
      NepaliDateFormat(fullDatePattern, .nepali).format(NepaliDateTime.now()),
    );
  });

  testWidgets('shows and copies the code for the options', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await pumpApp(tester, route: '/date-dialog');

    expect(_code(tester), isNot(contains('useNepalTime')));
    await tap(tester, find.text('Nepal time'));
    expect(_code(tester), contains('  useNepalTime: true,\n'));

    await tap(tester, find.byTooltip('Copy code'));
    expect(copied, _code(tester));
    expect(find.text('Code copied'), findsOneWidget);
  });

  testWidgets('shows the date picked in the dialog', (tester) async {
    await pumpApp(tester, route: '/date-dialog');
    final now = NepaliDateTime.now();
    final day = now.day == 10 ? 11 : 10;

    await tap(tester, find.text('Pick a date'));
    await tap(
      tester,
      find.descendant(of: find.byType(Dialog), matching: find.text('$day')),
    );
    await tap(tester, find.text('OK'));

    final date = NepaliDateTime(now.year, now.month, day);
    expect(_result(tester), [
      (
        NepaliDateFormat(fullDatePattern, .english).format(date),
        formatAd(date),
      ),
    ]);
  });

  testWidgets('keeps the range when the dialog is cancelled', (tester) async {
    await pumpApp(tester, route: '/date-range');
    final range = _result(tester);
    expect(range, hasLength(2));

    await tap(tester, find.text('Pick a range'));
    await tap(tester, find.byType(CloseButton));
    expect(_result(tester), range);
  });

  testWidgets('validates the empty date field in a form', (tester) async {
    await pumpApp(tester, route: '/date-field');
    await tap(tester, find.text('Validate in a form'));
    expect(_result(tester), isEmpty);

    await tap(tester, find.widgetWithText(FilledButton, 'Validate'));
    expect(find.text('The date is valid'), findsNothing);
  });

  testWidgets('shows the weekdays of the inline range', (tester) async {
    await pumpApp(tester, width: 400, route: '/inline-range');
    // The app bar is in front of the page, but not of the calendar.
    final calendar = tester.element(find.byType(CalendarDateRangePicker));
    expect(MediaQuery.paddingOf(calendar).top, 0);
  });

  final bsField = find.widgetWithText(TextField, 'Bikram Sambat (BS)');
  final adField = find.widgetWithText(TextField, 'Gregorian (AD)');
  String textOf(WidgetTester tester, Finder field) =>
      tester.widget<TextField>(field).controller!.text;

  Future<void> submit(WidgetTester tester, Finder field, String text) async {
    await tester.enterText(field, text);
    await tester.testTextInput.receiveAction(.done);
    await tester.pump();
  }

  for (final width in [400.0, 1200.0]) {
    testWidgets('converts a date typed in either field at $width', (
      tester,
    ) async {
      await pumpApp(tester, width: width);

      await submit(tester, adField, '04/28/2023');
      await tester.pumpAndSettle();
      expect(textOf(tester, bsField), '2080-01-15');
      expect(find.text('Baishakh 15, 2080'), findsOneWidget);

      await submit(tester, bsField, '2080-01-16');
      await tester.pumpAndSettle();
      expect(textOf(tester, adField), '4/29/2023');

      await tap(tester, find.byTooltip('Next day'));
      expect(textOf(tester, adField), '4/30/2023');
      expect(textOf(tester, bsField), '2080-01-17');
    });

    testWidgets('converts when leaving a field at $width', (tester) async {
      await pumpApp(tester, width: width);
      await tester.enterText(bsField, '2080-01-15');
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pumpAndSettle();
      expect(textOf(tester, adField), '4/28/2023');

      // Baishakh 2080 has 31 days.
      await tester.enterText(bsField, '2080-01-32');
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pumpAndSettle();
      expect(find.text('Invalid format.'), findsOneWidget);
      expect(textOf(tester, adField), '4/28/2023');

      await tap(tester, find.byTooltip('Next day'));
      expect(find.text('Invalid format.'), findsNothing);
      expect(textOf(tester, bsField), '2080-01-16');
    });
  }

  testWidgets('converts a day with a single tap', (tester) async {
    await pumpApp(tester);
    await submit(tester, bsField, '2080-01-15');
    await tester.pumpAndSettle();
    final button = find.descendant(
      of: find.byType(NepaliDatePickerField).first,
      matching: find.byIcon(Icons.calendar_today_outlined),
    );
    final calendar = find.byType(DockedDatePickerPanel);

    await tap(tester, button);
    expect(calendar, findsOneWidget);
    expect(find.text('OK'), findsNothing);
    // Outside of the calendar.
    await tester.tapAt(const Offset(20, 300));
    await tester.pumpAndSettle();
    expect(calendar, findsNothing);
    expect(textOf(tester, bsField), '2080-01-15');
    expect(textOf(tester, adField), '4/28/2023');

    await tap(tester, button);
    await tester.tap(find.text('20').last);
    await tester.pumpAndSettle();
    expect(calendar, findsNothing);
    expect(textOf(tester, bsField), '2080-01-20');
    expect(textOf(tester, adField), '5/3/2023');
  });

  testWidgets('keeps the date when the language changes', (tester) async {
    await pumpApp(tester);
    await submit(tester, bsField, '2080-01-15');
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('नेपाली'));
    expect(textOf(tester, bsField), '२०८०-०१-१५');

    await submit(tester, bsField, '२०८०-०१-१६');
    await tester.pumpAndSettle();
    expect(find.text('April 29, 2023'), findsOneWidget);
  });

  testWidgets('stops at the last date', (tester) async {
    await pumpApp(tester);
    await submit(tester, bsField, '2250-11-06');
    await tester.pumpAndSettle();
    final next = find.widgetWithIcon(IconButton, Icons.chevron_right_rounded);
    expect(tester.widget<IconButton>(next).onPressed, isNull);
  });

  testWidgets('animates the landscape of every month', (tester) async {
    await pumpApp(tester, animate: true);
    for (var month = 1; month <= 12; month++) {
      await submit(tester, bsField, '2083-${'$month'.padLeft(2, '0')}-10');
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
      expect(textOf(tester, bsField), contains('-10'));
      expect(tester.takeException(), isNull);
    }
  });
}
