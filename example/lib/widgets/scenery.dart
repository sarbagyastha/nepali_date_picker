// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../seasons.dart';

/// Paints a Himalayan landscape in the colors of the theme behind [child].
///
/// The sky has the weather of the [season]. The mountains follow the pointer
/// and the scroll position, the near ones more than the far ones. The nearest
/// one has the color of the page, so that the landscape blends into it.
class const Scenery({
  required final Season season,
  required final Widget child,
  super.key,
}) extends StatefulWidget {
  @override
  State<Scenery> createState() => _SceneryState();
}

class _SceneryState extends State<Scenery> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_handleTick);
  final _frame = ValueNotifier<_Frame>(const (seconds: 0, pan: 0));
  ScrollPosition? _scroll;
  double _panTarget = 0;

  void _handleTick(Duration elapsed) {
    final scroll = _scroll;
    final height = context.size?.height ?? 0;
    // Nothing to animate when the landscape is scrolled away.
    if (scroll != null && scroll.hasPixels && scroll.pixels > height) return;

    final pan = _frame.value.pan;
    _frame.value = (
      seconds: elapsed.inMicroseconds / Duration.microsecondsPerSecond,
      pan: pan + (_panTarget - pan) * 0.06,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scroll = Scrollable.maybeOf(context)?.position;
    if (MediaQuery.disableAnimationsOf(context)) {
      _ticker.stop();
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      opaque: false,
      onHover: (event) {
        final width = context.size?.width ?? 1;
        _panTarget = (event.localPosition.dx / width * 2 - 1).clamp(-1, 1);
      },
      child: Stack(
        fit: .passthrough,
        children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _SceneryPainter(
                  season: widget.season,
                  colors: Theme.of(context).colorScheme,
                  frame: _frame,
                  scroll: MediaQuery.disableAnimationsOf(context)
                      ? null
                      : _scroll,
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

/// The time, and where the pointer is from -1 to 1.
typedef _Frame = ({double seconds, double pan});

/// A petal, snowflake, star or other thing in the sky. All values are 0 to 1.
typedef _Particle = ({double x, double y, double size, double speed});

class _SceneryPainter extends CustomPainter {
  _SceneryPainter({
    required this.season,
    required this.colors,
    required this.frame,
    required this.scroll,
  }) : super(repaint: Listenable.merge([frame, scroll]));

  final Season season;
  final ColorScheme colors;
  final ValueNotifier<_Frame> frame;
  final ScrollPosition? scroll;

  /// From the farthest to the nearest.
  static final _ridges = [
    (points: _ridge(seed: 11, roughness: 0.56), top: 0.34, bottom: 0.66),
    (points: _ridge(seed: 5, roughness: 0.5), top: 0.54, bottom: 0.78),
    (points: _ridge(seed: 23, roughness: 0.42), top: 0.70, bottom: 0.90),
    (points: _ridge(seed: 8, roughness: 0.3), top: 0.90, bottom: 0.99),
  ];

  static final _particles = () {
    final random = math.Random(7);
    return List<_Particle>.generate(
      60,
      (_) => (
        x: random.nextDouble(),
        y: random.nextDouble(),
        size: random.nextDouble(),
        speed: random.nextDouble(),
      ),
    );
  }();

  /// Heights from 0 to 1, made by moving the middle of each segment randomly.
  static List<double> _ridge({required int seed, required double roughness}) {
    final random = math.Random(seed);
    var points = [random.nextDouble(), random.nextDouble()];
    var range = 1.0;
    for (var i = 0; i < 7; i++) {
      points = [
        for (var j = 0; j < points.length - 1; j++) ...[
          points[j],
          (points[j] + points[j + 1]) / 2 + (random.nextDouble() - 0.5) * range,
        ],
        points.last,
      ];
      range *= roughness;
    }
    final low = points.reduce(math.min);
    final high = points.reduce(math.max);
    return [for (final point in points) (point - low) / (high - low)];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final isDark = colors.brightness == .dark;
    final (:seconds, :pan) = frame.value;
    final scroll = this.scroll;
    final scrolled = scroll != null && scroll.hasPixels
        ? scroll.pixels.clamp(0.0, size.height)
        : 0.0;
    final rect = Offset.zero & size;
    canvas.clipRect(rect);

    final far = isDark
        ? Color.lerp(colors.surface, colors.primaryContainer, 0.9)!
        : Color.lerp(colors.primaryContainer, colors.primary, 0.35)!;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: .topCenter,
          end: .bottomCenter,
          stops: const [0, 0.65],
          colors: isDark
              ? [
                  colors.surfaceContainerLowest,
                  Color.lerp(colors.surface, colors.tertiaryContainer, 0.6)!,
                ]
              : [
                  Color.lerp(colors.primaryContainer, colors.primary, 0.12)!,
                  colors.tertiaryContainer,
                ],
        ).createShader(rect),
    );
    if (isDark) _paintStars(canvas, size, seconds);

    for (final (i, ridge) in _ridges.indexed) {
      final nearness = i / (_ridges.length - 1);
      final color = Color.lerp(far, colors.surface, nearness)!;
      // The nearest ridge stays in place, because it is the edge of the page.
      final dy = scrolled * 0.35 * (1 - nearness);
      final dx = -pan * 28 * nearness;
      final top = ridge.top * size.height;
      final bottom = ridge.bottom * size.height;

      // Shows only the middle on a narrow screen, to keep the slopes natural.
      final width = math.max(size.width + 80, 960.0);
      final left = (size.width - width) / 2;
      final step = width / (ridge.points.length - 1);
      final path = Path()..moveTo(left, size.height);
      for (final (j, point) in ridge.points.indexed) {
        path.lineTo(left + j * step + dx, bottom - (bottom - top) * point + dy);
      }
      path
        ..lineTo(left + width, size.height)
        ..close();

      final paint = Paint()..color = color;
      if (i == 0) {
        // Snow on the highest peaks.
        final snow = Color.lerp(color, Colors.white, isDark ? 0.35 : 0.85)!;
        paint.shader = LinearGradient(
          begin: .topCenter,
          end: .bottomCenter,
          colors: [snow, color],
          stops: const [0.1, 0.6],
        ).createShader(Rect.fromLTRB(0, top + dy, size.width, bottom + dy));
      }
      canvas.drawPath(path, paint);
      // The weather is in front of the far mountains only.
      if (i == 1) _paintWeather(canvas, size, seconds, pan);
    }
  }

  void _paintStars(Canvas canvas, Size size, double seconds) {
    final paint = Paint();
    for (final star in _particles) {
      final twinkle = 0.5 + 0.5 * math.sin(seconds * 1.5 + star.speed * 20);
      paint.color = colors.onSurface.withValues(alpha: 0.2 + 0.5 * twinkle);
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height * 0.5),
        0.6 + star.size,
        paint,
      );
    }
  }

  void _paintWeather(Canvas canvas, Size size, double seconds, double pan) {
    final isDark = colors.brightness == .dark;
    final paint = Paint()..strokeCap = .round;

    // Fewer on a narrow screen.
    final count = (size.width / 16).clamp(24, _particles.length).toInt();
    for (final (i, particle) in _particles.take(count).indexed) {
      final (x: px, y: py, size: ps, :speed) = particle;

      /// A position that moves down [rate] times the height per second.
      Offset falling(double rate, {double sway = 0}) => Offset(
        px * size.width +
            math.sin(seconds * (0.4 + speed) + px * 20) * sway -
            pan * 16 * ps,
        ((py + seconds * rate) % 1.0) * (size.height + 40) - 20,
      );

      switch (season) {
        case .basanta || .hemanta:
          // Petals and leaves.
          if (i.isOdd) continue;
          final color = season == .basanta ? colors.primary : colors.tertiary;
          paint.color = color.withValues(alpha: 0.35 + 0.35 * ps);
          final position = falling(0.03 + 0.03 * speed, sway: 36);
          canvas
            ..save()
            ..translate(position.dx, position.dy)
            ..rotate(seconds * (0.4 + speed) + px * 6)
            ..drawRRect(
              RRect.fromRectAndCorners(
                Rect.fromCenter(
                  center: .zero,
                  width: 9 + 7 * ps,
                  height: 6 + 4 * ps,
                ),
                topLeft: const .circular(8),
                bottomRight: const .circular(8),
              ),
              paint,
            )
            ..restore();
        case .grishma:
          // Warm dust that rises.
          final glow = 0.5 + 0.5 * math.sin(seconds + px * 20);
          paint.color = colors.primary.withValues(alpha: 0.1 + 0.3 * glow);
          canvas.drawCircle(
            falling(-0.01 - 0.02 * speed, sway: 24),
            1.5 + 3 * ps,
            paint,
          );
        case .barsha:
          paint
            ..color = colors.primary.withValues(alpha: 0.15 + 0.3 * ps)
            ..strokeWidth = 1 + ps;
          final position = falling(0.7 + 0.4 * speed);
          canvas.drawLine(position, position + Offset(-3, 14 + 10 * ps), paint);
        case .sharad:
          // Kites of Dashain.
          if (i >= 6) return;
          _paintKite(
            canvas,
            Offset(
              // Three on each side, to leave the middle free.
              (i.isEven ? 0.04 + px * 0.24 : 0.96 - px * 0.24) * size.width +
                  math.sin(seconds * 0.5 + i) * 18 -
                  pan * 12,
              (0.12 + 0.06 * i) * size.height +
                  math.cos(seconds * 0.7 + i * 2) * 12,
            ),
            14 + 12 * ps,
            math.sin(seconds * 0.8 + i) * 0.25,
            [colors.primary, colors.tertiary, colors.error][i % 3],
          );
        case .shishir:
          paint.color = Colors.white.withValues(
            alpha: (isDark ? 0.3 : 0.6) + 0.35 * ps,
          );
          canvas.drawCircle(
            falling(0.03 + 0.04 * speed, sway: 20),
            1.5 + 2.5 * ps,
            paint,
          );
      }
    }
  }

  void _paintKite(
    Canvas canvas,
    Offset center,
    double radius,
    double angle,
    Color color,
  ) {
    final body = Path()
      ..addPolygon([
        Offset(0, -radius),
        Offset(radius * 0.85, 0),
        Offset(0, radius),
        Offset(-radius * 0.85, 0),
      ], true);
    final string = Path()
      ..moveTo(0, radius)
      ..quadraticBezierTo(radius, radius * 3, -radius * 0.6, radius * 6);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(angle)
      ..drawPath(
        string,
        Paint()
          ..color = color.withValues(alpha: 0.5)
          ..style = .stroke,
      )
      ..drawPath(body, Paint()..color = color)
      ..drawLine(
        Offset(-radius * 0.85, 0),
        Offset(radius * 0.85, 0),
        Paint()
          ..color = colors.surface.withValues(alpha: 0.6)
          ..strokeWidth = 1.5,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SceneryPainter oldDelegate) =>
      season != oldDelegate.season ||
      colors != oldDelegate.colors ||
      scroll != oldDelegate.scroll;
}
