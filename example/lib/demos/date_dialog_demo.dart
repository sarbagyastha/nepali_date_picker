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

/// Shows [showNepaliDatePicker].
class const DateDialogDemo(final Demo demo, {super.key})
    extends StatefulWidget {
  @override
  State<DateDialogDemo> createState() => _DateDialogDemoState();
}

class _DateDialogDemoState extends State<DateDialogDemo> {
  NepaliDateTime _date = NepaliDateTime.now();
  bool _hasTime = false;

  bool _showCalendarSwitch = true;
  CalendarSystem _calendarSystem = .bs;
  DatePickerEntryMode _entryMode = .calendar;
  DatePickerMode _mode = .day;
  bool _disableSaturdays = false;
  bool _useNepalTime = false;
  LanguageSource _languageSource = .app;
  bool _pickTime = false;

  Future<void> _pick() async {
    final date = await showNepaliDatePicker(
      context: context,
      initialDate: _disableSaturdays ? skipSaturday(_date) : _date,
      firstDate: NepaliDateTime(1970, 2, 5),
      lastDate: NepaliDateTime(2250, 11, 6),
      showCalendarSwitch: _showCalendarSwitch,
      initialCalendarSystem: _calendarSystem,
      initialEntryMode: _entryMode,
      initialDatePickerMode: _mode,
      selectableDayPredicate: _disableSaturdays ? isNotSaturday : null,
      useNepalTime: _useNepalTime,
      languageSource: _languageSource,
    );
    if (date == null || !mounted) return;

    final time = _pickTime
        ? await showTimePicker(context: context, initialTime: TimeOfDay.now())
        : null;
    if (!mounted) return;

    setState(() {
      _hasTime = time != null;
      _date = time == null ? date : date.mergeTime(time.hour, time.minute, 0);
    });
  }

  String get _code {
    final call = codeOf('showNepaliDatePicker', {
      'context': 'context',
      'initialDate': 'NepaliDateTime.now()',
      'firstDate': 'NepaliDateTime(1970, 2, 5)',
      'lastDate': 'NepaliDateTime(2250, 11, 6)',
      'showCalendarSwitch': _showCalendarSwitch ? 'true' : null,
      'initialCalendarSystem': _calendarSystem == .bs
          ? null
          : '$_calendarSystem',
      'initialEntryMode': _entryMode == .calendar ? null : '$_entryMode',
      'initialDatePickerMode': _mode == .day ? null : '$_mode',
      'selectableDayPredicate': _disableSaturdays
          ? '(date) => date.weekday != NepaliDateTime.saturday'
          : null,
      'useNepalTime': _useNepalTime ? 'true' : null,
      'languageSource': _languageSource == .app ? null : '$_languageSource',
    });
    if (!_pickTime) return 'final date = await $call;';
    return 'final date = await $call;\n'
        'if (date == null || !context.mounted) return;\n\n'
        'final time = await showTimePicker(\n'
        '  context: context,\n'
        '  initialTime: TimeOfDay.now(),\n'
        ');\n'
        'final dateTime = date.mergeTime(\n'
        '  time?.hour ?? 0,\n'
        '  time?.minute ?? 0,\n'
        '  0,\n'
        ');';
  }

  @override
  Widget build(BuildContext context) {
    return DemoScaffold(
      demo: widget.demo,
      result: ResultCard.date(
        context,
        _date,
        pattern: _hasTime ? '$fullDatePattern, h:mm a' : fullDatePattern,
      ),
      code: _code,
      options: [
        OptionSwitch(
          title: 'BS/AD switch',
          subtitle: 'In the header of the dialog',
          value: _showCalendarSwitch,
          onChanged: (value) => setState(() => _showCalendarSwitch = value),
        ),
        OptionSwitch(
          title: 'Disable Saturdays',
          value: _disableSaturdays,
          onChanged: (value) => setState(() => _disableSaturdays = value),
        ),
        OptionSwitch(
          title: 'Nepal time',
          subtitle: 'Today is the date in Nepal',
          value: _useNepalTime,
          onChanged: (value) => setState(() => _useNepalTime = value),
        ),
        OptionSwitch(
          title: 'Then pick a time',
          value: _pickTime,
          onChanged: (value) => setState(() => _pickTime = value),
        ),
        OptionChoice(
          title: 'Initial calendar',
          value: _calendarSystem,
          choices: const {CalendarSystem.bs: 'BS', CalendarSystem.ad: 'AD'},
          onChanged: (value) => setState(() => _calendarSystem = value),
        ),
        OptionChoice(
          title: 'Entry mode',
          value: _entryMode,
          choices: entryModes,
          onChanged: (value) => setState(() => _entryMode = value),
        ),
        OptionChoice(
          title: 'Start with',
          value: _mode,
          choices: const {
            DatePickerMode.day: 'Days',
            DatePickerMode.year: 'Years',
          },
          onChanged: (value) => setState(() => _mode = value),
        ),
        OptionChoice(
          title: 'Language from',
          value: _languageSource,
          choices: languageSources,
          onChanged: (value) => setState(() => _languageSource = value),
        ),
      ],
      child: PickButton(
        icon: Icons.calendar_month_rounded,
        label: 'Pick a date',
        onPressed: _pick,
      ),
    );
  }
}
