// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

import '../dates.dart';
import '../widgets/code_view.dart';
import '../widgets/demo_scaffold.dart';
import '../widgets/options.dart';
import '../widgets/result_card.dart';

/// Shows [CalendarDateRangePicker].
class const InlineRangeDemo(final Demo demo, {super.key})
    extends StatefulWidget {
  @override
  State<InlineRangeDemo> createState() => _InlineRangeDemoState();
}

class _InlineRangeDemoState extends State<InlineRangeDemo> {
  NepaliDateTime? _start = NepaliDateTime.now();
  NepaliDateTime? _end = NepaliDateTime.now().add(const Duration(days: 5));

  bool _useNepalTime = false;
  LanguageSource _languageSource = .app;

  @override
  Widget build(BuildContext context) {
    final delegateArguments = [
      if (_useNepalTime) 'useNepalTime: true',
      if (_languageSource != .app) 'languageSource: $_languageSource',
    ].join(', ');

    return DemoScaffold(
      demo: widget.demo,
      result: ResultCard(
        dates: [
          for (final date in [_start, _end])
            if (date != null) (formatBs(context, date), formatAd(date)),
        ],
      ),
      code: codeOf('CalendarDateRangePicker', {
        'initialStartDate': 'NepaliDateTime.now()',
        'initialEndDate': 'NepaliDateTime.now().add(const Duration(days: 5))',
        'firstDate': 'NepaliDateTime(2070)',
        'lastDate': 'NepaliDateTime(2090)',
        'selectableDayPredicate': 'null',
        'calendarDelegate': 'const NepaliCalendarDelegate($delegateArguments)',
        'onStartDateChanged': '(date) => print(date)',
        'onEndDateChanged': '(date) => print(date)',
      }),
      options: [
        OptionSwitch(
          title: 'Nepal time',
          subtitle: 'Today is the date in Nepal',
          value: _useNepalTime,
          onChanged: (value) => setState(() => _useNepalTime = value),
        ),
        OptionChoice(
          title: 'Language from',
          value: _languageSource,
          choices: languageSources,
          onChanged: (value) => setState(() => _languageSource = value),
        ),
      ],
      child: SizedBox(
        height: 440,
        child: CalendarDateRangePicker(
          key: ValueKey((_useNepalTime, _languageSource)),
          initialStartDate: _start,
          initialEndDate: _end,
          firstDate: NepaliDateTime(2070),
          lastDate: NepaliDateTime(2090),
          selectableDayPredicate: null,
          calendarDelegate: NepaliCalendarDelegate(
            useNepalTime: _useNepalTime,
            languageSource: _languageSource,
          ),
          onStartDateChanged: (date) =>
              setState(() => _start = date as NepaliDateTime?),
          onEndDateChanged: (date) =>
              setState(() => _end = date as NepaliDateTime?),
        ),
      ),
    );
  }
}
