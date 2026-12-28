// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

import '../dates.dart';

/// Shows what the user picked, in both calendars.
class const ResultCard({
  /// The Bikram Sambat and the Gregorian text of each picked date.
  required final List<(String bs, String ad)> dates,
  super.key,
}) extends StatelessWidget {
  /// Shows a single [date], or that nothing is picked if it is null.
  factory date(
    BuildContext context,
    NepaliDateTime? date, {
    String pattern = fullDatePattern,
  }) => ResultCard(
    dates: [
      if (date != null)
        (formatBs(context, date, pattern), formatAd(date, pattern)),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;

    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: .stretch,
          spacing: 12,
          children: [
            if (dates.isEmpty)
              Text(
                'Nothing picked yet',
                style: theme.textTheme.titleLargeEmphasized?.copyWith(
                  color: color,
                ),
              ),
            for (final (index, (bs, ad)) in dates.indexed) ...[
              if (index > 0)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Icon(Icons.arrow_downward_rounded, color: color),
                ),
              Column(
                crossAxisAlignment: .start,
                spacing: 4,
                children: [
                  Text(
                    bs,
                    style: theme.textTheme.titleLargeEmphasized?.copyWith(
                      color: color,
                    ),
                  ),
                  Text(
                    ad,
                    style: theme.textTheme.bodyLarge?.copyWith(color: color),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
