// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:nepali_utils/nepali_utils.dart';

import '../language_source.dart';
import '../nepali_calendar_delegate.dart';
import '../nepali_month_picker.dart';
import '../utils.dart';

// The widths, the header and the text scale limits are those of
// DatePickerDialog.
const Size _portraitDialogSizeM2 = Size(330.0, 440.0);
const Size _portraitDialogSizeM3 = Size(360.0, 440.0);
const Size _landscapeDialogSize = Size(496.0, 324.0);
const Duration _dialogSizeAnimationDuration = Duration(milliseconds: 200);
const double _headerPortraitHeight = 120.0;
const double _headerLandscapeWidth = 152.0;

// The height below which the portrait dialog has no space for the header.
const double _minHeightWithHeader = 360.0;

const double _maxTextScaleFactor = 3.0;
const double _maxHeaderTextScaleFactor = 1.4;
const double _maxLandscapeActionsTextScaleFactor = 1.6;
const double _fontSizeToScale = 14.0;

/// A dialog with a [NepaliMonthPicker].
///
/// Pops the first day of the selected month when confirmed.
class const NepaliMonthPickerDialog({
  required final NepaliDateTime? initialMonth,
  required final NepaliDateTime firstMonth,
  required final NepaliDateTime lastMonth,
  required final bool useNepalTime,
  required final LanguageSource languageSource,
  final NepaliDateTime? currentMonth,
  final bool Function(NepaliDateTime month)? selectableMonthPredicate,
  final String? helpText,
  final String? cancelText,
  final String? confirmText,
  super.key,
}) extends StatefulWidget {
  @override
  State<NepaliMonthPickerDialog> createState() =>
      _NepaliMonthPickerDialogState();
}

class _NepaliMonthPickerDialogState extends State<NepaliMonthPickerDialog> {
  late NepaliDateTime? _selectedMonth = widget.initialMonth;

  // Keeps the displayed year when the orientation changes.
  final GlobalKey _pickerKey = GlobalKey();

