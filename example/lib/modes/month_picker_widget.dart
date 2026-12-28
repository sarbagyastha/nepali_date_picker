// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

/// Month Picker Example
class const MonthPickerWidget({super.key}) extends StatefulWidget {
  @override
  State<MonthPickerWidget> createState() => _MonthPickerWidgetState();
}

class _MonthPickerWidgetState extends State<MonthPickerWidget> {
  final _firstMonth = NepaliDateTime(2070);
  final _lastMonth = NepaliDateTime(2090, 12);
  NepaliDateTime _month = NepaliDateTime.now();

  void _handleMonthChanged(NepaliDateTime month) {
    setState(() => _month = month);
  }

  Future<void> _showDialog() async {
    final month = await showNepaliMonthPicker(
      context: context,
      initialMonth: _month,
      firstMonth: _firstMonth,
      lastMonth: _lastMonth,
    );
    if (month != null && mounted) _handleMonthChanged(month);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Dialog on mobile, docked on desktop',
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        NepaliMonthPickerField(
          initialMonth: _month,
          firstMonth: _firstMonth,
          lastMonth: _lastMonth,
          onMonthChanged: _handleMonthChanged,
        ),
        const SizedBox(height: 32),
        Text('Dialog', style: textTheme.titleMedium),
        const SizedBox(height: 16),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.tonal(
            onPressed: _showDialog,
            child: const Text('PICK MONTH'),
          ),
        ),
        const SizedBox(height: 32),
        Text('Inline', style: textTheme.titleMedium),
        const SizedBox(height: 16),
        NepaliMonthPicker(
          initialMonth: _month,
          firstMonth: _firstMonth,
          lastMonth: _lastMonth,
          onMonthChanged: _handleMonthChanged,
        ),
      ],
    );
  }
}
