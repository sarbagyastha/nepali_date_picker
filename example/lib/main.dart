// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

import 'app_scope.dart';
import 'demos.dart';
import 'home_page.dart';
import 'seasons.dart';
import 'theme.dart';

void main() => runApp(const MyApp());

/// The example app of nepali_date_picker.
class const MyApp({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AppScope(
      builder: (context, app) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Nepali Date Converter',
        theme: buildTheme(
          app.color ?? Season.ofMonth(NepaliDateTime.now().month).color,
          app.brightness,
        ),
        locale: app.locale,
        supportedLocales: const [Locale('en', 'US'), Locale('ne', 'NP')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routes: {
          '/': (_) => const HomePage(),
          for (final demo in demos) demo.route: (_) => demo.builder(demo),
        },
        onUnknownRoute: (_) =>
            MaterialPageRoute(builder: (_) => const HomePage()),
      ),
    );
  }
}
