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

/// Shows a [CalendarDatePicker] with a [NepaliCalendarDelegate].
class const InlineCalendarDemo(final Demo demo, {super.key})
    extends StatefulWidget {
  @override
  State<InlineCalendarDemo> createState() => _InlineCalendarDemoState();
}

class _InlineCalendarDemoState extends State<InlineCalendarDemo> {
  final _today = NepaliDateTime.now();
  late NepaliDateTime _date = _today;

  late final _events = <(NepaliDateTime, List<String>)>[
    (_today.subtract(const Duration(days: 5)), ['Dentist']),
    (_today, ['Team lunch', 'Release day']),
    (_today.add(const Duration(days: 3)), ['Seminar']),
    (_today.add(const Duration(days: 8)), ['Family dinner', 'Movie night']),
  ];

  bool _onlyEventDays = false;
  bool _useNepalTime = false;

  List<String> _eventsOn(DateTime date) => [
    for (final (day, titles) in _events)
      if (isSameDay(day, date as NepaliDateTime)) ...titles,
  ];

  Widget _buildDay(BuildContext context, CalendarDatePickerDayDetails details) {
    if (_eventsOn(details.day).isEmpty) return details.child;

    final colors = Theme.of(context).colorScheme;
    return Stack(
      fit: .passthrough,
      children: [
        details.child,
        Positioned(
          left: 0,
          right: 0,
          bottom: 5,
          child: IgnorePointer(
            child: Icon(
              Icons.circle,
              size: 5,
              color: details.states.contains(WidgetState.selected)
                  ? colors.onPrimary
                  : colors.tertiary,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final events = _eventsOn(_date);

    return DemoScaffold(
      demo: widget.demo,
      result: ResultCard.date(context, _date),
      code: codeOf('CalendarDatePicker', {
        'initialDate': 'NepaliDateTime.now()',
        'firstDate': 'NepaliDateTime(2070)',
        'lastDate': 'NepaliDateTime(2090)',
        'calendarDelegate': _useNepalTime
            ? 'const NepaliCalendarDelegate(useNepalTime: true)'
            : 'const NepaliCalendarDelegate()',
        'selectableDayPredicate': _onlyEventDays
            ? '(date) => hasEvents(date as NepaliDateTime)'
            : null,
        'dayBuilder':
            '(context, details) => ${codeOf('Badge', {'isLabelVisible': 'hasEvents(details.day as NepaliDateTime)', 'child': 'details.child'})}',
        'onDateChanged': '(date) => print(date as NepaliDateTime)',
      }),
      options: [
        OptionSwitch(
          title: 'Only days with events',
          subtitle: 'Disables all other days',
          value: _onlyEventDays,
          onChanged: (value) => setState(() {
            _onlyEventDays = value;
            _date = _today;
          }),
        ),
        OptionSwitch(
          title: 'Nepal time',
          subtitle: 'Today is the date in Nepal',
          value: _useNepalTime,
          onChanged: (value) => setState(() => _useNepalTime = value),
        ),
      ],
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              CalendarDatePicker(
                key: ValueKey((_onlyEventDays, _useNepalTime)),
                initialDate: _date,
                firstDate: NepaliDateTime(2070),
                lastDate: NepaliDateTime(2090),
                calendarDelegate: NepaliCalendarDelegate(
                  useNepalTime: _useNepalTime,
                ),
                selectableDayPredicate: _onlyEventDays
                    ? (date) => _eventsOn(date).isNotEmpty
                    : null,
                dayBuilder: _buildDay,
                onDateChanged: (date) =>
                    setState(() => _date = date as NepaliDateTime),
              ),
              Text('Events', style: theme.textTheme.titleMediumEmphasized),
              const SizedBox(height: 8),
              if (events.isEmpty)
                const ListTile(
                  contentPadding: .zero,
                  leading: Icon(Icons.event_busy_rounded),
                  title: Text('No events'),
                ),
              for (final title in events)
                ListTile(
                  contentPadding: .zero,
                  leading: Icon(
                    Icons.event_available_rounded,
                    color: theme.colorScheme.tertiary,
                  ),
                  title: Text(title),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
