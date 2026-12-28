// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

import 'dates.dart';
import 'seasons.dart';
import 'widgets/morphing_shape.dart';
import 'widgets/scenery.dart';

/// The first and the last date that can be converted.
final firstConvertibleDate = NepaliDateTime(1970, 2, 5);
final lastConvertibleDate = NepaliDateTime(2250, 11, 6);

/// Converts a date between Bikram Sambat and Gregorian, in front of the
/// landscape of its season.
class const Converter({
  required final NepaliDateTime date,
  required final ValueChanged<NepaliDateTime> onChanged,
  super.key,
}) extends StatelessWidget {
  /// The shape of the day in each month.
  static final _shapes = [
    MaterialShapes.flower,
    MaterialShapes.sunny,
    MaterialShapes.verySunny,
    MaterialShapes.clover8Leaf,
    MaterialShapes.puffy,
    MaterialShapes.cookie9Sided,
    MaterialShapes.cookie12Sided,
    MaterialShapes.softBurst,
    MaterialShapes.cookie6Sided,
    MaterialShapes.gem,
    MaterialShapes.cookie7Sided,
    MaterialShapes.clover4Leaf,
  ];

  NepaliDateTime _addDays(int days) {
    final DateTime(:year, :month, :day) = date.toDateTime();
    return NepaliDateTime.fromDateTime(DateTime(year, month, day + days));
  }

  String get _distance {
    // In UTC, where every day has 24 hours.
    DateTime utc(DateTime date) => .utc(date.year, date.month, date.day);
    final days = utc(date.toDateTime()).difference(utc(DateTime.now())).inDays;
    return switch (days) {
      0 => 'Today',
      1 => 'Tomorrow',
      -1 => 'Yesterday',
      > 0 => 'In $days days',
      _ => '${-days} days ago',
    };
  }

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final bs = formatBs(context, date, 'MMMM d, y');
    final ad = formatAd(date, 'MMMM d, y');
    await Clipboard.setData(ClipboardData(text: '$bs BS ($ad AD)'));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Date copied')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final text = theme.textTheme;
    final screen = MediaQuery.sizeOf(context);
    final isCompact = screen.width < 600;
    final season = Season.ofMonth(date.month);
    final isNepali = Localizations.localeOf(context).languageCode == 'ne';
    final size = isCompact ? 152.0 : 208.0;

    final bsField = _DateField(
      label: 'Bikram Sambat (BS)',
      calendarSystem: .bs,
      date: date,
      onChanged: onChanged,
    );
    final adField = _DateField(
      label: 'Gregorian (AD)',
      calendarSystem: .ad,
      date: date,
      onChanged: onChanged,
    );

    return Scenery(
      season: season,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: screen.height * 0.94),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            MediaQuery.paddingOf(context).top + 16,
            16,
            isCompact ? 72 : 96,
          ),
          child: Column(
            mainAxisAlignment: .center,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: .circle,
                  boxShadow: [
                    BoxShadow(
                      color: colors.brightness == .dark
                          ? colors.primary.withValues(alpha: 0.35)
                          : colors.surface,
                      blurRadius: 90,
                    ),
                  ],
                ),
                child: MorphingShape(
                  shape: _shapes[date.month - 1],
                  color: colors.primary,
                  size: size,
                  child: Text(
                    formatBs(context, date, 'd'),
                    textScaler: TextScaler.noScaling,
                    style: text.displayLargeEmphasized?.copyWith(
                      color: colors.onPrimary,
                      fontSize: size * 0.42,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                formatBs(context, date, 'EEEE'),
                style: text.titleLargeEmphasized,
              ),
              Text(
                formatBs(context, date, 'MMMM d, y'),
                textAlign: .center,
                style: isCompact
                    ? text.displaySmallEmphasized
                    : text.displayLargeEmphasized,
              ),
              Text(
                formatAd(date, 'MMMM d, y'),
                textAlign: .center,
                style: isCompact ? text.titleLarge : text.headlineMedium,
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: .center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Tag(_distance),
                  _Tag(
                    '${isNepali ? season.nepaliLabel : season.label}'
                    ' · ${season.meaning}',
                  ),
                ],
              ),
              SizedBox(height: isCompact ? 28 : 40),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: _FieldTheme(
                  child: Card(
                    color: colors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(36),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(isCompact ? 16 : 24),
                      child: Column(
                        spacing: 16,
                        children: [
                          if (isCompact) ...[
                            bsField,
                            adField,
                          ] else
                            Row(
                              crossAxisAlignment: .start,
                              spacing: 12,
                              children: [
                                Expanded(child: bsField),
                                Padding(
                                  padding: const EdgeInsets.only(top: 18),
                                  child: Icon(
                                    Icons.sync_alt_rounded,
                                    color: colors.primary,
                                  ),
                                ),
                                Expanded(child: adField),
                              ],
                            ),
                          Wrap(
                            alignment: .center,
                            crossAxisAlignment: .center,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              IconButton.filledTonal(
                                tooltip: 'Previous day',
                                icon: const Icon(Icons.chevron_left_rounded),
                                onPressed: isSameDay(date, firstConvertibleDate)
                                    ? null
                                    : () => onChanged(_addDays(-1)),
                              ),
                              FilledButton(
                                onPressed: () =>
                                    onChanged(NepaliDateTime.now()),
                                child: const Text('Today'),
                              ),
                              IconButton.filledTonal(
                                tooltip: 'Next day',
                                icon: const Icon(Icons.chevron_right_rounded),
                                onPressed: isSameDay(date, lastConvertibleDate)
                                    ? null
                                    : () => onChanged(_addDays(1)),
                              ),
                              IconButton(
                                tooltip: 'Copy date',
                                icon: const Icon(Icons.copy_rounded),
                                onPressed: () => _copy(context),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gives the date fields a filled style in the colors of the season.
class const _FieldTheme({required final Widget child}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return DefaultSelectionStyle(
      cursorColor: colors.primary,
      selectionColor: colors.primary.withValues(alpha: 0.4),
      child: InputDecorationTheme(
        data: InputDecorationThemeData(
          filled: true,
          fillColor: colors.surfaceContainerHighest,
          errorMaxLines: 2,
          border: UnderlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: .none,
          ),
        ),
        child: child,
      ),
    );
  }
}

class const _Tag(final String label) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.75),
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Text(label, style: theme.textTheme.labelLargeEmphasized),
      ),
    );
  }
}

