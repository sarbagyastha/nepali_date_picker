// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';

import 'demos/cupertino_demo.dart';
import 'demos/date_dialog_demo.dart';
import 'demos/date_field_demo.dart';
import 'demos/date_range_demo.dart';
import 'demos/inline_calendar_demo.dart';
import 'demos/inline_range_demo.dart';
import 'demos/month_picker_demo.dart';
import 'widgets/demo_scaffold.dart';

/// The demos on the home page. Each one also gets a route.
final demos = <Demo>[
  Demo(
    route: '/date-dialog',
    title: 'Date dialog',
    description: 'Pick a day in a dialog, by calendar or by typing.',
    icon: Icons.calendar_month_rounded,
    shape: MaterialShapes.cookie9Sided,
    builder: DateDialogDemo.new,
  ),
  Demo(
    route: '/date-range',
    title: 'Date range',
    description: 'Pick a start and an end date.',
    icon: Icons.date_range_rounded,
    shape: MaterialShapes.pill,
    builder: DateRangeDemo.new,
  ),
  Demo(
    route: '/date-field',
    title: 'Date field',
    description: 'A dialog on mobile, a docked calendar on desktop.',
    icon: Icons.edit_calendar_rounded,
    shape: MaterialShapes.clover4Leaf,
    builder: DateFieldDemo.new,
  ),
  Demo(
    route: '/month-picker',
    title: 'Month picker',
    description: 'Pick only a month and a year.',
    icon: Icons.calendar_view_month_rounded,
    shape: MaterialShapes.gem,
    builder: MonthPickerDemo.new,
  ),
  Demo(
    route: '/inline-calendar',
    title: 'Inline calendar',
    description: 'A calendar in your page, with your own events.',
    icon: Icons.event_note_rounded,
    shape: MaterialShapes.sunny,
    builder: InlineCalendarDemo.new,
  ),
  Demo(
    route: '/inline-range',
    title: 'Inline range',
    description: 'A scrolling calendar to pick a range in your page.',
    icon: Icons.view_agenda_rounded,
    shape: MaterialShapes.cookie4Sided,
    builder: InlineRangeDemo.new,
  ),
  Demo(
    route: '/cupertino',
    title: 'Cupertino and adaptive',
    description: 'Wheels for iOS, or the style of each platform.',
    icon: Icons.phone_iphone_rounded,
    shape: MaterialShapes.flower,
    builder: CupertinoDemo.new,
  ),
];
