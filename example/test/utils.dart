// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker_example/main.dart';

Future<void> pumpApp(
  WidgetTester tester, {
  double width = 1200,
  String? route,
  bool animate = false,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // The landscape never stops moving, so the app would never settle.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(disableAnimations: !animate);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  if (route != null) {
    tester.platformDispatcher.defaultRouteNameTestValue = route;
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
  }
  await tester.pumpWidget(const MyApp());
  animate ? await tester.pump() : await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  // In the middle, because the app bar is in front of the page.
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
