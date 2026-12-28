// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';

/// Material 3 Expressive is opted into per component, so the theme sets the
/// variant of each kind of button that has an Expressive style.
ThemeData buildTheme(Color color, Brightness brightness) {
  const variant = StyleVariant.material3Expressive;
  final colorScheme = ColorScheme.fromSeed(
    seedColor: color,
    brightness: brightness,
  );

  return ThemeData(
    colorScheme: colorScheme,
    typography: Typography.material2025(colorScheme: colorScheme),
    textButtonTheme: const TextButtonThemeData(variant: variant),
    iconButtonTheme: const IconButtonThemeData(variant: variant),
    filledButtonTheme: const FilledButtonThemeData(variant: variant),
    outlinedButtonTheme: const OutlinedButtonThemeData(variant: variant),
    elevatedButtonTheme: const ElevatedButtonThemeData(variant: variant),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      variant: variant,
    ),
    // Shows the landscape behind the app bar until the page is scrolled.
    appBarTheme: AppBarThemeData(
      scrolledUnderElevation: 0,
      backgroundColor: WidgetStateColor.resolveWith(
        (states) => states.contains(WidgetState.scrolledUnder)
            ? colorScheme.surfaceContainer
            : colorScheme.surfaceContainer.withValues(alpha: 0),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: .zero,
      clipBehavior: .antiAlias,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: .floating),
  );
}
