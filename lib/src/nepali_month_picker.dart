// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// @docImport 'material.dart';
/// @docImport 'nepali_month_picker_field.dart';
library;

import 'package:material_ui/material_ui.dart';
import 'package:nepali_utils/nepali_utils.dart';

import 'docked/docked_date_picker_defaults.dart';
import 'language_source.dart';
import 'nepali_calendar_delegate.dart';
import 'utils.dart';

const double _headerHeight = 52.0;
const double _rowHeight = 52.0;
const double _cellHeight = 36.0;
const int _columnCount = 3;
const int _rowCount = 4;
const double _maxTextScaleFactor = 3.0;
const double _fontSizeToScale = 14.0;

/// Shows the months of a Bikram Sambat year, to select one of them.
///
/// The user can change the year with the arrows, or select it from a list. This
/// only changes the months that are shown, and not the selected month.
///
/// ```dart
/// NepaliMonthPicker(
///   initialMonth: NepaliDateTime(2081, 4),
///   firstMonth: NepaliDateTime(2070),
///   lastMonth: NepaliDateTime(2090, 12),
///   onMonthChanged: (month) => print(month),
/// )
/// ```
///
/// Months are [NepaliDateTime]s on the first day of the month. Only the year and
/// the month of the given dates are used, so the whole months of [firstMonth]
/// and [lastMonth] can be selected.
///
/// The months are styled like the years of a date picker, with the year and the
/// today properties of the [DatePickerTheme].
///
/// See also:
///
///  * [showNepaliMonthPicker], which shows this in a dialog.
///  * [NepaliMonthPickerField], a field to pick a month.
class const NepaliMonthPicker({
  /// The earliest month that the user can select.
  required final NepaliDateTime firstMonth,

  /// The latest month that the user can select.
  required final NepaliDateTime lastMonth,

  /// Called when the user selects a month.
  required final ValueChanged<NepaliDateTime> onMonthChanged,

  /// The month that is selected at first.
  ///
  /// If this changes, it replaces the selected month. It must be between
  /// [firstMonth] and [lastMonth], and satisfy the [selectableMonthPredicate].
  final NepaliDateTime? initialMonth,

  /// The month to highlight as the current one.
  ///
  /// Defaults to the month of today, according to [useNepalTime].
  final NepaliDateTime? currentMonth,

  /// Decides which months can be selected.
  final bool Function(NepaliDateTime month)? selectableMonthPredicate,

  /// Whether "today" is the current date in Nepal instead of on the device.
  final bool useNepalTime = false,

  /// Where the language is read from.
  final LanguageSource languageSource = .app,
  super.key,
}) extends StatefulWidget {
  @override
  State<NepaliMonthPicker> createState() => _NepaliMonthPickerState();
}

class _NepaliMonthPickerState extends State<NepaliMonthPicker> {
  final FocusNode _yearButtonFocusNode = FocusNode(
    debugLabel: 'Month picker year',
  );

  late NepaliDateTime? _selectedMonth;
  late int _year;
  bool _showsYears = false;

  NepaliCalendarDelegate get _delegate => NepaliCalendarDelegate(
    useNepalTime: widget.useNepalTime,
    languageSource: widget.languageSource,
  );

  NepaliDateTime get _currentMonth =>
      monthOf(widget.currentMonth ?? _delegate.now())!;

  @override
  void initState() {
    super.initState();
    _selectInitialMonth();
  }

