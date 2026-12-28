// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'docked_calendar_delegate.dart';
import 'docked_date_field.dart';
import 'docked_date_picker_panel.dart';

// The space between the field and the panel.
const double _panelGap = 4.0;

// The minimum space between the panel and the edges of the overlay.
const double _screenMargin = 8.0;

// The width reserved in the field for the calendar button.
const double _calendarButtonExtent = 52.0;

/// A Material Design docked date picker.
///
/// Shows a date field. When the user taps the field or its calendar button, a
/// calendar opens next to it. The user can type a date in the field, or select
/// one in the calendar and confirm it.
///
/// A selected day is pending until the user taps the confirm button. The cancel
/// button, the escape key, the back button, and a tap outside of the picker all
/// close the calendar and discard the pending day.
///
/// The calendar follows the field while the user types, and shows the last valid
/// date that was typed. A typed date is used when the user submits the field or
/// taps the confirm button, or when an enclosing [Form] is saved. Closing the
/// calendar in another way keeps the typed text. As with
/// [InputDatePickerFormField], an invalid date shows an error when the [Form] is
/// validated.
///
/// The colors, shapes and text styles can be changed with a [DatePickerTheme].
///
/// {@tool snippet}
///
/// This example shows a docked date picker for the Gregorian calendar.
///
/// ```dart
/// DockedDatePicker(
///   initialDate: DateTime(2026, 8, 17),
///   firstDate: DateTime(2020),
///   lastDate: DateTime(2030, 12, 31),
///   onDateChanged: (DateTime date) {
///     debugPrint('Selected $date');
///   },
/// )
/// ```
/// {@end-tool}
///
/// See also:
///
///  * [showDatePicker], which shows a date picker in a dialog.
///  * [DockedDatePickerPanel], the calendar without the field.
///  * [InputDatePickerFormField], the field without the calendar.
///  * <https://m3.material.io/components/date-pickers>
class DockedDatePicker extends StatefulWidget {
  /// Creates a docked date picker.
  ///
  /// The [firstDate] must be on or before the [lastDate]. The [initialDate], if
  /// not null, must be between them and satisfy the [selectableDayPredicate].
  const DockedDatePicker({
    super.key,
    this.initialDate,
    required this.firstDate,
    required this.lastDate,
    this.currentDate,
    this.onDateChanged,
    this.onDateSaved,
    this.selectableDayPredicate,
    this.calendarDelegate = const GregorianCalendarDelegate(),
    this.headerBuilder,
    this.cancelText,
    this.confirmText,
    this.errorFormatText,
    this.errorInvalidText,
    this.fieldHintText,
    this.fieldLabelText,
    this.acceptEmptyDate = false,
    this.focusNode,
  });

  /// The date shown at first.
  ///
  /// If this changes, the picker shows the new date.
  final DateTime? initialDate;

  /// The earliest date that the user can pick.
  final DateTime firstDate;

  /// The latest date that the user can pick.
  final DateTime lastDate;

  /// The date to highlight as today.
  ///
  /// Defaults to the [CalendarDelegate.now] of the [calendarDelegate].
  final DateTime? currentDate;

  /// Called when the user confirms a day in the calendar, or submits a valid
  /// date in the field.
  ///
  /// The date belongs to the calendar of the [calendarDelegate].
  final ValueChanged<DateTime>? onDateChanged;

  /// Called with the date in the field when an enclosing [Form] is saved.
  ///
  /// This is not called if the field doesn't contain a valid date.
  final ValueChanged<DateTime>? onDateSaved;

  /// Function to provide full control over which dates can be picked.
  final SelectableDayPredicate? selectableDayPredicate;

  /// {@macro material_ui.calendar_date_picker.calendarDelegate}
  ///
  /// This can change while the calendar is open, for example from a button in the
  /// header. The picked date, the pending day and the displayed month are then
  /// converted to the new calendar. Text that was typed but not submitted is
  /// discarded. Both delegates must implement [DockedCalendarDelegate], or be a
  /// [GregorianCalendarDelegate].
  final CalendarDelegate<DateTime> calendarDelegate;

