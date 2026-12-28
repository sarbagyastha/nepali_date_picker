// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';

/// The text field of a docked date picker.
///
/// This behaves like [InputDatePickerFormField], but also reports the date while
/// the user is typing, with [onDateTyped].
class DockedDateField extends StatefulWidget {
  /// Creates the text field of a docked date picker.
  const DockedDateField({
    super.key,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.calendarDelegate,
    required this.onDateTyped,
    required this.onDateSubmitted,
    required this.onDateSaved,
    this.selectableDayPredicate,
    this.errorFormatText,
    this.errorInvalidText,
    this.fieldHintText,
    this.fieldLabelText,
    this.acceptEmptyDate = false,
    this.focusNode,
  });

  /// The date shown at first.
  ///
  /// If this changes, the new date replaces the text.
  final DateTime? initialDate;

  /// The earliest valid date.
  final DateTime firstDate;

  /// The latest valid date.
  final DateTime lastDate;

  /// Parses and formats the text.
  final CalendarDelegate<DateTime> calendarDelegate;

  /// Called on each edit by the user, with null if the text is not a valid date.
  final ValueChanged<DateTime?> onDateTyped;

  /// Called when the user submits a valid date.
  final ValueChanged<DateTime> onDateSubmitted;

  /// Called when an enclosing [Form] is saved with a valid date.
  final ValueChanged<DateTime> onDateSaved;

  /// Function to provide full control over which dates are valid.
  final SelectableDayPredicate? selectableDayPredicate;

  /// The error text shown if the text is not a date.
  final String? errorFormatText;

  /// The error text shown if the date is not valid.
  final String? errorInvalidText;

  /// The hint text, which defaults to the date format.
  final String? fieldHintText;

  /// The label text.
  final String? fieldLabelText;

  /// Whether an empty field is valid.
  final bool acceptEmptyDate;

  /// The focus node of the text field.
  final FocusNode? focusNode;

  @override
  State<DockedDateField> createState() => _DockedDateFieldState();
}

class _DockedDateFieldState extends State<DockedDateField> {
  final TextEditingController _controller = TextEditingController();
  DateTime? _date;

  // The text of [_date], used to tell whether the user has edited it.
  String _dateText = '';

  @override
  void initState() {
    super.initState();
    _date = widget.initialDate;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The format depends on the locale, but don't discard what the user typed.
    if (_controller.text == _dateText) {
      _showDate();
    }
  }

  @override
  void didUpdateWidget(DockedDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDate != oldWidget.initialDate) {
      // The form field can't be updated during a build, so do it after the frame.
      WidgetsBinding.instance.addPostFrameCallback((Duration _) {
        if (mounted) {
          _date = widget.initialDate;
          _showDate();
        }
      }, debugLabel: 'DockedDateField.update');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showDate() {
    final DateTime? date = _date;
    _dateText = date == null
        ? ''
        : widget.calendarDelegate.formatCompactDate(date, MaterialLocalizations.of(context));
    _controller.value = TextEditingValue(text: _dateText);
  }

  DateTime? _parse(String? text) {
    return widget.calendarDelegate.parseCompactDate(text, MaterialLocalizations.of(context));
  }

  bool _isValid(DateTime date) {
    return !date.isBefore(widget.firstDate) &&
        !date.isAfter(widget.lastDate) &&
        (widget.selectableDayPredicate?.call(date) ?? true);
  }

  DateTime? _parseValid(String? text) {
    final DateTime? date = _parse(text);
    return date != null && _isValid(date) ? date : null;
  }

  String? _validate(String? text) {
    if ((text == null || text.isEmpty) && widget.acceptEmptyDate) {
      return null;
    }
    final DateTime? date = _parse(text);
    if (date == null) {
      return widget.errorFormatText ?? MaterialLocalizations.of(context).invalidDateFormatLabel;
    }
    if (!_isValid(date)) {
      return widget.errorInvalidText ?? MaterialLocalizations.of(context).dateOutOfRangeLabel;
    }
    return null;
  }

  void _commit(String? text, ValueChanged<DateTime> callback) {
    if (_parseValid(text) case final DateTime date) {
      _date = date;
      _dateText = text!;
      callback(date);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MaterialLocalizations localizations = MaterialLocalizations.of(context);
    final InputDecorationThemeData? pickerInputTheme = theme.datePickerTheme.inputDecorationTheme;
    final InputDecorationThemeData inputTheme = InputDecorationTheme.of(context);
    final InputBorder border =
        pickerInputTheme?.border ??
        inputTheme.border ??
        (theme.useMaterial3 ? const OutlineInputBorder() : const UnderlineInputBorder());

    return Semantics(
      container: true,
      child: TextFormField(
        controller: _controller,
        focusNode: widget.focusNode,
        decoration: InputDecoration(
          hintText: widget.fieldHintText ?? widget.calendarDelegate.dateHelpText(localizations),
          labelText: widget.fieldLabelText ?? localizations.dateInputLabel,
        ).applyDefaults(inputTheme.merge(pickerInputTheme).copyWith(border: border)),
        keyboardType: TextInputType.datetime,
        inputFormatters: widget.calendarDelegate.keyboardInputFormatters(localizations),
        validator: _validate,
        onChanged: (String text) => widget.onDateTyped(_parseValid(text)),
        onFieldSubmitted: (String text) => _commit(text, widget.onDateSubmitted),
        onSaved: (String? text) => _commit(text, widget.onDateSaved),
      ),
    );
  }
}
