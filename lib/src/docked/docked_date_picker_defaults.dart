// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';

/// The Material 3 values of a docked date picker that differ from those of
/// [DatePickerTheme.defaults].
///
/// Token database version: 6_1_0, `md.comp.date-picker.docked`.
class DockedDatePickerDefaults {
  /// Creates the default values for the theme of [context].
  DockedDatePickerDefaults(this.context);

  /// The context used to look up the theme.
  final BuildContext context;

  late final ThemeData _theme = Theme.of(context);
  late final ColorScheme _colors = _theme.colorScheme;
  late final TextTheme _textTheme = _theme.textTheme;

  /// The width of the container.
  static const double width = 360.0;

  /// The height of the row with the month and year buttons.
  static const double headerHeight = 64.0;

  /// The height of the row with the cancel and confirm buttons.
  static const double actionsHeight = 56.0;

  /// The space at the bottom if there are no cancel and confirm buttons.
  static const double bottomPadding = 12.0;

  /// The height of the month and year buttons.
  static const double menuButtonHeight = 40.0;

  /// The size of the icon in the month and year buttons.
  static const double menuButtonIconSize = 18.0;

  /// The height of an item in the month and year lists.
  static const double listItemHeight = 48.0;

  /// The size of the check mark of the selected list item.
  static const double listItemIconSize = 24.0;

  /// The elevation of the container.
  double get elevation => 6.0;

  /// The shape of the container.
  ShapeBorder get shape =>
      const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16.0)));

  /// The color of the container.
  Color get backgroundColor => _colors.surfaceContainerHigh;

  /// The shadow color of the container.
  Color get shadowColor => _colors.shadow;

  /// The color of the previous and next buttons.
  Color get navigationButtonColor => _colors.onSurfaceVariant;

  /// Whether text buttons use the Material 3 Expressive style.
  bool get _useExpressiveButtons =>
      _theme.useMaterial3 && TextButtonTheme.variantOf(context) == StyleVariant.material3Expressive;

  /// The style of the month and year buttons.
  ///
  /// With Material 3 Expressive the shape and the text style are left to
  /// [TextButton], whose corners change while it is pressed. The size and the
  /// padding are fixed in both styles, since the buttons share a narrow row.
  ButtonStyle get menuButtonStyle => TextButton.styleFrom(
    foregroundColor: _colors.onSurfaceVariant,
    disabledForegroundColor: _colors.onSurface.withValues(alpha: 0.38),
    textStyle: _useExpressiveButtons ? null : _textTheme.labelLarge,
    shape: _useExpressiveButtons ? null : const StadiumBorder(),
    sizeVariant: _useExpressiveButtons ? ButtonSizeVariant.small : null,
    minimumSize: const Size(0.0, menuButtonHeight),
    padding: const EdgeInsetsDirectional.only(start: 8.0, end: 4.0),
    visualDensity: VisualDensity.standard,
    tapTargetSize: MaterialTapTargetSize.padded,
  );

  /// The style of the days outside the displayed month.
  TextStyle? get outsideDayStyle => _textTheme.bodyLarge?.apply(color: _colors.outlineVariant);

  /// The text style of a list item.
  TextStyle? get listItemTextStyle => _textTheme.bodyLarge;

  /// The text and icon color of a list item.
  Color get listItemColor => _colors.onSurface;

  /// The background color of the selected list item.
  Color get selectedListItemBackgroundColor => _colors.surfaceContainerHighest;
}
