// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

/// @docImport 'docked_date_picker.dart';
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'docked_calendar_delegate.dart';
import 'docked_date_picker_defaults.dart';
import 'month_grid.dart';

/// Signature for a function that builds the header of a [DockedDatePicker].
///
/// The [details] describe what the picker is showing.
typedef DockedDatePickerHeaderBuilder = Widget Function(
  BuildContext context,
  DockedDatePickerHeaderDetails details,
);

/// Details for building a header in a [DockedDatePickerHeaderBuilder].
@immutable
class DockedDatePickerHeaderDetails {
  /// Creates the details of a header.
  const DockedDatePickerHeaderDetails({required this.selectedDate, required this.displayedMonth});

  /// The day that is selected in the calendar, but possibly not yet confirmed.
  final DateTime? selectedDate;

  /// The month that the calendar is showing.
  final DateTime displayedMonth;
}

enum _PanelMode { day, month, year }

/// The calendar of a [DockedDatePicker], without the date field.
///
/// Shows a month of days, with menus to change the month and the year. The
/// selected day is only picked when the user confirms it, unless
/// [requireConfirmation] is false.
///
/// This widget is rarely used directly. Consider using [DockedDatePicker], which
/// shows it next to a date field.
///
/// See also:
///
///  * [CalendarDatePicker], which reports the selected day immediately.
class DockedDatePickerPanel extends StatefulWidget {
  /// Creates the calendar of a docked date picker.
  ///
  /// The [firstDate] must be on or before the [lastDate], and the [initialDate],
  /// if not null, must be between them.
  const DockedDatePickerPanel({
    super.key,
    this.initialDate,
    required this.firstDate,
    required this.lastDate,
    this.currentDate,
    this.onChanged,
    required this.onConfirmed,
    this.onCanceled,
    this.selectableDayPredicate,
    this.calendarDelegate = const GregorianCalendarDelegate(),
    this.headerBuilder,
    this.requireConfirmation = true,
    this.cancelText,
    this.confirmText,
  });

  /// The day that is selected at first.
  ///
  /// If this changes, the new day is selected and its month is shown.
  final DateTime? initialDate;

  /// The earliest day that the user can select.
  final DateTime firstDate;

  /// The latest day that the user can select.
  final DateTime lastDate;

  /// The day to highlight as today.
  ///
  /// Defaults to the [CalendarDelegate.now] of the [calendarDelegate].
  final DateTime? currentDate;

  /// Called when the user selects a day, before it is confirmed.
  final ValueChanged<DateTime>? onChanged;

  /// Called with the selected day when the user taps the confirm button.
  ///
  /// If [requireConfirmation] is false, this is called when the user selects a
  /// day, after [onChanged].
  final ValueChanged<DateTime> onConfirmed;

  /// Called when the user taps the cancel button.
  ///
  /// The selection is reset to [initialDate] before this is called. There is no
  /// cancel button if [requireConfirmation] is false.
  final VoidCallback? onCanceled;

  /// Function to provide full control over which days can be selected.
  final SelectableDayPredicate? selectableDayPredicate;

  /// {@macro material_ui.calendar_date_picker.calendarDelegate}
  ///
  /// If this changes, the selected day and the displayed month are converted to
  /// the new calendar. See [DockedCalendarDelegate].
  final CalendarDelegate<DateTime> calendarDelegate;

  /// Builds a widget above the row with the month and year menus.
  ///
  /// If null, there is no header.
  final DockedDatePickerHeaderBuilder? headerBuilder;

  /// Whether the user has to confirm the selected day.
  ///
  /// If false, there are no cancel and confirm buttons, and selecting a day
  /// calls [onConfirmed] immediately.
  ///
  /// Defaults to true.
  final bool requireConfirmation;

  /// The label of the cancel button.
  ///
  /// Defaults to [MaterialLocalizations.cancelButtonLabel].
  final String? cancelText;

  /// The label of the confirm button.
  ///
  /// Defaults to [MaterialLocalizations.okButtonLabel].
  final String? confirmText;

  @override
  State<DockedDatePickerPanel> createState() => _DockedDatePickerPanelState();
}

class _DockedDatePickerPanelState extends State<DockedDatePickerPanel> {
  final FocusNode _monthButtonFocusNode = FocusNode(debugLabel: 'Docked date picker month');
  final FocusNode _yearButtonFocusNode = FocusNode(debugLabel: 'Docked date picker year');

