// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/docked_date_picker.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

import '../dates.dart';
import '../widgets/code_view.dart';
import '../widgets/demo_scaffold.dart';
import '../widgets/options.dart';
import '../widgets/result_card.dart';

enum _Kind { field, docked, anchor, gregorian }

/// Shows [NepaliDatePickerField], [NepaliDockedDatePicker],
/// [NepaliDatePickerAnchor] and [DockedDatePicker].
class const DateFieldDemo(final Demo demo, {super.key}) extends StatefulWidget {
  @override
  State<DateFieldDemo> createState() => _DateFieldDemoState();
}

class _DateFieldDemoState extends State<DateFieldDemo> {
  static final _firstDate = NepaliDateTime(2070);
  static final _lastDate = NepaliDateTime(2090, 12, 30);

  final _formKey = GlobalKey<FormState>();
  NepaliDateTime? _date = NepaliDateTime.now();

  _Kind _kind = .field;
  NepaliDatePickerMode _mode = .adaptive;
  bool _canType = false;
  bool _showCalendarSwitch = true;
  bool _customHeader = false;
  bool _requireConfirmation = true;
  bool _disableSaturdays = false;
  bool _useForm = false;

  // The anchor is not a form field.
  bool get _inForm => _useForm && _kind != .anchor;

  bool get _hasMode => _kind == .field || _kind == .anchor;

  void _handleDateChanged(DateTime date) {
    setState(() => _date = NepaliDateTime.fromDateTime(date));
  }

