import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/docked_date_picker.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

ThemeData _theme(StyleVariant variant) {
  return ThemeData(
    typography: variant == .material3Expressive
        ? Typography.material2025()
        : null,
    textButtonTheme: TextButtonThemeData(variant: variant),
    iconButtonTheme: IconButtonThemeData(variant: variant),
  );
}

Widget _app({
  required ThemeData theme,
  required Widget Function(BuildContext context) builder,
  Locale locale = const Locale('en', 'US'),
  double textScale = 1,
}) {
  return MaterialApp(
    theme: theme,
    locale: locale,
    supportedLocales: const [Locale('en', 'US'), Locale('ne', 'NP')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: Scaffold(
      body: Align(
        alignment: .topLeft,
        child: SizedBox(width: 360, child: Builder(builder: builder)),
      ),
    ),
  );
}

Widget _docked(BuildContext context) {
  return NepaliDockedDatePicker(
    initialDate: NepaliDateTime(2081),
    firstDate: NepaliDateTime(2070),
    lastDate: NepaliDateTime(2090),
    currentDate: NepaliDateTime(2081, 1, 5),
  );
}

Widget _dialog(BuildContext context) {
  return IconButton(
    icon: const Icon(Icons.calendar_today_outlined),
    onPressed: () => showNepaliDatePicker(
      context: context,
      initialDate: NepaliDateTime(2081),
      firstDate: NepaliDateTime(2070),
      lastDate: NepaliDateTime(2090),
    ),
  );
}

Widget _range(BuildContext context) {
  return IconButton(
    icon: const Icon(Icons.calendar_today_outlined),
    onPressed: () => showNepaliDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(
        start: NepaliDateTime(2081, 1, 5),
        end: NepaliDateTime(2081, 1, 12),
      ),
      firstDate: NepaliDateTime(2070),
      lastDate: NepaliDateTime(2090),
    ),
  );
}

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.calendar_today_outlined));
  await tester.pumpAndSettle();
}

final _yearButton = find.widgetWithText(TextButton, '2081');

/// The shape that the year button paints.
ShapeBorder? _yearButtonShape(WidgetTester tester) {
  return tester
      .widget<Material>(
        find.descendant(of: _yearButton, matching: find.byType(Material)),
      )
      .shape;
}

/// The shape of the year button while it is held down.
Future<ShapeBorder?> _pressedYearButtonShape(WidgetTester tester) async {
  final gesture = await tester.startGesture(tester.getCenter(_yearButton));
  await tester.pumpAndSettle();
  final shape = _yearButtonShape(tester);
  await gesture.cancel();
  await tester.pumpAndSettle();
  return shape;
}

void main() {
  group('docked month and year buttons', () {
    testWidgets('keep their shape when pressed in Material 3', (tester) async {
      await tester.pumpWidget(
        _app(theme: _theme(.material3), builder: _docked),
      );
      await _open(tester);
      expect(_yearButtonShape(tester), const StadiumBorder());
      expect(await _pressedYearButtonShape(tester), const StadiumBorder());
    });

    testWidgets('change their shape when pressed in Expressive', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(theme: _theme(.material3Expressive), builder: _docked),
      );
      await _open(tester);
      expect(_yearButtonShape(tester), const StadiumBorder());
      expect(
        await _pressedYearButtonShape(tester),
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      );
      expect(_yearButtonShape(tester), const StadiumBorder());
    });

    testWidgets('keep their size with a larger button theme', (tester) async {
      await tester.pumpWidget(
        _app(theme: _theme(.material3Expressive), builder: _docked),
      );
      await _open(tester);
      final size = tester.getSize(_yearButton);

      await tester.pumpWidget(
        _app(
          theme: _theme(.material3Expressive).copyWith(
            textButtonTheme: const TextButtonThemeData(
              variant: .material3Expressive,
              style: ButtonStyle(sizeVariant: .large),
            ),
          ),
          builder: _docked,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(_yearButton), size);
    });
  });

  final pickers = <String, (Widget Function(BuildContext), Type)>{
    'docked': (_docked, DockedDatePickerPanel),
    'dialog': (_dialog, DatePickerDialog),
    'range': (_range, DateRangePickerDialog),
  };
  // A layout overflow is reported as an exception, which fails the test.
  for (final MapEntry(key: name, value: (builder, type)) in pickers.entries) {
    for (final variant in StyleVariant.values) {
      for (final language in ['en', 'ne']) {
        for (final textScale in [1.0, 3.0]) {
          testWidgets('$name picker lays out in ${variant.name}, $language, '
              'text scale $textScale', (tester) async {
            await tester.pumpWidget(
              _app(
                theme: _theme(variant),
                builder: builder,
                locale: language == 'ne'
                    ? const Locale('ne', 'NP')
                    : const Locale('en', 'US'),
                textScale: textScale,
              ),
            );
            await _open(tester);
            expect(find.byType(type), findsOneWidget);
          });
        }
      }
    }
  }
}
