// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// @docImport 'material.dart';
library;

import 'package:material_ui/material_ui.dart';
import 'package:nepali_utils/nepali_utils.dart';

import 'language_source.dart';
import 'nepali_calendar_delegate.dart';
import 'nepali_date_picker_anchor.dart';
import 'nepali_month_picker_anchor.dart';
import 'utils.dart';

/// A field to pick a month, which opens a dialog on mobile screens, and a docked
/// panel on desktop screens.
///
/// The user can't type in the field. The month is a [NepaliDateTime] on the
/// first day of the month.
///
/// ```dart
/// NepaliMonthPickerField(
///   initialMonth: NepaliDateTime(2081, 4),
///   firstMonth: NepaliDateTime(2070),
///   lastMonth: NepaliDateTime(2090, 12),
///   onMonthChanged: (month) => print(month),
/// )
/// ```
///
/// This is a [FormField], so an enclosing [Form] can validate, save and reset
/// it.
///
/// See also:
///
///  * [NepaliMonthPickerAnchor], to build your own component instead of a field.
///  * [showNepaliMonthPicker], which shows the dialog.
class NepaliMonthPickerField extends FormField<NepaliDateTime> {
  /// Creates a field to pick a month.
  NepaliMonthPickerField({
    required this.firstMonth,
    required this.lastMonth,
    this.initialMonth,
    this.currentMonth,
    this.mode = .adaptive,
    this.dockedBreakpoint = kDockedDatePickerBreakpoint,
    this.onMonthChanged,
    ValueChanged<NepaliDateTime>? onMonthSaved,
    super.validator,
    super.autovalidateMode,
    super.enabled,
    this.selectableMonthPredicate,
    this.requireConfirmation = true,
    this.helpText,
    this.cancelText,
    this.confirmText,
    this.fieldHintText,
    this.fieldLabelText,
    this.focusNode,
    this.useNepalTime = false,
    this.languageSource = .app,
    super.key,
  }) : super(
         initialValue: monthOf(initialMonth),
         onSaved: onMonthSaved == null
             ? null
             : (month) {
                 if (month != null) onMonthSaved(month);
               },
         builder: (field) =>
             (field as _NepaliMonthPickerFieldState)._buildField(),
       );

  /// The earliest month that the user can pick.
  final NepaliDateTime firstMonth;

  /// The latest month that the user can pick.
  final NepaliDateTime lastMonth;

  /// The month shown at first.
  ///
  /// If this changes, the field shows the new month. It must be between
  /// [firstMonth] and [lastMonth], and satisfy the [selectableMonthPredicate].
  final NepaliDateTime? initialMonth;

  /// The month to highlight as the current one.
  ///
  /// Defaults to the month of today, according to [useNepalTime].
  final NepaliDateTime? currentMonth;

  /// Whether to choose between the dialog and the docked panel by the width of
  /// the window, or to always use one of them.
  final NepaliDatePickerMode mode;

  /// The window width from which the month picker is docked.
  ///
  /// Only used if the [mode] is [NepaliDatePickerMode.adaptive].
  final double dockedBreakpoint;

  /// Called with the first day of the month that the user confirms.
  final ValueChanged<NepaliDateTime>? onMonthChanged;

  /// Decides which months can be picked.
  final bool Function(NepaliDateTime month)? selectableMonthPredicate;

  /// Whether the user has to confirm the month that is selected in the
  /// docked panel.
  ///
  /// If false, the docked panel has no cancel and confirm buttons, and
  /// selecting a month picks it and closes the docked panel.
  ///
  /// Has no effect on the dialog.
  final bool requireConfirmation;

  /// The text at the top of the dialog.
  final String? helpText;

  /// The label of the cancel button.
  final String? cancelText;

  /// The label of the confirm button.
  final String? confirmText;

  /// The hint text of the field.
  final String? fieldHintText;

  /// The label text of the field.
  final String? fieldLabelText;

  /// The focus node of the field.
  final FocusNode? focusNode;

  /// Whether "today" is the current date in Nepal instead of on the device.
  final bool useNepalTime;

  /// Where the language is read from.
  final LanguageSource languageSource;

  @override
  FormFieldState<NepaliDateTime> createState() =>
      _NepaliMonthPickerFieldState();
}

class _NepaliMonthPickerFieldState extends FormFieldState<NepaliDateTime> {
  @override
  NepaliMonthPickerField get widget => super.widget as NepaliMonthPickerField;

  @override
  void didUpdateWidget(NepaliMonthPickerField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!isSameMonth(widget.initialMonth, oldWidget.initialMonth) &&
        !isSameMonth(widget.initialMonth, value)) {
      setValue(monthOf(widget.initialMonth));
      if (hasError) {
        // The form can't be rebuilt during a build.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) validate();
        });
      }
    }
  }

  void _handleMonthChanged(NepaliDateTime month) {
    didChange(month);
    widget.onMonthChanged?.call(month);
  }

  Widget _buildField() {
    final month = value;
    final language = languageOf(context, widget.languageSource);
    final text = month == null
        ? ''
        : NepaliCalendarDelegate(languageSource: widget.languageSource)
              .formatMonthYear(month, MaterialLocalizations.of(context));

    return NepaliMonthPickerAnchor(
      mode: widget.mode,
      dockedBreakpoint: widget.dockedBreakpoint,
      initialMonth: month,
      firstMonth: widget.firstMonth,
      lastMonth: widget.lastMonth,
      currentMonth: widget.currentMonth,
      onMonthChanged: _handleMonthChanged,
      selectableMonthPredicate: widget.selectableMonthPredicate,
      requireConfirmation: widget.requireConfirmation,
      helpText: widget.helpText,
      cancelText: widget.cancelText,
      confirmText: widget.confirmText,
      useNepalTime: widget.useNepalTime,
      languageSource: widget.languageSource,
      builder: (context, details) => _ReadOnlyField(
        text: text,
        enabled: widget.enabled,
        focusNode: widget.focusNode,
        onTap: details.toggle,
        decoration: InputDecoration(
          hintText: widget.fieldHintText,
          labelText:
              widget.fieldLabelText ??
              (language == .nepali ? 'महिना' : 'Month'),
          errorText: errorText,
          suffixIcon: IconButton(
            icon: const Icon(Icons.calendar_month_outlined),
            tooltip: selectMonthText(language),
            onPressed: widget.enabled ? details.toggle : null,
          ),
        ),
      ),
    );
  }
}

/// A text field that shows the [text], and can't be edited.
class const _ReadOnlyField({
  required final String text,
  required final bool enabled,
  required final FocusNode? focusNode,
  required final VoidCallback onTap,
  required final InputDecoration decoration,
}) extends StatefulWidget {
  @override
  State<_ReadOnlyField> createState() => _ReadOnlyFieldState();
}

class _ReadOnlyFieldState extends State<_ReadOnlyField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.text,
  );

  @override
  void didUpdateWidget(_ReadOnlyField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != oldWidget.text) _controller.text = widget.text;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pickerInputTheme = theme.datePickerTheme.inputDecorationTheme;
    final inputTheme = InputDecorationTheme.of(context);
    final border =
        pickerInputTheme?.border ??
        inputTheme.border ??
        (theme.useMaterial3
            ? const OutlineInputBorder()
            : const UnderlineInputBorder());

    return TextField(
      controller: _controller,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      readOnly: true,
      onTap: widget.onTap,
      decoration: widget.decoration.applyDefaults(
        inputTheme.merge(pickerInputTheme).copyWith(border: border),
      ),
    );
  }
}