  void _validate() {
    if (!_formKey.currentState!.validate()) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('The date is valid')));
  }

  Widget _buildHeader(
    BuildContext context,
    NepaliDockedDatePickerHeaderDetails details,
  ) {
    return ListTile(
      title: const Text('Select a date'),
      trailing: CalendarSystemSwitch(
        value: details.calendarSystem,
        onChanged: details.onCalendarSystemChanged,
      ),
    );
  }

  Widget _buildPicker() {
    final date = _date;
    // The form starts empty, to have something to validate.
    final initialDate = _inForm || date == null
        ? null
        : _disableSaturdays
        ? skipSaturday(date)
        : date;
    final predicate = _disableSaturdays ? isNotSaturday : null;
    final headerBuilder = _customHeader ? _buildHeader : null;
    // The initial date and the predicate have to change together.
    final key = ValueKey((_kind, _inForm, _disableSaturdays));

    return switch (_kind) {
      .field => NepaliDatePickerField(
        key: key,
        initialDate: initialDate,
        firstDate: _firstDate,
        lastDate: _lastDate,
        mode: _mode,
        canTypeInDialogMode: _canType,
        showCalendarSwitch: _showCalendarSwitch,
        headerBuilder: headerBuilder,
        requireConfirmation: _requireConfirmation,
        selectableDayPredicate: predicate,
        onDateChanged: _handleDateChanged,
      ),
      .docked => NepaliDockedDatePicker(
        key: key,
        initialDate: initialDate,
        firstDate: _firstDate,
        lastDate: _lastDate,
        showCalendarSwitch: _showCalendarSwitch,
        headerBuilder: headerBuilder,
        requireConfirmation: _requireConfirmation,
        selectableDayPredicate: predicate,
        onDateChanged: _handleDateChanged,
      ),
      .anchor => Center(
        child: NepaliDatePickerAnchor(
          key: key,
          initialDate: initialDate,
          firstDate: _firstDate,
          lastDate: _lastDate,
          mode: _mode,
          showCalendarSwitch: _showCalendarSwitch,
          headerBuilder: headerBuilder,
          requireConfirmation: _requireConfirmation,
          selectableDayPredicate: predicate,
          onDateChanged: _handleDateChanged,
          builder: (context, details) => FilledButton.icon(
            style: const ButtonStyle(sizeVariant: .medium),
            onPressed: details.toggle,
            icon: const Icon(Icons.event_rounded),
            label: Text(switch (details.date) {
              null => 'Select a date',
              final date => formatBs(context, date, 'MMMM d, y'),
            }),
          ),
        ),
      ),
      .gregorian => DockedDatePicker(
        key: key,
        initialDate: initialDate?.toDateTime(),
        firstDate: DateTime(2014),
        lastDate: DateTime(2033, 12, 31),
        requireConfirmation: _requireConfirmation,
        selectableDayPredicate: predicate,
        onDateChanged: _handleDateChanged,
      ),
    };
  }

  String get _code {
    final isGregorian = _kind == .gregorian;
    final type = isGregorian ? 'DateTime' : 'NepaliDateTime';
    final picker = codeOf(
      switch (_kind) {
        .field => 'NepaliDatePickerField',
        .docked => 'NepaliDockedDatePicker',
        .anchor => 'NepaliDatePickerAnchor',
        .gregorian => 'DockedDatePicker',
      },
      {
        'initialDate': _inForm ? null : '$type.now()',
        'firstDate': isGregorian ? 'DateTime(2014)' : 'NepaliDateTime(2070)',
        'lastDate': isGregorian
            ? 'DateTime(2033, 12, 31)'
            : 'NepaliDateTime(2090, 12, 30)',
        'mode': _hasMode && _mode != .adaptive ? '$_mode' : null,
        'canTypeInDialogMode': _kind == .field && _canType ? 'true' : null,
        'showCalendarSwitch': !isGregorian && !_showCalendarSwitch
            ? 'false'
            : null,
        'headerBuilder': !isGregorian && _customHeader
            ? '(context, details) => ${codeOf('ListTile', {
                'title': "const Text('Select a date')",
                'trailing': codeOf('CalendarSystemSwitch', {'value': 'details.calendarSystem', 'onChanged': 'details.onCalendarSystemChanged'}),
              })}'
            : null,
        'requireConfirmation': _requireConfirmation ? null : 'false',
        'selectableDayPredicate': _disableSaturdays
            ? '(date) => date.weekday != $type.saturday'
            : null,
        'onDateChanged': '(date) => print(date)',
        'builder': _kind == .anchor
            ? '(context, details) => ${codeOf('FilledButton', {'onPressed': 'details.toggle', 'child': "Text('\${details.date ?? 'Select a date'}')"})}'
            : null,
      },
    );
    final code = _inForm
        ? codeOf('Form', {'key': '_formKey', 'child': picker})
        : picker;
    return isGregorian
        ? "import 'package:nepali_date_picker/docked_date_picker.dart';\n\n"
              '$code'
        : code;
  }

  @override
  Widget build(BuildContext context) {
    final date = _date;

    return DemoScaffold(
      demo: widget.demo,
      result: ResultCard.date(context, date),
      code: _code,
      options: [
        if (_kind != .gregorian) ...[
          OptionSwitch(
            title: 'BS/AD switch',
            value: _showCalendarSwitch,
            onChanged: (value) => setState(() => _showCalendarSwitch = value),
          ),
          OptionSwitch(
            title: 'Custom header',
            subtitle: 'Above the docked calendar',
            value: _customHeader,
            onChanged: (value) => setState(() => _customHeader = value),
          ),
        ],
        if (_kind == .field)
          OptionSwitch(
            title: 'Type in dialog mode',
            subtitle: 'Only the calendar button opens the dialog',
            value: _canType,
            onChanged: (value) => setState(() => _canType = value),
          ),
        OptionSwitch(
          title: 'Require confirmation',
          subtitle: 'OK and Cancel in the docked calendar',
          value: _requireConfirmation,
          onChanged: (value) => setState(() => _requireConfirmation = value),
        ),
        OptionSwitch(
          title: 'Disable Saturdays',
          value: _disableSaturdays,
          onChanged: (value) => setState(() => _disableSaturdays = value),
        ),
        if (_kind != .anchor)
          OptionSwitch(
            title: 'Validate in a form',
            subtitle: 'Starts with an empty field',
            value: _useForm,
            onChanged: (value) => setState(() {
              _useForm = value;
              _date = value ? null : NepaliDateTime.now();
            }),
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
              _Kind.field: 'Field',
              _Kind.docked: 'Always docked',
              _Kind.anchor: 'Your own widget',
              _Kind.gregorian: 'Gregorian only',
            },
            onChanged: (value) => setState(() => _kind = value),
          ),
          if (_inForm)
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: .start,
                spacing: 16,
                children: [
                  _buildPicker(),
                  FilledButton(
                    onPressed: _validate,
                    child: const Text('Validate'),
                  ),
                ],
              ),
            )
          else
            _buildPicker(),
        ],
      ),
    );
  }
}