  // Replaced when the grid can't be updated in place.
  GlobalKey<DockedMonthPickerState> _gridKey = GlobalKey<DockedMonthPickerState>();

  _PanelMode _mode = _PanelMode.day;
  late DateTime _firstDate;
  late DateTime _lastDate;
  late DateTime _currentDate;
  late DateTime _displayedMonth;
  DateTime? _selectedDate;

  // The day that decided the displayed month when the calendar last changed.
  DateTime? _monthAnchor;

  CalendarDelegate<DateTime> get _delegate => widget.calendarDelegate;

  @override
  void initState() {
    super.initState();
    _updateLimits();
    _selectInitialDate();
  }

  @override
  void didUpdateWidget(DockedDatePickerPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final (DateTime, DateTime, DateTime) oldDates = _gridDates;

    if (widget.calendarDelegate != oldWidget.calendarDelegate) {
      assert(
        widget.calendarDelegate.runtimeType == oldWidget.calendarDelegate.runtimeType ||
            (supportsConversion(widget.calendarDelegate) &&
                supportsConversion(oldWidget.calendarDelegate)),
        'To change the calendarDelegate of a docked date picker, both delegates must implement '
        'DockedCalendarDelegate.',
      );
      final DateTime anchor = _displayedMonthAnchor(oldWidget.calendarDelegate);
      _updateLimits();
      _selectedDate = _selectedDate == null ? null : convertDate(_delegate, _selectedDate!);
      _monthAnchor = convertDate(_delegate, anchor);
      _displayedMonth = _monthOf(_monthAnchor!);
    } else {
      _updateLimits();
    }

    if (!isSameInstant(widget.initialDate, oldWidget.initialDate)) {
      _selectInitialDate();
    } else {
      if (_selectedDate case final DateTime date when !_isInRange(date)) {
        _selectedDate = null;
      }
      _displayedMonth = _monthOf(_displayedMonth);
    }

    // The grid only reads the limits and the displayed month when it is created.
    // Don't replace it needlessly, because that stops its page transition.
    final (DateTime first, DateTime last, DateTime month) = _gridDates;
    if (!isSameDate(first, oldDates.$1) ||
        !isSameDate(last, oldDates.$2) ||
        !isSameDate(month, oldDates.$3)) {
      _resetGrid();
    }
  }

  @override
  void dispose() {
    _monthButtonFocusNode.dispose();
    _yearButtonFocusNode.dispose();
    super.dispose();
  }

  (DateTime, DateTime, DateTime) get _gridDates => (_firstDate, _lastDate, _displayedMonth);

  void _resetGrid() {
    _gridKey = GlobalKey<DockedMonthPickerState>();
  }

  void _updateLimits() {
    _firstDate = convertDate(_delegate, widget.firstDate);
    _lastDate = convertDate(_delegate, widget.lastDate);
    _currentDate = convertDate(_delegate, widget.currentDate ?? _delegate.now());
    assert(
      !_lastDate.isBefore(_firstDate),
      'lastDate $_lastDate must be on or after firstDate $_firstDate.',
    );
  }

  void _selectInitialDate() {
    _monthAnchor = null;
    _selectedDate = widget.initialDate == null ? null : convertDate(_delegate, widget.initialDate!);
    assert(
      _selectedDate == null || _isInRange(_selectedDate!),
      'initialDate $_selectedDate must be between firstDate $_firstDate and lastDate $_lastDate.',
    );
    _displayedMonth = _monthOf(_selectedDate ?? _currentDate);
  }

  /// A day of the displayed month that decides which month to show after
  /// changing to another calendar.
  ///
  /// This is a day that the user can see if possible. Otherwise it is in the
  /// middle of the month, or the day used by the previous change, so that
  /// changing back shows the same month again.
  DateTime _displayedMonthAnchor(CalendarDelegate<DateTime> delegate) {
    for (final date in <DateTime?>[_monthAnchor, _selectedDate, _currentDate]) {
      if (date != null && delegate.isSameMonth(date, _displayedMonth)) {
        return date;
      }
    }
    return delegate.getDay(_displayedMonth.year, _displayedMonth.month, 15);
  }

