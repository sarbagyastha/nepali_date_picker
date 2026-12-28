import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

(int, int, int) _ymd(DateTime date) => (date.year, date.month, date.day);

String _name(int month, [Language language = .english]) =>
    NepaliDateFormat.MMMM(language).format(NepaliDateTime(2081, month));

Widget _app({
  required Widget home,
  Locale locale = const Locale('en', 'US'),
  double textScale = 1,
  ThemeData? theme,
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
    home: Scaffold(body: home),
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}

void main() {
  group('NepaliMonthPicker', () {
    late List<NepaliDateTime> picked;
    setUp(() => picked = []);

    Future<void> pump(
      WidgetTester tester, {
      NepaliDateTime? initialMonth,
      NepaliDateTime? firstMonth,
      NepaliDateTime? lastMonth,
      bool Function(NepaliDateTime)? predicate,
      Locale locale = const Locale('en', 'US'),
    }) async {
      await tester.pumpWidget(
        _app(
          locale: locale,
          home: SingleChildScrollView(
            child: NepaliMonthPicker(
              initialMonth: initialMonth,
              firstMonth: firstMonth ?? NepaliDateTime(2070),
              lastMonth: lastMonth ?? NepaliDateTime(2090, 12),
              currentMonth: NepaliDateTime(2081, 2, 20),
              selectableMonthPredicate: predicate,
              onMonthChanged: picked.add,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('reports the first day of the tapped month', (tester) async {
      await pump(tester, initialMonth: NepaliDateTime(2081, 1, 17));
      await _tap(tester, find.text(_name(5)));
      expect(picked.map(_ymd), [(2081, 5, 1)]);
    });

    testWidgets('shows the current year without an initial month', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('2081'), findsOneWidget);
      expect(picked, isEmpty);
    });

    testWidgets('allows the whole months of the limits', (tester) async {
      await pump(
        tester,
        firstMonth: NepaliDateTime(2081, 3, 20),
        lastMonth: NepaliDateTime(2081, 6, 2),
        initialMonth: NepaliDateTime(2081, 4),
      );
      for (final month in [2, 3, 6, 7]) {
        await _tap(tester, find.text(_name(month)));
      }
      expect(picked.map(_ymd), [(2081, 3, 1), (2081, 6, 1)]);
    });

    testWidgets('disables months rejected by the predicate', (tester) async {
      await pump(tester, predicate: (month) => month.month.isEven);
      await _tap(tester, find.text(_name(1)));
      await _tap(tester, find.text(_name(2)));
      expect(picked.map(_ymd), [(2081, 2, 1)]);
    });

    testWidgets('changes the year without selecting', (tester) async {
      await pump(tester, initialMonth: NepaliDateTime(2081, 4));
      await _tap(tester, find.byIcon(Icons.chevron_right));
      expect(find.text('2082'), findsOneWidget);
      await _tap(tester, find.text('2082'));
      expect(find.byType(YearPicker), findsOneWidget);
      await _tap(tester, find.text('2084'));
      expect(find.byType(YearPicker), findsNothing);
      expect(picked, isEmpty);
      await _tap(tester, find.text(_name(1)));
      expect(picked.map(_ymd), [(2084, 1, 1)]);
    });

    testWidgets('disables the arrows at the limits', (tester) async {
      await pump(
        tester,
        firstMonth: NepaliDateTime(2081),
        lastMonth: NepaliDateTime(2081, 12),
      );
      await _tap(tester, find.byIcon(Icons.chevron_left));
      await _tap(tester, find.byIcon(Icons.chevron_right));
      expect(find.text('2081'), findsOneWidget);
    });

    testWidgets('shows the years at the ends of the calendar', (tester) async {
      for (final (first, last) in [
        (NepaliDateTime.minYear, NepaliDateTime.minYear + 2),
        (NepaliDateTime.maxYear - 2, NepaliDateTime.maxYear),
      ]) {
        await pump(
          tester,
          firstMonth: NepaliDateTime(first),
          lastMonth: NepaliDateTime(last, 12),
        );
        await _tap(tester, find.byIcon(Icons.arrow_drop_down));
        expect(find.byType(YearPicker), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('is in Nepali', (tester) async {
      await pump(tester, locale: const Locale('ne', 'NP'));
      expect(find.text('२०८१'), findsOneWidget);
      expect(find.text(_name(1, .nepali)), findsOneWidget);
    });

    testWidgets('follows a new initial month', (tester) async {
      await pump(tester, initialMonth: NepaliDateTime(2081, 4));
      await pump(tester, initialMonth: NepaliDateTime(2085, 4));
      expect(find.text('2085'), findsOneWidget);
    });

    testWidgets('describes the months', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(
        tester,
        initialMonth: NepaliDateTime(2081, 4),
        lastMonth: NepaliDateTime(2081, 11),
      );
      expect(
        tester.getSemantics(find.text(_name(4))),
        isSemantics(
          label: '${_name(4)} 2081',
          isSelected: true,
          isButton: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.text(_name(12))),
        isSemantics(isEnabled: false, hasTapAction: false),
      );
      semantics.dispose();
    });
  });

  group('showNepaliMonthPicker', () {
    late bool closed;
    NepaliDateTime? result;

    Future<void> open(
      WidgetTester tester, {
      NepaliDateTime? initialMonth,
      Size size = const Size(400, 800),
      double textScale = 1,
      Locale locale = const Locale('en', 'US'),
      ThemeData? theme,
    }) async {
      closed = false;
      result = null;
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          locale: locale,
          textScale: textScale,
          theme: theme,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showNepaliMonthPicker(
                  context: context,
                  initialMonth: initialMonth,
                  firstMonth: NepaliDateTime(2070),
                  lastMonth: NepaliDateTime(2090, 12),
                  currentMonth: NepaliDateTime(2081, 2),
                );
                closed = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await _tap(tester, find.text('open'));
    }

    testWidgets('returns the confirmed month', (tester) async {
      await open(tester, initialMonth: NepaliDateTime(2081, 4, 9));
      expect(find.text('Select month'), findsOneWidget);
      expect(find.text('${_name(4)} 2081'), findsOneWidget);
      await _tap(tester, find.text(_name(6)));
      expect(closed, isFalse);
      expect(find.text('${_name(6)} 2081'), findsOneWidget);
      await _tap(tester, find.text('OK'));
      expect(_ymd(result!), (2081, 6, 1));
    });

    testWidgets('returns null if it is canceled', (tester) async {
      await open(tester, initialMonth: NepaliDateTime(2081, 4));
      await _tap(tester, find.text(_name(6)));
      await _tap(tester, find.text('Cancel'));
      expect(closed, isTrue);
      expect(result, isNull);
    });

    testWidgets('needs a month to confirm', (tester) async {
      await open(tester);
      await _tap(tester, find.text('OK'));
      expect(closed, isFalse);
      await _tap(tester, find.text(_name(3)));
      await _tap(tester, find.text('OK'));
      expect(_ymd(result!), (2081, 3, 1));
    });

    testWidgets('keeps the year when the window is rotated', (tester) async {
      await open(tester, initialMonth: NepaliDateTime(2081, 4));
      await _tap(tester, find.byIcon(Icons.chevron_right));
      tester.view.physicalSize = const Size(800, 400);
      await tester.pumpAndSettle();
      expect(find.text('2082'), findsOneWidget);
    });

    for (final size in const [
      Size(400, 800),
      Size(320, 480),
      Size(800, 400),
      Size(568, 320),
    ]) {
      for (final textScale in [1.0, 2.0, 3.0]) {
        for (final locale in const [Locale('en', 'US'), Locale('ne', 'NP')]) {
          for (final useMaterial3 in [true, false]) {
            testWidgets(
              'lays out in $size, x$textScale, $locale, M3: $useMaterial3',
              (tester) async {
                await open(
                  tester,
                  initialMonth: NepaliDateTime(2081, 4),
                  size: size,
                  textScale: textScale,
                  locale: locale,
                  theme: ThemeData(useMaterial3: useMaterial3),
                );
                expect(find.byType(NepaliMonthPicker), findsOneWidget);
                await _tap(tester, find.byIcon(Icons.arrow_drop_down));
                expect(find.byType(YearPicker), findsOneWidget);
                expect(tester.takeException(), isNull);
              },
            );
          }
        }
      }
    }
  });
}
