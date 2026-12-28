// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';

/// The six seasons of the Nepali year, of two months each.
enum Season {
  basanta('Basanta', 'वसन्त', 'Spring', Color(0xFFC2185B)),
  grishma('Grishma', 'ग्रीष्म', 'Summer', Color(0xFFD9730D)),
  barsha('Barsha', 'वर्षा', 'Monsoon', Color(0xFF2E7D32)),
  sharad('Sharad', 'शरद', 'Autumn', Color(0xFF1565C0)),
  hemanta('Hemanta', 'हेमन्त', 'Early winter', Color(0xFF7B4FA3)),
  shishir('Shishir', 'शिशिर', 'Winter', Color(0xFF00798C));

  const Season(this.label, this.nepaliLabel, this.meaning, this.color);

  /// The season of a Bikram Sambat [month]. Basanta is Chaitra and Baishakh.
  factory Season.ofMonth(int month) => values[(month % 12) ~/ 2];

  final String label;
  final String nepaliLabel;
  final String meaning;

  /// The seed of the color scheme for the season.
  final Color color;
}