  /// Builds a widget at the top of the calendar, above the month and year menus.
  ///
  /// If null, there is no header.
  ///
  /// The header must not open another overlay, such as a menu, because a tap in
  /// it counts as a tap outside of the picker.
  final DockedDatePickerHeaderBuilder? headerBuilder;

  /// The label of the cancel button.
  ///
  /// Defaults to [MaterialLocalizations.cancelButtonLabel].
  final String? cancelText;

  /// The label of the confirm button.
  ///
  /// Defaults to [MaterialLocalizations.okButtonLabel].
  final String? confirmText;

  /// The error text shown if the text in the field is not a date.
  final String? errorFormatText;

  /// The error text shown if the date in the field can't be picked.
  final String? errorInvalidText;

  /// The hint text of the field.
  ///
  /// Defaults to the date format, such as 'mm/dd/yyyy'.
  final String? fieldHintText;

  /// The label text of the field.
  ///
  /// Defaults to [MaterialLocalizations.dateInputLabel].
  final String? fieldLabelText;

  /// Whether an empty field is valid.
  ///
  /// Defaults to false.
  final bool acceptEmptyDate;

  /// The focus node of the field.
  final FocusNode? focusNode;

  @override
  State<DockedDatePicker> createState() => _DockedDatePickerState();
}

class _DockedDatePickerState extends State<DockedDatePicker> with WidgetsBindingObserver {
  final OverlayPortalController _controller = OverlayPortalController();
  final FocusNode _panelFocusNode = FocusNode(
    debugLabel: 'Docked date picker panel',
    canRequestFocus: false,
    skipTraversal: true,
  );
  final FocusNode _buttonFocusNode = FocusNode(debugLabel: 'Docked date picker button');
  FocusNode? _internalFocusNode;

  // Replaced to show the date again when the field can't be updated in place.
  Key _fieldKey = UniqueKey();
  DateTime? _date;

  // The valid date that was typed in the field but not submitted.
  DateTime? _typedDate;

  // The day selected in the calendar, which follows the typed date.
  DateTime? _pendingDate;

  PointerDownEvent? _fieldPointerDown;