  bool _isInRange(DateTime date) => !date.isBefore(_firstDate) && !date.isAfter(_lastDate);

  bool _isSelectable(DateTime date) {
    return _isInRange(date) && (widget.selectableDayPredicate?.call(date) ?? true);
  }

  /// The month of [date], or the closest one in range.
  DateTime _monthOf(DateTime date) {
    final DateTime inRange = date.isBefore(_firstDate)
        ? _firstDate
        : date.isAfter(_lastDate)
        ? _lastDate
        : date;
    return _delegate.getMonth(inRange.year, inRange.month);
  }

  bool _isMonthInRange(int year, int month) {
    final int index = _monthIndex(year, month);
    return index >= _monthIndex(_firstDate.year, _firstDate.month) &&
        index <= _monthIndex(_lastDate.year, _lastDate.month);
  }

  static int _monthIndex(int year, int month) => year * DateTime.monthsPerYear + month;

  /// The month to show for the given year, keeping the displayed month if it is
  /// in range.
  DateTime _monthInYear(int year) {
    final int month = _displayedMonth.month;
    if (_isMonthInRange(year, month)) {
      return _delegate.getMonth(year, month);
    }
    final DateTime limit = year <= _firstDate.year ? _firstDate : _lastDate;
    return _delegate.getMonth(limit.year, limit.month);
  }

  void _handleDayChanged(DateTime date) {
    setState(() {
      _selectedDate = date;
      _monthAnchor = null;
    });
    widget.onChanged?.call(date);
    if (!widget.requireConfirmation) {
      widget.onConfirmed(date);
    }
  }

  void _handleDisplayedMonthChanged(DateTime month) {
    setState(() {
      _displayedMonth = month;
    });
  }

  void _toggleMode(_PanelMode mode) {
    setState(() {
      _mode = _mode == mode ? _PanelMode.day : mode;
    });
  }

  void _handleListItemSelected(DateTime month) {
    // The focused list item is about to be removed.
    (_mode == _PanelMode.month ? _monthButtonFocusNode : _yearButtonFocusNode).requestFocus();
    setState(() {
      _displayedMonth = month;
      _mode = _PanelMode.day;
    });
  }

  void _handleCancel() {
    setState(() {
      _mode = _PanelMode.day;
      _selectInitialDate();
      _resetGrid();
    });
    widget.onCanceled?.call();
  }

