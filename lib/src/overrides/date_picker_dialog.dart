// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_utils/nepali_utils.dart';

import '../calendar_system.dart';
import '../docked/docked_calendar_delegate.dart';
import '../gregorian_delegate.dart';
import '../nepali_calendar_delegate.dart';

// The sizes and text scale limits are those of DatePickerDialog.
const Size _calendarPortraitDialogSizeM2 = Size(330.0, 518.0);
const Size _calendarPortraitDialogSizeM3 = Size(360.0, 568.0);
const Size _calendarLandscapeDialogSize = Size(496.0, 346.0);
const Size _inputPortraitDialogSizeM2 = Size(330.0, 270.0);
const Size _inputPortraitDialogSizeM3 = Size(328.0, 270.0);
const Size _inputLandscapeDialogSize = Size(496.0, 160.0);
const Duration _dialogSizeAnimationDuration = Duration(milliseconds: 200);
const double _inputFormPortraitHeight = 98.0;
const double _inputFormLandscapeHeight = 108.0;
const double _headerPortraitHeight = 120.0;
const double _headerLandscapeWidth = 152.0;

const double _maxTextScaleFactor = 3.0;
const double _maxHeaderTextScaleFactor = 1.4;
const double _maxSwitchTextScaleFactor = 1.3;
const double _fontSizeToScale = 14.0;

/// A copy of [DatePickerDialog] that can switch between the Bikram Sambat and
/// the Gregorian calendar with a [CalendarSystemSwitch] in its header.
///
/// All dates must be at midnight. Pops a [NepaliDateTime] when confirmed.
class const NepaliDatePickerDialog({
  required final NepaliCalendarDelegate calendarDelegate,
  required final NepaliDateTime? initialDate,
  required final NepaliDateTime firstDate,
  required final NepaliDateTime lastDate,
  required final NepaliDateTime currentDate,
  required final bool showCalendarSwitch,
  required final CalendarSystem initialCalendarSystem,
  final ValueChanged<CalendarSystem>? onCalendarSystemChanged,
  final DatePickerEntryMode initialEntryMode = .calendar,
  final SelectableDayPredicate? selectableDayPredicate,
  final String? helpText,
  final String? cancelText,
  final String? confirmText,
  final DatePickerMode initialCalendarMode = .day,
  final String? errorFormatText,
  final String? errorInvalidText,
  final String? fieldHintText,
  final String? fieldLabelText,
  final TextInputType? keyboardType,
  final ValueChanged<DatePickerEntryMode>? onDatePickerModeChange,
  final Icon? switchToInputEntryModeIcon,
  final Icon? switchToCalendarEntryModeIcon,
  super.key,
}) extends StatefulWidget {
  @override
  State<NepaliDatePickerDialog> createState() => _NepaliDatePickerDialogState();
}

class _NepaliDatePickerDialogState extends State<NepaliDatePickerDialog> {
  late CalendarSystem _calendarSystem = widget.initialCalendarSystem;
  late DatePickerEntryMode _entryMode = widget.initialEntryMode;
  AutovalidateMode _autovalidateMode = .disabled;

  /// The selected day, in the calendar that is shown.
  late DateTime? _selectedDate = _convert(widget.initialDate);

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Keeps the state of the calendar when the orientation changes. Each calendar
  // has its own key, so that switching opens the month of the selected day.
  final Map<CalendarSystem, GlobalKey> _calendarKeys = {
    for (final system in CalendarSystem.values) system: GlobalKey(),
  };

  bool get _isInput => _entryMode == .input || _entryMode == .inputOnly;

  CalendarDelegate<DateTime> get _delegate => switch (_calendarSystem) {
    .bs => widget.calendarDelegate,
    .ad => const LenientGregorianDelegate(),
  };

  /// Returns the same day in the calendar that is shown.
  DateTime? _convert(DateTime? date) =>
      date == null ? null : convertDate(_delegate, date);

  bool _isSelectable(DateTime date) {
    // Dates outside of the range may not exist in Bikram Sambat.
    return date.microsecondsSinceEpoch >=
            widget.firstDate.microsecondsSinceEpoch &&
        date.microsecondsSinceEpoch <= widget.lastDate.microsecondsSinceEpoch &&
        widget.selectableDayPredicate!(
          widget.calendarDelegate.fromDateTime(date),
        );
  }