  FocusNode get _focusNode => widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  bool get _isOpen => _controller.isShowing;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _date = _convert(widget.initialDate);
    _pendingDate = _date;
  }

  @override
  void didUpdateWidget(DockedDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != null) {
      _internalFocusNode?.dispose();
      _internalFocusNode = null;
    }
    final DateTime? oldDate = _date;
    if (!isSameInstant(widget.initialDate, oldWidget.initialDate)) {
      _date = _convert(widget.initialDate);
    } else if (widget.calendarDelegate != oldWidget.calendarDelegate) {
      _date = _convert(_date);
    }
    if (!isSameInstant(_date, oldDate)) {
      _typedDate = null;
      _pendingDate = _date;
    } else {
      _typedDate = _convertInRange(_typedDate);
      _pendingDate = _convertInRange(_pendingDate);
    }
    // DockedDateField compares its dates with operator==, which can't
    // tell the same day in two calendars apart.
    if (oldWidget.calendarDelegate.runtimeType != widget.calendarDelegate.runtimeType ||
        (isSameInstant(_date, oldDate) && !isSameDate(_date, oldDate))) {
      _resetField();
    }
  }

  @override
  void didChangeMetrics() {
    // The space for the panel depends on the view insets, such as the keyboard.
    if (_isOpen) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _panelFocusNode.dispose();
    _buttonFocusNode.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  DateTime? _convert(DateTime? date) {
    return date == null ? null : convertDate(widget.calendarDelegate, date);
  }

  /// Converts [date] to the current calendar, or returns null if it can't be
  /// picked anymore because the limits have changed.
  DateTime? _convertInRange(DateTime? date) {
    final DateTime? converted = _convert(date);
    if (converted == null ||
        converted.isBefore(_convert(widget.firstDate)!) ||
        converted.isAfter(_convert(widget.lastDate)!)) {
      return null;
    }
    return converted;
  }

  void _resetField() {
    _fieldKey = UniqueKey();
    _typedDate = null;
    if (!_focusNode.hasFocus) {
      return;
    }
    // The new field must gain the focus to connect to the keyboard.
    _focusNode.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      if (mounted) {
        _focusNode.requestFocus();
      }
    }, debugLabel: 'DockedDatePicker.resetField');
  }

  void _open() {
    if (!_isOpen) {
      setState(_controller.show);
    }
  }

  void _close() {
    if (!_isOpen) {
      return;
    }
    if (_panelFocusNode.hasFocus) {
      // Focus the button and not the field, which would open the keyboard.
      _buttonFocusNode.requestFocus();
    }
    setState(() {
      _controller.hide();
      // Discard a day that was only selected in the calendar.
      _pendingDate = _typedDate ?? _date;
    });
  }

  void _handleButtonPressed() {
    if (_isOpen) {
      _close();
      return;
    }
    if (!_focusNode.hasFocus) {
      // Tapping a button doesn't focus it, but the escape key needs a focus.
      _buttonFocusNode.requestFocus();
    }
    _open();
  }

  void _handleTyped(DateTime? date) {
    setState(() {
      _typedDate = date;
      // Keep the last valid date in the calendar while the text is incomplete.
      _pendingDate = date ?? _pendingDate;
    });
  }

  void _handleDaySelected(DateTime date) {
    setState(() {
      _pendingDate = date;
    });
  }

  void _handleConfirmed(DateTime date) {
    setState(() {
      _date = date;
      _pendingDate = date;
      // Also replaces typed text if the date is still the same.
      _resetField();
    });
    _close();
    widget.onDateChanged?.call(date);
  }

  void _handleSubmitted(DateTime date) {
    setState(() {
      _date = date;
      _typedDate = null;
      _pendingDate = date;
    });
    _close();
    widget.onDateChanged?.call(date);
  }

  void _handleSaved(DateTime date) {
    setState(() {
      if (!isSameInstant(date, _date)) {
        _pendingDate = date;
      }
      _date = date;
      _typedDate = null;
    });
    widget.onDateSaved?.call(date);
  }

  // The text field handles taps itself and has no callback for them here, so
  // detect a tap without competing in the gesture arena.
  void _handleFieldPointerDown(PointerDownEvent event) {
    _fieldPointerDown = event.buttons == kPrimaryButton ? event : null;
  }

  void _handleFieldPointerUp(PointerUpEvent event) {
    final PointerDownEvent? down = _fieldPointerDown;
    _fieldPointerDown = null;
    if (down != null &&
        down.pointer == event.pointer &&
        (event.position - down.position).distance <= computeHitSlop(event.kind, null) &&
        event.timeStamp - down.timeStamp < kLongPressTimeout) {
      _open();
    }
  }

  Widget _buildField(BuildContext context) {
    final metrics = _FieldMetrics.of(context);
    final MaterialLocalizations localizations = MaterialLocalizations.of(context);

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        FocusTraversalOrder(
          order: const NumericFocusOrder(0),
          child: Listener(
            onPointerDown: _handleFieldPointerDown,
            onPointerUp: _handleFieldPointerUp,
            child: InputDecorationTheme(
              data: InputDecorationTheme.of(context)
                  .copyWith(contentPadding: metrics.contentPadding),
              child: DockedDateField(
                key: _fieldKey,
                focusNode: _focusNode,
                calendarDelegate: widget.calendarDelegate,
                initialDate: _date,
                firstDate: _convert(widget.firstDate)!,
                lastDate: _convert(widget.lastDate)!,
                selectableDayPredicate: widget.selectableDayPredicate,
                onDateTyped: _handleTyped,
                onDateSubmitted: _handleSubmitted,
                onDateSaved: _handleSaved,
                errorFormatText: widget.errorFormatText,
                errorInvalidText: widget.errorInvalidText,
                fieldHintText: widget.fieldHintText,
                fieldLabelText: widget.fieldLabelText,
                acceptEmptyDate: widget.acceptEmptyDate,
              ),
            ),
          ),
        ),
        PositionedDirectional(
          // The button can be taller than a dense field.
          top: math.min(0.0, (metrics.height - kMinInteractiveDimension) / 2.0),
          end: 0.0,
          width: _calendarButtonExtent,
          height: math.max(kMinInteractiveDimension, metrics.height),
          child: FocusTraversalOrder(
            order: const NumericFocusOrder(1),
            child: TextFieldTapRegion(
              child: Center(
                child: MergeSemantics(
                  child: Semantics(
                    expanded: _isOpen,
                    child: IconButton(
                      focusNode: _buttonFocusNode,
                      icon: const Icon(Icons.calendar_today_outlined),
                      tooltip: localizations.calendarModeButtonLabel,
                      onPressed: _handleButtonPressed,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPanel(BuildContext context, OverlayChildLayoutInfo info) {
    // The media query of this context can lack the insets that a Scaffold has
    // already handled, but the panel can extend outside of that Scaffold.
    final MediaQueryData? mediaQuery = Overlay.of(this.context).context
        .getInheritedWidgetOfExactType<MediaQuery>()
        ?.data;
    final EdgeInsets padding = mediaQuery?.viewPadding ?? EdgeInsets.zero;
    final EdgeInsets insets = mediaQuery?.viewInsets ?? EdgeInsets.zero;

    return CustomSingleChildLayout(
      delegate: _PanelLayoutDelegate(
        fieldRect: MatrixUtils.transformRect(
          info.childPaintTransform,
          Offset.zero & info.childSize,
        ),
        padding: EdgeInsets.fromLTRB(
          math.max(padding.left, insets.left) + _screenMargin,
          math.max(padding.top, insets.top) + _screenMargin,
          math.max(padding.right, insets.right) + _screenMargin,
          math.max(padding.bottom, insets.bottom) + _screenMargin,
        ),
        textDirection: Directionality.of(this.context),
      ),
      child: FocusTraversalOrder(
        order: const NumericFocusOrder(2),
        child: FocusTraversalGroup(
          child: Focus(
            focusNode: _panelFocusNode,
            child: TapRegion(
              groupId: this,
              onTapOutside: (PointerDownEvent _) => _close(),
              // Keep the focus in the field when the user taps in the panel.
              child: TextFieldTapRegion(
                child: DockedDatePickerPanel(
                  calendarDelegate: widget.calendarDelegate,
                  initialDate: _pendingDate,
                  firstDate: widget.firstDate,
                  lastDate: widget.lastDate,
                  currentDate: widget.currentDate,
                  selectableDayPredicate: widget.selectableDayPredicate,
                  headerBuilder: widget.headerBuilder,
                  cancelText: widget.cancelText,
                  confirmText: widget.confirmText,
                  onChanged: _handleDaySelected,
                  onConfirmed: _handleConfirmed,
                  onCanceled: _close,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(debugCheckHasMaterial(context));
    assert(debugCheckHasMaterialLocalizations(context));
    assert(debugCheckHasOverlay(context));
    return PopScope<Object?>(
      canPop: !_isOpen,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) {
          _close();
        }
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          // A disabled action would still hide the one of a dialog around the picker.
          if (_isOpen) DismissIntent: _CloseAction(_close),
        },
        child: FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: OverlayPortal.overlayChildLayoutBuilder(
            controller: _controller,
            overlayChildBuilder: _buildPanel,
            child: TapRegion(groupId: this, child: _buildField(context)),
          ),
        ),
      ),
    );
  }
}

/// Closes the panel, for example with the escape key.
class _CloseAction extends DismissAction {
  _CloseAction(this.close);

  final VoidCallback close;

  @override
  void invoke(DismissIntent intent) => close();
}

/// The size of the text field, needed to place the calendar button in it.
@immutable
class _FieldMetrics {
  const _FieldMetrics({required this.contentPadding, required this.height});

  factory _FieldMetrics.of(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final InputDecorationThemeData inputTheme = InputDecorationTheme.of(context)
        .merge(theme.datePickerTheme.inputDecorationTheme);
    final bool isOutline =
        (theme.datePickerTheme.inputDecorationTheme?.border ?? inputTheme.border)?.isOutline ??
        theme.useMaterial3;
    final bool isFloating = !isOutline && !inputTheme.isCollapsed;

    // The default padding of InputDecorator.
    final m2 = theme.useMaterial3 ? 0.0 : 4.0;
    final dense = inputTheme.isDense ? 4.0 : 0.0;
    final EdgeInsetsGeometry defaultPadding;
    if (inputTheme.isCollapsed) {
      defaultPadding = EdgeInsets.zero;
    } else if (isOutline) {
      defaultPadding = EdgeInsets.fromLTRB(12.0, 20.0 + m2 - dense, 12.0, 12.0 + m2 - dense);
    } else {
      defaultPadding = EdgeInsets.symmetric(
        horizontal: inputTheme.filled ? 12.0 : 0.0,
        vertical: 8.0 + m2 - dense,
      );
    }

    final EdgeInsets padding = (inputTheme.contentPadding ?? defaultPadding).resolve(
      Directionality.of(context),
    );
    final isLtr = Directionality.of(context) == TextDirection.ltr;
    final TextStyle textStyle = theme.useMaterial3
        ? theme.textTheme.bodyLarge!
        : theme.textTheme.titleMedium!;
    final TextScaler textScaler = MediaQuery.textScalerOf(context);
    final double fontSize = textStyle.fontSize ?? 16.0;
    final textPainter = TextPainter(
      text: TextSpan(text: ' ', style: textStyle),
      textDirection: Directionality.of(context),
      textScaler: textScaler,
    );
    final double lineHeight = textPainter.preferredLineHeight;
    textPainter.dispose();
    final VisualDensity visualDensity = inputTheme.visualDensity ?? theme.visualDensity;
    final double height =
        padding.vertical +
        lineHeight +
        (isFloating ? textScaler.scale(4.0 + 0.75 * fontSize) : 0.0) +
        visualDensity.baseSizeAdjustment.dy;

    return _FieldMetrics(
      contentPadding: EdgeInsets.fromLTRB(
        isLtr ? padding.left : _calendarButtonExtent,
        padding.top,
        isLtr ? _calendarButtonExtent : padding.right,
        padding.bottom,
      ),
      height: inputTheme.isDense || inputTheme.isCollapsed
          ? height
          : math.max(kMinInteractiveDimension, height),
    );
  }

  final EdgeInsets contentPadding;
  final double height;
}

/// Places the panel below the field, or above it if there is not enough space.
///
/// If neither side has enough space, the panel is moved over the field.
class _PanelLayoutDelegate extends SingleChildLayoutDelegate {
  const _PanelLayoutDelegate({
    required this.fieldRect,
    required this.padding,
    required this.textDirection,
  });

  final Rect fieldRect;
  final EdgeInsets padding;
  final TextDirection textDirection;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return constraints.loosen().deflate(padding);
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final Rect area = padding.deflateRect(Offset.zero & size);
    final double x = switch (textDirection) {
      TextDirection.ltr => fieldRect.left,
      TextDirection.rtl => fieldRect.right - childSize.width,
    };
    final double below = fieldRect.bottom + _panelGap;
    final double above = fieldRect.top - _panelGap - childSize.height;
    final double y;
    if (below + childSize.height <= area.bottom) {
      y = below;
    } else if (above >= area.top) {
      y = above;
    } else {
      y = area.bottom - childSize.height;
    }
    return Offset(
      x.clamp(area.left, math.max(area.left, area.right - childSize.width)),
      y.clamp(area.top, math.max(area.top, area.bottom - childSize.height)),
    );
  }

  @override
  bool shouldRelayout(_PanelLayoutDelegate oldDelegate) {
    return fieldRect != oldDelegate.fieldRect ||
        padding != oldDelegate.padding ||
        textDirection != oldDelegate.textDirection;
  }
}