/// The date picker field of the package, for one of the calendars.
///
/// Its calendar is docked on a wide screen, and in a dialog on a narrow one.
class const _DateField({
  required final String label,
  required final CalendarSystem calendarSystem,
  required final NepaliDateTime date,
  required final ValueChanged<NepaliDateTime> onChanged,
}) extends StatefulWidget {
  @override
  State<_DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<_DateField> {
  final _formKey = GlobalKey<FormState>();

  /// Converts a typed date when the user leaves the field, as the enter key
  /// does.
  Future<void> _handleFocusChange(bool hasFocus) async {
    if (hasFocus) return;
    // The field first has to show a day that was just picked, which it does at
    // the end of the frame.
    await WidgetsBinding.instance.endOfFrame;
    final form = _formKey.currentState;
    if (form != null && form.validate()) form.save();
  }

  void _handleChanged(NepaliDateTime date) {
    if (!isSameDay(date, widget.date)) widget.onChanged(date);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: _handleFocusChange,
        child: NepaliDatePickerField(
          initialDate: widget.date,
          firstDate: firstConvertibleDate,
          lastDate: lastConvertibleDate,
          initialCalendarSystem: widget.calendarSystem,
          // Each field stays in its own calendar.
          showCalendarSwitch: false,
          requireConfirmation: false,
          canTypeInDialogMode: true,
          fieldLabelText: widget.label,
          onDateChanged: _handleChanged,
          onDateSaved: _handleChanged,
        ),
      ),
    );
  }
}
