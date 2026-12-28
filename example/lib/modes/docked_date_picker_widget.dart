// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/docked_date_picker.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

/// Docked Date Picker Example
class const DockedDatePickerWidget({super.key}) extends StatefulWidget {
  @override
  State<DockedDatePickerWidget> createState() => _DockedDatePickerWidgetState();
}

class _DockedDatePickerWidgetState extends State<DockedDatePickerWidget> {
  final _initialDate = NepaliDateTime.now();
  final _initialGregorianDate = DateTime.now();
  late NepaliDateTime _date = _initialDate;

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
        NepaliDatePickerField(
          initialDate: _initialDate,
          firstDate: NepaliDateTime(2070),
          lastDate: NepaliDateTime(2090, 12, 30),
        ),
        const SizedBox(height: 32),
        Text('Custom component', style: textTheme.titleMedium),
        const SizedBox(height: 16),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: NepaliDatePickerAnchor(
            firstDate: NepaliDateTime(2070),
            lastDate: NepaliDateTime(2090, 12, 30),
            builder: (context, details) => FilledButton.tonalIcon(
              onPressed: details.toggle,
              icon: const Icon(Icons.event),
              label: Text(switch (details.date) {
                null => 'Select a date',
                final date => NepaliDateFormat.yMMMMd().format(date),
              }),
            ),
          ),
        ),
        const SizedBox(height: 32),
        Text('Bikram Sambat and Gregorian', style: textTheme.titleMedium),
        const SizedBox(height: 16),
        NepaliDockedDatePicker(
          initialDate: _initialDate,
          firstDate: NepaliDateTime(2070),
          lastDate: NepaliDateTime(2090, 12, 30),
          onDateChanged: (date) => setState(() => _date = date),
        ),
        const SizedBox(height: 8),
        Text(
          '${NepaliDateFormat.yMMMMd().format(_date)} BS\n'
          '${DateUtils.dateOnly(_date.toDateTime()).toString().split(' ').first} AD',
        ),
        const SizedBox(height: 32),
        Text('Gregorian only', style: textTheme.titleMedium),
        const SizedBox(height: 16),
        DockedDatePicker(
          initialDate: _initialGregorianDate,
          firstDate: DateTime(2020),
          lastDate: DateTime(2040, 12, 31),
        ),
      ],
    );
  }
}
