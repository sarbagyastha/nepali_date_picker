// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker_example/demos.dart';
import 'package:nepali_date_picker_example/home_page.dart';
import 'package:nepali_date_picker_example/widgets/demo_scaffold.dart';
import 'package:nepali_date_picker_example/widgets/options.dart';

import 'utils.dart';

void main() {
  for (final width in [400.0, 700.0, 1200.0]) {
    for (final isDark in [false, true]) {
      for (final isNepali in [false, true]) {
        testWidgets('opens every demo at $width, '
            '${isDark ? 'dark' : 'light'}, ${isNepali ? 'ne' : 'en'}', (
          tester,
        ) async {
          await pumpApp(tester, width: width);
          if (isDark) await tap(tester, find.byTooltip('Dark theme'));
          if (isNepali) await tap(tester, find.byTooltip('नेपाली'));

          for (final demo in demos) {
            await tap(tester, find.text(demo.title));
            expect(find.byType(DemoScaffold), findsOneWidget);

            // Try every variant and option, to find overflows and exceptions.
            final toggles = find.descendant(
              of: find.byType(DemoScaffold),
              matching: find.byWidgetPredicate(
                (widget) => widget is FilledButton && widget.isSelected != null,
              ),
            );
            for (var i = 0; i < toggles.evaluate().length; i++) {
              await tap(tester, toggles.at(i));
              final switches = find.byType(OptionSwitch);
              for (var j = 0; j < switches.evaluate().length; j++) {
                await tap(tester, switches.at(j));
              }
            }

            await tap(tester, find.byType(BackButton));
            expect(find.byType(HomePage), findsOneWidget);
          }
        });
      }
    }
  }
}