  Widget _buildNavigation(BuildContext context, DockedDatePickerDefaults defaults) {
    final MaterialLocalizations localizations = MaterialLocalizations.of(context);
    final int year = _displayedMonth.year;
    final int month = _displayedMonth.month;
    final showsDays = _mode == _PanelMode.day;
    final bool hasPreviousMonth = _delegate.monthDelta(_firstDate, _displayedMonth) > 0;
    final bool hasNextMonth = _delegate.monthDelta(_displayedMonth, _lastDate) > 0;
    final Color color =
        DatePickerTheme.of(context).subHeaderForegroundColor ?? defaults.navigationButtonColor;

    Widget arrow({
      required IconData icon,
      required String label,
      required bool enabled,
      required VoidCallback onPressed,
    }) {
      return IconButton(
        icon: Icon(icon, semanticLabel: enabled ? null : label),
        color: color,
        tooltip: enabled ? label : null,
        onPressed: enabled && showsDays ? onPressed : null,
      );
    }

    Widget yearArrow(IconData icon, int targetYear) {
      final bool enabled = targetYear >= _firstDate.year && targetYear <= _lastDate.year;
      return arrow(
        icon: icon,
        // An unsupported year can't be formatted.
        label: _delegate.formatYear(enabled ? targetYear : year, localizations),
        enabled: enabled,
        onPressed: () => _gridKey.currentState!.showMonth(_monthInYear(targetYear), jump: true),
      );
    }

    Widget menuButton(_PanelMode mode, FocusNode focusNode, String label, String semanticsLabel) {
      return Flexible(
        child: _MenuButton(
          focusNode: focusNode,
          label: label,
          semanticsLabel: semanticsLabel,
          expanded: _mode == mode,
          style: defaults.menuButtonStyle,
          onPressed: showsDays || _mode == mode ? () => _toggleMode(mode) : null,
        ),
      );
    }

    return SizedBox(
      height: DockedDatePickerDefaults.headerHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Row(
                children: <Widget>[
                  arrow(
                    icon: Icons.chevron_left,
                    label: localizations.previousMonthTooltip,
                    enabled: hasPreviousMonth,
                    onPressed: () => _gridKey.currentState!.showPreviousMonth(),
                  ),
                  menuButton(
                    _PanelMode.month,
                    _monthButtonFocusNode,
                    formatMonthName(context, _delegate, year, month, abbreviated: true),
                    formatMonthName(context, _delegate, year, month),
                  ),
                  arrow(
                    icon: Icons.chevron_right,
                    label: localizations.nextMonthTooltip,
                    enabled: hasNextMonth,
                    onPressed: () => _gridKey.currentState!.showNextMonth(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  yearArrow(Icons.chevron_left, year - 1),
                  menuButton(
                    _PanelMode.year,
                    _yearButtonFocusNode,
                    _delegate.formatYear(year, localizations),
                    '${localizations.selectYearSemanticsLabel}, '
                    '${_delegate.formatYear(year, localizations)}',
                  ),
                  yearArrow(Icons.chevron_right, year + 1),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, DockedDatePickerDefaults defaults) {
    final MaterialLocalizations localizations = MaterialLocalizations.of(context);
    switch (_mode) {
      case _PanelMode.day:
        return DockedMonthPicker(
          key: _gridKey,
          showSubHeader: false,
          outsideDayStyle: defaults.outsideDayStyle,
          initialMonth: _displayedMonth,
          currentDate: _currentDate,
          firstDate: _firstDate,
          lastDate: _lastDate,
          selectedDate: _selectedDate,
          onChanged: _handleDayChanged,
          onDisplayedMonthChanged: _handleDisplayedMonthChanged,
          selectableDayPredicate: _isSelectable,
          calendarDelegate: _delegate,
        );
      case _PanelMode.month:
        final int year = _displayedMonth.year;
        return _MenuList(
          key: const ValueKey<_PanelMode>(_PanelMode.month),
          itemCount: DateTime.monthsPerYear,
          selectedIndex: _displayedMonth.month - 1,
          labelBuilder: (int index) => formatMonthName(context, _delegate, year, index + 1),
          isEnabled: (int index) => _isMonthInRange(year, index + 1),
          onSelected: (int index) => _handleListItemSelected(_delegate.getMonth(year, index + 1)),
          defaults: defaults,
        );
      case _PanelMode.year:
        final int firstYear = _firstDate.year;
        return _MenuList(
          key: const ValueKey<_PanelMode>(_PanelMode.year),
          itemCount: _lastDate.year - firstYear + 1,
          selectedIndex: _displayedMonth.year - firstYear,
          labelBuilder: (int index) => _delegate.formatYear(firstYear + index, localizations),
          isEnabled: (int index) => true,
          onSelected: (int index) => _handleListItemSelected(_monthInYear(firstYear + index)),
          defaults: defaults,
        );
    }
  }

  Widget _buildActions(BuildContext context) {
    final MaterialLocalizations localizations = MaterialLocalizations.of(context);
    final DatePickerThemeData theme = DatePickerTheme.of(context);
    final DatePickerThemeData defaults = DatePickerTheme.defaults(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: DockedDatePickerDefaults.actionsHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          heightFactor: 1.0,
          child: OverflowBar(
            spacing: 8.0,
            overflowAlignment: OverflowBarAlignment.end,
            children: <Widget>[
              TextButton(
                style: theme.cancelButtonStyle ?? defaults.cancelButtonStyle,
                onPressed: _handleCancel,
                child: Text(widget.cancelText ?? localizations.cancelButtonLabel),
              ),
              TextButton(
                style: theme.confirmButtonStyle ?? defaults.confirmButtonStyle,
                onPressed: _selectedDate == null ? null : () => widget.onConfirmed(_selectedDate!),
                child: Text(widget.confirmText ?? localizations.okButtonLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasMaterialLocalizations(context));
    assert(debugCheckHasDirectionality(context));
    final DatePickerThemeData theme = DatePickerTheme.of(context);
    final defaults = DockedDatePickerDefaults(context);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: MaterialLocalizations.of(context).datePickerHelpText,
      child: Material(
        color: theme.backgroundColor ?? defaults.backgroundColor,
        elevation: theme.elevation ?? defaults.elevation,
        shadowColor: theme.shadowColor ?? defaults.shadowColor,
        surfaceTintColor: theme.surfaceTintColor ?? Colors.transparent,
        shape: theme.shape ?? defaults.shape,
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: DockedDatePickerDefaults.width,
          // Don't attach to the scroll controller of the page around the picker.
          child: PrimaryScrollController.none(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ?widget.headerBuilder?.call(
                    context,
                    DockedDatePickerHeaderDetails(
                      selectedDate: _selectedDate,
                      displayedMonth: _displayedMonth,
                    ),
                  ),
                  _buildNavigation(context, defaults),
                  SizedBox(
                    height: dockedMonthPickerHeight(context),
                    child: _buildBody(context, defaults),
                  ),
                  if (widget.requireConfirmation)
                    _buildActions(context)
                  else
                    const SizedBox(height: DockedDatePickerDefaults.bottomPadding),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A button that shows the current month or year and opens the list of them.
class _MenuButton extends StatelessWidget {
  const _MenuButton({
    required this.focusNode,
    required this.label,
    required this.semanticsLabel,
    required this.expanded,
    required this.style,
    required this.onPressed,
  });

  final FocusNode focusNode;
  final String label;
  final String semanticsLabel;
  final bool expanded;
  final ButtonStyle style;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        expanded: expanded,
        child: TextButton(
          focusNode: focusNode,
          style: style,
          onPressed: onPressed,
          // The row has a fixed width, so shrink very large text to fit.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(label, semanticsLabel: semanticsLabel, maxLines: 1),
                Icon(
                  expanded ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                  size: DockedDatePickerDefaults.menuButtonIconSize,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The list of months or years.
class _MenuList extends StatefulWidget {
  const _MenuList({
    super.key,
    required this.itemCount,
    required this.selectedIndex,
    required this.labelBuilder,
    required this.isEnabled,
    required this.onSelected,
    required this.defaults,
  });

  final int itemCount;
  final int selectedIndex;
  final String Function(int index) labelBuilder;
  final bool Function(int index) isEnabled;
  final ValueChanged<int> onSelected;
  final DockedDatePickerDefaults defaults;

  @override
  State<_MenuList> createState() => _MenuListState();
}

class _MenuListState extends State<_MenuList> {
  ScrollController? _controller;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DockedDatePickerDefaults defaults = widget.defaults;
    final double fontSize = defaults.listItemTextStyle?.fontSize ?? 16.0;
    final double itemExtent = math.max(
      DockedDatePickerDefaults.listItemHeight,
      MediaQuery.textScalerOf(context).scale(fontSize) * 1.5 + 16.0,
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double viewport = constraints.maxHeight;
        final double maxOffset = math.max(0.0, widget.itemCount * itemExtent - viewport);
        // Start with the selected item in the center.
        _controller ??= ScrollController(
          initialScrollOffset: ((widget.selectedIndex + 0.5) * itemExtent - viewport / 2).clamp(
            0.0,
            maxOffset,
          ),
        );
        // The ink of the items must not paint outside of the list.
        return Material(
          type: MaterialType.transparency,
          clipBehavior: Clip.hardEdge,
          child: ListView.builder(
            controller: _controller,
            padding: EdgeInsets.zero,
            itemExtent: itemExtent,
            itemCount: widget.itemCount,
            itemBuilder: (BuildContext context, int index) {
              final selected = index == widget.selectedIndex;
              return ListTile(
                autofocus: selected,
                selected: selected,
                enabled: widget.isEnabled(index),
                selectedColor: defaults.listItemColor,
                selectedTileColor: defaults.selectedListItemBackgroundColor,
                textColor: defaults.listItemColor,
                titleTextStyle: defaults.listItemTextStyle,
                minTileHeight: itemExtent,
                minVerticalPadding: 0.0,
                visualDensity: VisualDensity.standard,
                leading: SizedBox.square(
                  dimension: DockedDatePickerDefaults.listItemIconSize,
                  child: selected
                      ? const Icon(Icons.check, size: DockedDatePickerDefaults.listItemIconSize)
                      : null,
                ),
                title: Text(
                  widget.labelBuilder(index),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => widget.onSelected(index),
              );
            },
          ),
        );
      },
    );
  }
}