  @override
  void didUpdateWidget(NepaliMonthPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!isSameMonth(widget.initialMonth, oldWidget.initialMonth) &&
        !isSameMonth(widget.initialMonth, _selectedMonth)) {
      _selectInitialMonth();
    } else {
      _year = _clampYear(_year);
    }
  }

  @override
  void dispose() {
    _yearButtonFocusNode.dispose();
    super.dispose();
  }

  void _selectInitialMonth() {
    assert(
      !monthOf(widget.lastMonth)!.isBefore(monthOf(widget.firstMonth)!),
      'lastMonth ${widget.lastMonth} must be on or after '
      'firstMonth ${widget.firstMonth}.',
    );
    final month = monthOf(widget.initialMonth);
    assert(
      month == null || _isSelectable(month),
      'initialMonth $month must be between firstMonth ${widget.firstMonth} and '
      'lastMonth ${widget.lastMonth}, and satisfy the '
      'selectableMonthPredicate.',
    );
    _selectedMonth = month;
    _year = _clampYear((month ?? _currentMonth).year);
  }

  int _clampYear(int year) =>
      year.clamp(widget.firstMonth.year, widget.lastMonth.year);

  bool _isSelectable(NepaliDateTime month) {
    return !month.isBefore(monthOf(widget.firstMonth)!) &&
        !month.isAfter(monthOf(widget.lastMonth)!) &&
        (widget.selectableMonthPredicate?.call(month) ?? true);
  }

  void _handleMonthSelected(NepaliDateTime month) {
    setState(() => _selectedMonth = month);
    widget.onMonthChanged(month);
  }

  void _handleYearSelected(DateTime date) {
    // The focused year is about to be removed.
    _yearButtonFocusNode.requestFocus();
    setState(() {
      _year = date.year;
      _showsYears = false;
    });
  }

  Widget _buildHeader(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final defaults = DockedDatePickerDefaults(context);
    final yearText = _delegate.formatYear(_year, localizations);

    Widget arrow(IconData icon, int year) {
      final enabled =
          year >= widget.firstMonth.year && year <= widget.lastMonth.year;
      return IconButton(
        icon: Icon(icon),
        color:
            DatePickerTheme.of(context).subHeaderForegroundColor ??
            defaults.navigationButtonColor,
        tooltip: enabled ? _delegate.formatYear(year, localizations) : null,
        onPressed: enabled && !_showsYears
            ? () => setState(() => _year = year)
            : null,
      );
    }

    return SizedBox(
      height: _headerHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          mainAxisAlignment: .spaceBetween,
          children: [
            arrow(Icons.chevron_left, _year - 1),
            Flexible(
              child: MergeSemantics(
                child: Semantics(
                  expanded: _showsYears,
                  child: TextButton(
                    focusNode: _yearButtonFocusNode,
                    style: defaults.menuButtonStyle,
                    onPressed: () => setState(() => _showsYears = !_showsYears),
                    // The header has a fixed height, so shrink large text.
                    child: FittedBox(
                      fit: .scaleDown,
                      child: Row(
                        mainAxisSize: .min,
                        children: [
                          Text(
                            yearText,
                            semanticsLabel:
                                '${localizations.selectYearSemanticsLabel}, '
                                '$yearText',
                          ),
                          Icon(
                            _showsYears
                                ? Icons.arrow_drop_up
                                : Icons.arrow_drop_down,
                            size: DockedDatePickerDefaults.menuButtonIconSize,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            arrow(Icons.chevron_right, _year + 1),
          ],
        ),
      ),
    );
  }

  Widget _buildYears() {
    return YearPicker(
      calendarDelegate: _delegate,
      firstDate: monthOf(widget.firstMonth)!,
      lastDate: monthOf(widget.lastMonth)!,
      currentDate: _currentMonth,
      selectedDate: NepaliDateTime(_year),
      onChanged: _handleYearSelected,
    );
  }

  Widget _buildMonths(double cellHeight) {
    final currentMonth = _currentMonth;
    return Material(
      type: .transparency,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          children: [
            for (var row = 0; row < _rowCount; row++)
              Expanded(
                child: Row(
                  crossAxisAlignment: .stretch,
                  children: [
                    for (var column = 1; column <= _columnCount; column++)
                      Expanded(
                        child: _buildMonth(
                          NepaliDateTime(_year, row * _columnCount + column),
                          currentMonth,
                          cellHeight,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonth(
    NepaliDateTime month,
    NepaliDateTime currentMonth,
    double cellHeight,
  ) {
    return _MonthCell(
      key: ValueKey(month.month),
      label: _delegate.formatMonth(
        month.year,
        month.month,
        MaterialLocalizations.of(context),
      ),
      semanticsLabel: _delegate.formatMonthYear(
        month,
        MaterialLocalizations.of(context),
      ),
      height: cellHeight,
      isSelected: isSameMonth(month, _selectedMonth),
      isCurrent: isSameMonth(month, currentMonth),
      onTap: _isSelectable(month) ? () => _handleMonthSelected(month) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textScale =
        MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: _maxTextScaleFactor)
            .scale(_fontSizeToScale) /
        _fontSizeToScale;
    final scale = textScale < 1 ? 1.0 : textScale;

    return Column(
      mainAxisSize: .min,
      children: [
        _buildHeader(context),
        // Shrinks if there is not enough space.
        Flexible(
          child: SizedBox(
            height: _rowHeight * _rowCount * scale,
            child: _showsYears
                ? _buildYears()
                : _buildMonths(_cellHeight * scale),
          ),
        ),
      ],
    );
  }
}

/// A month, which looks like a year of a [YearPicker].
class const _MonthCell({
  required final String label,
  required final String semanticsLabel,
  required final double height,
  required final bool isSelected,
  required final bool isCurrent,

  /// Null if the month can't be selected.
  required final VoidCallback? onTap,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = DatePickerTheme.of(context);
    final defaults = DatePickerTheme.defaults(context);
    final states = {
      if (onTap == null) WidgetState.disabled,
      if (isSelected) WidgetState.selected,
    };

    T? resolve<T>(
      WidgetStateProperty<T?>? Function(DatePickerThemeData theme) property, [
      Set<WidgetState>? interactionStates,
    ]) {
      final allStates = {...states, ...?interactionStates};
      return property(theme)?.resolve(allStates) ??
          property(defaults)?.resolve(allStates);
    }

    final color = resolve(
      (theme) =>
          isCurrent ? theme.todayForegroundColor : theme.yearForegroundColor,
    );
    final background = resolve(
      (theme) =>
          isCurrent ? theme.todayBackgroundColor : theme.yearBackgroundColor,
    );
    final shape = resolve((theme) => theme.yearShape)!;
    // The default border has the color of the text.
    final border = isCurrent
        ? theme.todayBorder ?? defaults.todayBorder?.copyWith(color: color)
        : null;

    return InkWell(
      onTap: onTap,
      overlayColor: WidgetStateProperty.resolveWith(
        (states) => resolve((theme) => theme.yearOverlayColor, states),
      ),
      child: Center(
        child: Container(
          height: height,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: .center,
          decoration: ShapeDecoration(
            color: background,
            shape: shape.copyWith(side: border),
          ),
          child: Semantics(
            selected: isSelected,
            enabled: onTap != null,
            button: true,
            child: FittedBox(
              fit: .scaleDown,
              child: Text(
                label,
                semanticsLabel: semanticsLabel,
                maxLines: 1,
                style: (theme.yearStyle ?? defaults.yearStyle)?.apply(
                  color: color,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
