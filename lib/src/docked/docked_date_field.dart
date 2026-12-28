// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:material_ui/material_ui.dart';

class DockedDateField extends StatefulWidget {
  const DockedDateField({
    super.key,
    required this.date,
    required this.revision,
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
    this.readOnly = false,
    this.onTap,
    this.suffixIcon,
  });

  final DateTime? date;
  final int revision;
  final DateTime firstDate;
  final DateTime lastDate;
  final CalendarDelegate<DateTime> calendarDelegate;
  final ValueChanged<DateTime?> onDateTyped;
  final ValueChanged<DateTime> onDateSubmitted;
  final ValueChanged<DateTime> onDateSaved;
  final SelectableDayPredicate? selectableDayPredicate;
  final String? errorFormatText;
  final String? errorInvalidText;
  final String? fieldHintText;
  final String? fieldLabelText;
  final bool acceptEmptyDate;
  final FocusNode? focusNode;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffixIcon;

  @override
  State<DockedDateField> createState() => _DockedDateFieldState();
}

class _DockedDateFieldState extends State<DockedDateField> {
  final GlobalKey<FormFieldState<String>> _formFieldKey = GlobalKey<FormFieldState<String>>();
  final TextEditingController _controller = TextEditingController();
  DateTime? _date;

  String _dateText = '';
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _date = widget.date;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _isInitialized = true;
      _showDate();
      return;
    }
    // The language may have changed. The text can't change during the build,
    // because it would rebuild an enclosing Form.
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      if (mounted && _controller.text == _dateText) {
        _showDate();
      }
    }, debugLabel: 'DockedDateField.localize');
  }

  @override
  void didUpdateWidget(DockedDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.revision != oldWidget.revision) {
      WidgetsBinding.instance.addPostFrameCallback((Duration _) {
        if (mounted) {
          _date = widget.date;
          _showDate();
          final FormFieldState<String>? formField = _formFieldKey.currentState;
          if (formField != null && formField.hasError) {
            formField.validate();
          }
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
    _controller.value = TextEditingValue(
      text: _dateText,
      selection: TextSelection.collapsed(offset: _dateText.length),
    );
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
        key: _formFieldKey,
        controller: _controller,
        focusNode: widget.focusNode,
        readOnly: widget.readOnly,
        onTap: widget.onTap,
        decoration: InputDecoration(
          hintText: widget.fieldHintText ?? widget.calendarDelegate.dateHelpText(localizations),
          labelText: widget.fieldLabelText ?? localizations.dateInputLabel,
          suffixIcon: widget.suffixIcon,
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
