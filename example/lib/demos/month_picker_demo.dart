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

enum _Kind { dialog, field, anchor, inline }

/// Shows [showNepaliMonthPicker], [NepaliMonthPickerField],
/// [NepaliMonthPickerAnchor] and [NepaliMonthPicker].
class const MonthPickerDemo(final Demo demo, {super.key})
    extends StatefulWidget {
  @override
  State<MonthPickerDemo> createState() => _MonthPickerDemoState();
}

class _MonthPickerDemoState extends State<MonthPickerDemo> {
  static final _firstMonth = NepaliDateTime(2070);
  static final _lastMonth = NepaliDateTime(2090, 12);

  late NepaliDateTime _month = _currentMonth;

  _Kind _kind = .dialog;
  NepaliDatePickerMode _mode = .adaptive;
  bool _requireConfirmation = true;
  bool _disableFuture = false;
  bool _useNepalTime = false;

  bool get _hasMode => _kind == .field || _kind == .anchor;

  NepaliDateTime get _currentMonth {
    final now = _useNepalTime
        ? NepaliDateTime.nepalNow()
        : NepaliDateTime.now();
    return NepaliDateTime(now.year, now.month);
  }

  bool _isNotFuture(NepaliDateTime month) => !month.isAfter(_currentMonth);

  void _handleMonthChanged(NepaliDateTime month) {
    setState(() => _month = month);
  }

  // The selected month has to be selectable with the new options.
  void _updateOptions(VoidCallback update) {
    setState(() {
      update();
      if (_disableFuture && !_isNotFuture(_month)) _month = _currentMonth;
    });
  }

  Future<void> _pick() async {
    final month = await showNepaliMonthPicker(
      context: context,
      initialMonth: _month,
      firstMonth: _firstMonth,
      lastMonth: _lastMonth,
      selectableMonthPredicate: _disableFuture ? _isNotFuture : null,
      useNepalTime: _useNepalTime,
    );
    if (month != null && mounted) _handleMonthChanged(month);
  }

  Widget _buildPicker() {
    final predicate = _disableFuture ? _isNotFuture : null;
    final key = ValueKey((_kind, _disableFuture, _useNepalTime));

    return switch (_kind) {
      .dialog => PickButton(
        icon: Icons.calendar_view_month_rounded,
        label: 'Pick a month',
        onPressed: _pick,
      ),
      .field => NepaliMonthPickerField(
        key: key,
        initialMonth: _month,
        firstMonth: _firstMonth,
        lastMonth: _lastMonth,
        mode: _mode,
        requireConfirmation: _requireConfirmation,
        selectableMonthPredicate: predicate,
        useNepalTime: _useNepalTime,
        onMonthChanged: _handleMonthChanged,
      ),
      .anchor => Center(
        child: NepaliMonthPickerAnchor(
          key: key,
          initialMonth: _month,
          firstMonth: _firstMonth,
          lastMonth: _lastMonth,
          mode: _mode,
          requireConfirmation: _requireConfirmation,
          selectableMonthPredicate: predicate,
          useNepalTime: _useNepalTime,
          onMonthChanged: _handleMonthChanged,
          builder: (context, details) => FilledButton.icon(
            style: const ButtonStyle(sizeVariant: .medium),
            onPressed: details.toggle,
            icon: const Icon(Icons.calendar_view_month_rounded),
            label: Text(switch (details.month) {
              null => 'Select a month',
              final month => formatBs(context, month, 'MMMM y'),
            }),
          ),
        ),
      ),
      .inline => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: NepaliMonthPicker(
            key: key,
            initialMonth: _month,
            firstMonth: _firstMonth,
            lastMonth: _lastMonth,
            selectableMonthPredicate: predicate,
            useNepalTime: _useNepalTime,
            onMonthChanged: _handleMonthChanged,
          ),
        ),
      ),
    };
  }

  String get _code {
    final code = codeOf(
      switch (_kind) {
        .dialog => 'showNepaliMonthPicker',
        .field => 'NepaliMonthPickerField',
        .anchor => 'NepaliMonthPickerAnchor',
        .inline => 'NepaliMonthPicker',
      },
      {
        'context': _kind == .dialog ? 'context' : null,
        'initialMonth': 'NepaliDateTime.now()',
        'firstMonth': 'NepaliDateTime(2070)',
        'lastMonth': 'NepaliDateTime(2090, 12)',
        'mode': _hasMode && _mode != .adaptive ? '$_mode' : null,
        'requireConfirmation': _hasMode && !_requireConfirmation
            ? 'false'
            : null,
        'selectableMonthPredicate': _disableFuture
            ? '(month) => !month.isAfter(NepaliDateTime.now())'
            : null,
        'useNepalTime': _useNepalTime ? 'true' : null,
        'onMonthChanged': _kind == .dialog ? null : '(month) => print(month)',
        'builder': _kind == .anchor
            ? '(context, details) => ${codeOf('FilledButton', {'onPressed': 'details.toggle', 'child': "Text('\${details.month ?? 'Select a month'}')"})}'
            : null,
      },
    );
    return _kind == .dialog ? 'final month = await $code;' : code;
  }

  @override
  Widget build(BuildContext context) {
    final lastDay = NepaliDateTime(_month.year, _month.month, _month.totalDays);

    return DemoScaffold(
      demo: widget.demo,
      result: ResultCard(
        dates: [
          (
            formatBs(context, _month, 'MMMM y'),
            '${formatAd(_month, 'MMM d, y')} – ${formatAd(lastDay, 'MMM d, y')}',
          ),
        ],
      ),
      code: _code,
      options: [
        OptionSwitch(
          title: 'Disable future months',
          value: _disableFuture,
          onChanged: (value) => _updateOptions(() => _disableFuture = value),
        ),
        OptionSwitch(
          title: 'Nepal time',
          subtitle: 'The current month is the one in Nepal',
          value: _useNepalTime,
          onChanged: (value) => _updateOptions(() => _useNepalTime = value),
        ),
        if (_hasMode)
          OptionSwitch(
            title: 'Require confirmation',
            subtitle: 'OK and Cancel in the docked panel',
            value: _requireConfirmation,
            onChanged: (value) => setState(() => _requireConfirmation = value),
          ),
        if (_hasMode)
          OptionChoice(
            title: 'Mode',
            value: _mode,
            choices: pickerModes,
            onChanged: (value) => setState(() => _mode = value),
          ),
      ],
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 24,
        children: [
          ToggleGroup(
            size: .small,
            value: _kind,
            choices: const {
              _Kind.dialog: 'Dialog',
              _Kind.field: 'Field',
              _Kind.anchor: 'Your own widget',
              _Kind.inline: 'Inline',
            },
            onChanged: (value) => setState(() => _kind = value),
          ),
          _buildPicker(),
        ],
      ),
    );
  }
}
