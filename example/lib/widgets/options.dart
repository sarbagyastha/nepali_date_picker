// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

/// An option that is on or off.
class const OptionSwitch({
  required final String title,
  required final bool value,
  required final ValueChanged<bool> onChanged,
  final String? subtitle,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      value: value,
      onChanged: onChanged,
    );
  }
}

/// An option with a few values to choose from.
class const OptionChoice<T>({
  required final String title,
  required final T value,
  required final Map<T, String> choices,
  required final ValueChanged<T> onChanged,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 8,
        children: [
          Text(title, style: Theme.of(context).textTheme.bodyLarge),
          ToggleGroup(value: value, choices: choices, onChanged: onChanged),
        ],
      ),
    );
  }
}

/// A row of Expressive toggle buttons, one of which is selected.
class const ToggleGroup<T>({
  required final T value,
  required final Map<T, String> choices,
  required final ValueChanged<T> onChanged,
  final ButtonSizeVariant size = .xSmall,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final MapEntry(key: choice, value: label) in choices.entries)
          FilledButton.tonal(
            isSelected: choice == value,
            style: ButtonStyle(sizeVariant: size),
            onPressed: () => onChanged(choice),
            child: Text(label),
          ),
      ],
    );
  }
}

/// The names of the [DatePickerEntryMode]s.
const entryModes = {
  DatePickerEntryMode.calendar: 'Calendar',
  DatePickerEntryMode.input: 'Input',
  DatePickerEntryMode.calendarOnly: 'Calendar only',
  DatePickerEntryMode.inputOnly: 'Input only',
};

/// The names of the [LanguageSource]s.
const languageSources = {
  LanguageSource.app: 'App',
  LanguageSource.device: 'Device',
};

/// The names of the [NepaliDatePickerMode]s.
const pickerModes = {
  NepaliDatePickerMode.adaptive: 'Adaptive',
  NepaliDatePickerMode.dialog: 'Dialog',
  NepaliDatePickerMode.docked: 'Docked',
};

/// The large button that opens a picker.
class const PickButton({
  required final IconData icon,
  required final String label,
  required final VoidCallback onPressed,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: FilledButton.icon(
        style: const ButtonStyle(sizeVariant: .medium),
        icon: Icon(icon),
        label: Text(label),
        onPressed: onPressed,
      ),
    );
  }
}
