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

/// Shows [showNepaliDateRangePicker].
class const DateRangeDemo(final Demo demo, {super.key}) extends StatefulWidget {
  @override
  State<DateRangeDemo> createState() => _DateRangeDemoState();
}

class _DateRangeDemoState extends State<DateRangeDemo> {
  DateTimeRange<NepaliDateTime> _range = DateTimeRange(
    start: NepaliDateTime.now(),
    end: NepaliDateTime.now().add(const Duration(days: 5)),
  );

  DatePickerEntryMode _entryMode = .calendar;
  bool _useNepalTime = false;
  LanguageSource _languageSource = .app;

  Future<void> _pick() async {
    final range = await showNepaliDateRangePicker(
      context: context,
      initialDateRange: _range,
      firstDate: NepaliDateTime(2000),
      lastDate: NepaliDateTime(2099, 12),
      initialEntryMode: _entryMode,
      useNepalTime: _useNepalTime,
      languageSource: _languageSource,
    );
    if (range != null && mounted) setState(() => _range = range);
  }

  @override
  Widget build(BuildContext context) {
    final call = codeOf('showNepaliDateRangePicker', {
      'context': 'context',
      'firstDate': 'NepaliDateTime(2000)',
      'lastDate': 'NepaliDateTime(2099, 12)',
      'initialEntryMode': _entryMode == .calendar ? null : '$_entryMode',
      'useNepalTime': _useNepalTime ? 'true' : null,
      'languageSource': _languageSource == .app ? null : '$_languageSource',
    });

    return DemoScaffold(
      demo: widget.demo,
      result: ResultCard(
        dates: [
          (formatBs(context, _range.start), formatAd(_range.start)),
          (formatBs(context, _range.end), formatAd(_range.end)),
        ],
      ),
      code: 'final range = await $call;',
      options: [
        OptionSwitch(
          title: 'Nepal time',
          subtitle: 'Today is the date in Nepal',
          value: _useNepalTime,
          onChanged: (value) => setState(() => _useNepalTime = value),
        ),
        OptionChoice(
          title: 'Entry mode',
          value: _entryMode,
          choices: entryModes,
          onChanged: (value) => setState(() => _entryMode = value),
        ),
        OptionChoice(
          title: 'Language from',
          value: _languageSource,
          choices: languageSources,
          onChanged: (value) => setState(() => _languageSource = value),
        ),
      ],
      child: PickButton(
        icon: Icons.date_range_rounded,
        label: 'Pick a range',
        onPressed: _pick,
      ),
    );
  }
}