  void _handleCalendarSystemChanged(CalendarSystem calendarSystem) {
    if (calendarSystem == _calendarSystem) return;
    // Keeps a typed date, if it is valid.
    if (_isInput) _formKey.currentState?.save();
    setState(() {
      _calendarSystem = calendarSystem;
      _selectedDate = _convert(_selectedDate);
      _autovalidateMode = .disabled;
    });
    widget.onCalendarSystemChanged?.call(calendarSystem);
  }

  void _handleOk() {
    if (_isInput) {
      final form = _formKey.currentState!;
      if (!form.validate()) {
        setState(() => _autovalidateMode = .always);
        return;
      }
      form.save();
    }
    final selectedDate = _selectedDate;
    Navigator.pop(
      context,
      selectedDate == null
          ? null
          : widget.calendarDelegate.fromDateTime(selectedDate),
    );
  }

  void _handleEntryModeToggle() {
    if (_isInput) _formKey.currentState!.save();
    setState(() {
      _autovalidateMode = .disabled;
      _entryMode = _isInput ? .calendar : .input;
    });
    widget.onDatePickerModeChange?.call(_entryMode);
  }

  void _handleDateChanged(DateTime date) {
    setState(() => _selectedDate = date);
  }

  Size _dialogSize(Orientation orientation, bool useMaterial3) {
    return switch ((_isInput, orientation)) {
      (false, .portrait) =>
        useMaterial3
            ? _calendarPortraitDialogSizeM3
            : _calendarPortraitDialogSizeM2,
      (true, .portrait) =>
        useMaterial3 ? _inputPortraitDialogSizeM3 : _inputPortraitDialogSizeM2,
      (false, .landscape) => _calendarLandscapeDialogSize,
      (true, .landscape) => _inputLandscapeDialogSize,
    };
  }

  Widget _buildCalendar() {
    return CalendarDatePicker(
      key: _calendarKeys[_calendarSystem],
      calendarDelegate: _delegate,
      initialDate: _selectedDate,
      firstDate: _convert(widget.firstDate)!,
      lastDate: _convert(widget.lastDate)!,
      currentDate: _convert(widget.currentDate),
      onDateChanged: _handleDateChanged,
      selectableDayPredicate: widget.selectableDayPredicate == null
          ? null
          : _isSelectable,
      initialCalendarMode: widget.initialCalendarMode,
    );
  }