  Widget _buildHeader(Orientation orientation) {
    final theme = Theme.of(context);
    final useMaterial3 = theme.useMaterial3;
    final pickerTheme = DatePickerTheme.of(context);
    final defaults = DatePickerTheme.defaults(context);
    final isPortrait = orientation == .portrait;
    final foregroundColor =
        pickerTheme.headerForegroundColor ?? defaults.headerForegroundColor;

    final TextStyle? titleStyle;
    if (!useMaterial3) {
      titleStyle = isPortrait
          ? theme.textTheme.headlineMedium
          : theme.textTheme.headlineSmall;
    } else {
      titleStyle =
          pickerTheme.headerHeadlineStyle ??
          (isPortrait
              ? defaults.headerHeadlineStyle
              // The default style is too large for the narrow header.
              : theme.textTheme.headlineSmall);
    }

    final textScaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: _maxHeaderTextScaleFactor);
    final textScale = textScaler.scale(_fontSizeToScale) / _fontSizeToScale;
    final helpText = selectMonthText(
      languageOf(context, widget.languageSource),
    );
    final selectedMonth = _selectedMonth;
    final titleText = selectedMonth == null
        ? ''
        : NepaliCalendarDelegate(
            languageSource: widget.languageSource,
          ).formatMonthYear(selectedMonth, MaterialLocalizations.of(context));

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
          child: Padding(
            padding: isPortrait
                ? const EdgeInsetsDirectional.fromSTEB(24, 16, 12, 20)
                : const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  widget.helpText ??
                      (useMaterial3 ? helpText : helpText.toUpperCase()),
                  style:
                      (pickerTheme.headerHelpStyle ?? defaults.headerHelpStyle)
                          ?.copyWith(color: foregroundColor),
                  maxLines: 1,
                  overflow: .ellipsis,
                  textScaler: textScaler,
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Align(
                    alignment: isPortrait
                        ? AlignmentDirectional.bottomStart
                        : AlignmentDirectional.topStart,
                    child: FittedBox(
                      fit: .scaleDown,
                      child: Text(
                        // The year has its own line in the narrow header.
                        isPortrait
                            ? titleText
                            : titleText.replaceFirst(' ', '\n'),
                        semanticsLabel: titleText,
                        style: titleStyle?.copyWith(color: foregroundColor),
                        textScaler: textScaler,
                      ),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final useMaterial3 = theme.useMaterial3;
    final dialogTheme = theme.dialogTheme;
    final pickerTheme = DatePickerTheme.of(context);
    final defaults = DatePickerTheme.defaults(context);
    final orientation = MediaQuery.orientationOf(context);

    final textScale =
        MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: _maxTextScaleFactor)
            .scale(_fontSizeToScale) /
        _fontSizeToScale;
    final dialogSize =
        switch (orientation) {
          .portrait =>
            useMaterial3 ? _portraitDialogSizeM3 : _portraitDialogSizeM2,
          .landscape => _landscapeDialogSize,
        } *
        math.max(textScale, 1.0);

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
                child: Align(
                  alignment: .topCenter,
                  child: NepaliMonthPicker(
                    key: _pickerKey,
                    initialMonth: widget.initialMonth,
                    firstMonth: widget.firstMonth,
                    lastMonth: widget.lastMonth,
                    currentMonth: widget.currentMonth,
                    selectableMonthPredicate: widget.selectableMonthPredicate,
                    useNepalTime: widget.useNepalTime,
                    languageSource: widget.languageSource,
                    onMonthChanged: (month) =>
                        setState(() => _selectedMonth = month),
                  ),
                ),
              );
              final selectedMonth = _selectedMonth;
              final actions = MediaQuery.withClampedTextScaling(
                maxScaleFactor: orientation == .landscape
                    ? _maxLandscapeActionsTextScaleFactor
                    : _maxTextScaleFactor,
                child: MonthPickerActions(
                  cancelText: widget.cancelText,
                  confirmText: widget.confirmText,
                  onCancel: () => Navigator.pop(context),
                  onConfirm: selectedMonth == null
                      ? null
                      : () => Navigator.pop(context, selectedMonth),
                ),
              );

              if (orientation == .landscape) {
                return Row(
                  crossAxisAlignment: .stretch,
                  children: [
                    _buildHeader(orientation),
                    if (useMaterial3)
                      VerticalDivider(
                        width: 0,
                        color: pickerTheme.dividerColor,
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .stretch,
                        children: [picker, actions],
                      ),
                    ),
                  ],
                );
              }

              // Large text makes the buttons taller, and may stack them.
              final minHeightWithHeader =
                  _minHeightWithHeader * (1 + math.max(textScale - 1, 0) / 4);
              return Column(
                crossAxisAlignment: .stretch,
                children: [
                  if (constraints.maxHeight >= minHeightWithHeader) ...[
                    _buildHeader(orientation),
                    if (useMaterial3)
                      Divider(height: 0, color: pickerTheme.dividerColor),
                  ],
                  picker,
                  actions,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The cancel and the confirm button below a [NepaliMonthPicker].
class const MonthPickerActions({
  required final VoidCallback onCancel,

  /// Null if no month is selected.
  required final VoidCallback? onConfirm,
  final String? cancelText,
  final String? confirmText,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = DatePickerTheme.of(context);
    final defaults = DatePickerTheme.defaults(context);
    final localizations = MaterialLocalizations.of(context);
    final cancelLabel = localizations.cancelButtonLabel;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52.0),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          heightFactor: 1.0,
          child: OverflowBar(
            spacing: 8,
            overflowAlignment: .end,
            children: [
              TextButton(
                style: theme.cancelButtonStyle ?? defaults.cancelButtonStyle,
                onPressed: onCancel,
                child: Text(
                  cancelText ??
                      (Theme.of(context).useMaterial3
                          ? cancelLabel
                          : cancelLabel.toUpperCase()),
                ),
              ),
              TextButton(
                style: theme.confirmButtonStyle ?? defaults.confirmButtonStyle,
                onPressed: onConfirm,
                child: Text(confirmText ?? localizations.okButtonLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
