// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';

import '../app_scope.dart';

/// The app bar buttons to change the color, the brightness and the language.
class const AppActions({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Row(
        mainAxisSize: .min,
        children: [
          PopupMenuButton<(String, Color?)>(
            tooltip: 'Color',
            icon: const Icon(Icons.palette_outlined),
            initialValue: AppModel.seedColors.firstWhere(
              (seed) => seed.$2 == app.color,
            ),
            onSelected: (seed) => app.updateColor(seed.$2),
            itemBuilder: (context) => [
              for (final seed in AppModel.seedColors)
                PopupMenuItem(
                  value: seed,
                  child: Row(
                    spacing: 12,
                    children: [
                      Icon(
                        seed.$2 == null
                            ? Icons.auto_awesome_rounded
                            : Icons.circle,
                        color: seed.$2,
                      ),
                      Text(seed.$1),
                    ],
                  ),
                ),
            ],
          ),
          IconButton(
            tooltip: app.brightness == .light ? 'Dark theme' : 'Light theme',
            icon: Icon(
              app.brightness == .light
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
            ),
            onPressed: app.toggleBrightness,
          ),
          IconButton.filledTonal(
            tooltip: app.isNepali ? 'English' : 'नेपाली',
            icon: Text(app.isNepali ? 'En' : 'ने'),
            onPressed: app.toggleLocale,
          ),
        ],
      ),
    );
  }
}