  Widget _buildInput(Orientation orientation) {
    return Form(
      key: _formKey,
      autovalidateMode: _autovalidateMode,
      child: SizedBox(
        height: orientation == .portrait
            ? _inputFormPortraitHeight
            : _inputFormLandscapeHeight,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Shortcuts(
            // Pressing enter on the field moves focus to the next control.
            shortcuts: const {
              SingleActivator(LogicalKeyboardKey.enter): NextFocusIntent(),
            },
            child: Column(
              mainAxisAlignment: .center,
              children: [
                Flexible(
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 2.0,
                    child: InputDatePickerFormField(
                      // A new field shows the date in the other calendar.
                      key: ValueKey(_calendarSystem),
                      calendarDelegate: _delegate,
                      initialDate: _selectedDate,
                      firstDate: _convert(widget.firstDate)!,
                      lastDate: _convert(widget.lastDate)!,
                      onDateSubmitted: _handleDateChanged,
                      onDateSaved: _handleDateChanged,
                      selectableDayPredicate:
                          widget.selectableDayPredicate == null
                          ? null
                          : _isSelectable,
                      errorFormatText: widget.errorFormatText,
                      errorInvalidText: widget.errorInvalidText,
                      fieldHintText: widget.fieldHintText,
                      fieldLabelText: widget.fieldLabelText,
                      keyboardType: widget.keyboardType,
                      autofocus: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActions(Orientation orientation) {
    final theme = DatePickerTheme.of(context);
    final defaults = DatePickerTheme.defaults(context);
    final localizations = MaterialLocalizations.of(context);
    final cancelLabel = localizations.cancelButtonLabel;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52.0),
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: orientation == .landscape ? 1.6 : _maxTextScaleFactor,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: OverflowBar(
              spacing: 8,
              children: [
                TextButton(
                  style: theme.cancelButtonStyle ?? defaults.cancelButtonStyle,
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    widget.cancelText ??
                        (Theme.of(context).useMaterial3
                            ? cancelLabel
                            : cancelLabel.toUpperCase()),
                  ),
                ),
                TextButton(
                  style:
                      theme.confirmButtonStyle ?? defaults.confirmButtonStyle,
                  onPressed: _handleOk,
                  child: Text(
                    widget.confirmText ?? localizations.okButtonLabel,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget? _buildEntryModeButton(Color? color) {
    final localizations = MaterialLocalizations.of(context);
    return switch (_entryMode) {
      .calendar => IconButton(
        icon:
            widget.switchToInputEntryModeIcon ??
            Icon(
              Theme.of(context).useMaterial3 ? Icons.edit_outlined : Icons.edit,
            ),
        color: color,
        tooltip: localizations.inputDateModeButtonLabel,
        onPressed: _handleEntryModeToggle,
      ),
      .input => IconButton(
        icon:
            widget.switchToCalendarEntryModeIcon ??
            const Icon(Icons.calendar_today),
        color: color,
        tooltip: localizations.calendarModeButtonLabel,
        onPressed: _handleEntryModeToggle,
      ),
      .calendarOnly || .inputOnly => null,
    };
  }

  Widget? _buildCalendarSwitch(Color? headerColor, Orientation orientation) {
    if (!widget.showCalendarSwitch) return null;
    // The header may have any background, so use its foreground color where the
    // button is transparent, unless the app has its own style.
    final headerStyle = ButtonStyle(
      // The header is narrow in landscape.
      padding: orientation == .landscape
          ? const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8))
          : null,
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? null : headerColor,
      ),
      side: headerColor == null
          ? null
          : WidgetStatePropertyAll(
              BorderSide(color: headerColor.withValues(alpha: 0.6)),
            ),
    );
    final theme = SegmentedButtonTheme.of(context);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _maxSwitchTextScaleFactor,
      child: SegmentedButtonTheme(
        data: SegmentedButtonThemeData(
          style: theme.style?.merge(headerStyle) ?? headerStyle,
          selectedIcon: theme.selectedIcon,
        ),
        child: CalendarSystemSwitch(
          value: _calendarSystem,
          onChanged: _handleCalendarSystemChanged,
          languageSource: widget.calendarDelegate.languageSource,
        ),
      ),
    );
  }

  Widget _buildHeader(Orientation orientation) {
    final theme = Theme.of(context);
    final useMaterial3 = theme.useMaterial3;
    final pickerTheme = DatePickerTheme.of(context);
    final defaults = DatePickerTheme.defaults(context);
    final localizations = MaterialLocalizations.of(context);
    final isPortrait = orientation == .portrait;
    final foregroundColor =
        pickerTheme.headerForegroundColor ?? defaults.headerForegroundColor;

    final TextStyle? titleStyle;
    if (!useMaterial3) {
      titleStyle = isPortrait
          ? theme.textTheme.headlineMedium
          : theme.textTheme.headlineSmall;
    } else if (isPortrait) {
      titleStyle =
          pickerTheme.headerHeadlineStyle ?? defaults.headerHeadlineStyle;
    } else {
      // The default style is too large for the narrow header.
      titleStyle = _isInput
          ? theme.textTheme.headlineSmall
          : pickerTheme.headerHeadlineStyle ?? theme.textTheme.headlineSmall;
    }

    final textScaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: _maxHeaderTextScaleFactor);
    final selectedDate = _selectedDate;

    final help = Text(
      widget.helpText ??
          (useMaterial3
              ? localizations.datePickerHelpText
              : localizations.datePickerHelpText.toUpperCase()),
      style: (pickerTheme.headerHelpStyle ?? defaults.headerHelpStyle)
          ?.copyWith(color: foregroundColor),
      maxLines: 1,
      overflow: .ellipsis,
      textScaler: textScaler,
    );
    final titleText = selectedDate == null
        ? ''
        : _delegate.formatMediumDate(selectedDate, localizations);
    // Shrinks to fit, so that the day is never cut off.
    final title = FittedBox(
      fit: .scaleDown,
      alignment: isPortrait
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.topStart,
      child: Text(
        // The weekday has its own line in the narrow landscape header.
        isPortrait ? titleText : titleText.replaceFirst(', ', ',\n'),
        semanticsLabel: titleText,
        style: titleStyle?.copyWith(color: foregroundColor),
        textScaler: textScaler,
      ),
    );
    final entryModeButton = switch (_buildEntryModeButton(foregroundColor)) {
      null => null,
      final button => Semantics(container: true, child: button),
    };
    final calendarSwitch = _buildCalendarSwitch(foregroundColor, orientation);

    final Widget content;
    if (isPortrait) {
      content = Padding(
        padding: const EdgeInsetsDirectional.only(
          start: 24,
          end: 12,
          bottom: 12,
        ),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            Row(
              crossAxisAlignment: .start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: help,
                  ),
                ),
                if (calendarSwitch != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 8, top: 8),
                    child: calendarSwitch,
                  ),
              ],
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(child: title),
                ?entryModeButton,
              ],
            ),
          ],
        ),
      );
    } else {
      content = Column(
        crossAxisAlignment: .start,
        children: [
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: help,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: title,
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 8,
              end: 4,
              bottom: 6,
            ),
            child: Row(
              children: [
                // The header is too narrow for the switch in some languages.
                if (calendarSwitch != null)
                  Expanded(
                    child: FittedBox(
                      fit: .scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: calendarSwitch,
                    ),
                  ),
                ?entryModeButton,
              ],
            ),
          ),
        ],
      );
    }

    final textScale = textScaler.scale(_fontSizeToScale) / _fontSizeToScale;
    return Semantics(
      container: true,
      child: SizedBox(
        height: isPortrait
            ? _headerPortraitHeight * (textScale > 1.3 ? textScale - 0.2 : 1.0)
            : null,
        width: isPortrait ? null : _headerLandscapeWidth,
        child: Material(
          color:
              pickerTheme.headerBackgroundColor ??
              defaults.headerBackgroundColor,
          child: content,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final useMaterial3 = theme.useMaterial3;
    final dialogTheme = theme.dialogTheme;
    final pickerTheme = DatePickerTheme.of(context);
    final defaults = DatePickerTheme.defaults(context);
    final orientation = MediaQuery.orientationOf(context);

    final textScaleFactor =
        MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: _maxTextScaleFactor)
            .scale(_fontSizeToScale) /
        _fontSizeToScale;
    final dialogSize = _dialogSize(orientation, useMaterial3) * textScaleFactor;
    final inputHeight = useMaterial3
        ? _inputPortraitDialogSizeM3.height
        : _inputPortraitDialogSizeM2.height;

    return Dialog(
      backgroundColor: pickerTheme.backgroundColor ?? defaults.backgroundColor,
      elevation: useMaterial3
          ? pickerTheme.elevation ?? defaults.elevation!
          : pickerTheme.elevation ?? dialogTheme.elevation ?? 24,
      shadowColor: pickerTheme.shadowColor ?? defaults.shadowColor,
      surfaceTintColor:
          pickerTheme.surfaceTintColor ?? defaults.surfaceTintColor,
      shape: useMaterial3
          ? pickerTheme.shape ?? defaults.shape
          : pickerTheme.shape ?? dialogTheme.shape ?? defaults.shape,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      clipBehavior: .antiAlias,
      child: AnimatedContainer(
        width: dialogSize.width,
        height: dialogSize.height,
        duration: _dialogSizeAnimationDuration,
        curve: Curves.easeIn,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: _maxTextScaleFactor,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final picker = Expanded(
                child: _isInput ? _buildInput(orientation) : _buildCalendar(),
              );
              final header = _buildHeader(orientation);
              final actions = _buildActions(orientation);

              if (orientation == .landscape) {
                return Row(
                  mainAxisSize: .min,
                  crossAxisAlignment: .stretch,
                  children: [
                    header,
                    if (useMaterial3)
                      VerticalDivider(
                        width: 0,
                        color: pickerTheme.dividerColor,
                      ),
                    Flexible(
                      child: Column(
                        mainAxisSize: .min,
                        crossAxisAlignment: .stretch,
                        children: [picker, actions],
                      ),
                    ),
                  ],
                );
              }

              // If the dialog doesn't fit, hide the header in input mode, or
              // the picker in calendar mode.
              final fits =
                  constraints.maxHeight >=
                  math.min(dialogSize.height, inputHeight);
              return Column(
                mainAxisSize: .min,
                crossAxisAlignment: .stretch,
                children: [
                  if (fits || !_isInput) header,
                  if (useMaterial3)
                    Divider(height: 0, color: pickerTheme.dividerColor),
                  if (fits || _isInput) ...[picker, actions],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
