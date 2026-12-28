// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

import 'app_scope.dart';
import 'converter.dart';
import 'dates.dart';
import 'demos.dart';
import 'seasons.dart';
import 'theme.dart';
import 'widgets/app_actions.dart';
import 'widgets/code_view.dart';
import 'widgets/demo_scaffold.dart';
import 'widgets/morphing_shape.dart';

/// A date converter, followed by all [demos] of the package.
class const HomePage({super.key}) extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  NepaliDateTime _date = NepaliDateTime.now();

  String get _code {
    final NepaliDateTime(:year, :month, :day) = _date;
    final ad = _date.toDateTime();
    return 'final bs = DateTime(${ad.year}, ${ad.month}, ${ad.day})'
        '.toNepaliDateTime();\n'
        'final ad = NepaliDateTime($year, $month, $day).toDateTime();\n\n'
        "print(NepaliDateFormat('$fullDatePattern').format(bs));";
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    // The page has the colors of the season of the date.
    final color = app.color ?? Season.ofMonth(_date.month).color;

    return AnimatedTheme(
      data: buildTheme(color, app.brightness),
      duration: const Duration(milliseconds: 600),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text('Nepali Date Converter'),
          actions: const [AppActions()],
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: .stretch,
            children: [
              Converter(
                date: _date,
                onChanged: (date) => setState(() => _date = date),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 32, 16, 48),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Column(
                      crossAxisAlignment: .stretch,
                      spacing: 32,
                      children: [
                        _PackageIntro(code: _code),
                        const _Gallery(),
                      ],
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

/// Tells developers how to use the package, with the [code] of the converter.
class const _PackageIntro({required final String code})
    extends StatelessWidget {
  static const _command = 'flutter pub add nepali_date_picker';

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(const ClipboardData(text: _command));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Command copied')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final intro = Column(
      crossAxisAlignment: .start,
      spacing: 12,
      children: [
        Text(
          'Nepali dates in your Flutter app',
          style: theme.textTheme.displaySmallEmphasized,
        ),
        Text(
          'This page is made with the nepali_date_picker package. '
          'Try each picker below, and copy its code.',
          style: theme.textTheme.bodyLarge,
        ),
        FilledButton.tonalIcon(
          icon: const Icon(Icons.copy_rounded),
          label: const Text(_command),
          onPressed: () => _copy(context),
        ),
      ],
    );
    final codeView = CodeView(code: code);

    if (MediaQuery.sizeOf(context).width < 840) {
      return Column(
        crossAxisAlignment: .stretch,
        spacing: 24,
        children: [intro, codeView],
      );
    }
    return Row(
      spacing: 32,
      children: [
        Expanded(child: intro),
        Expanded(child: codeView),
      ],
    );
  }
}

class const _Gallery() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 600;
    // The number of cards in each row.
    final rows = switch (width) {
      < 600 => [for (final _ in demos) 1],
      < 1000 => const [1, 2, 2, 2],
      _ => const [2, 3, 2],
    };
    assert(rows.reduce((a, b) => a + b) == demos.length);

    var index = 0;
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 16,
      children: [
        for (final count in rows)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: .stretch,
              spacing: 16,
              children: [
                for (var i = 0; i < count; i++, index++)
                  Expanded(
                    child: _DemoCard(
                      demo: demos[index],
                      index: index,
                      isCompact: isCompact,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class const _DemoCard({
  required final Demo demo,
  required final int index,
  required final bool isCompact,
}) extends StatefulWidget {
  @override
  State<_DemoCard> createState() => _DemoCardState();
}

class _DemoCardState extends State<_DemoCard> {
  bool _isHovered = false;
  bool _isFocused = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (background, foreground, accent, onAccent) = switch (widget.index %
        3) {
      0 => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
        colors.primary,
        colors.onPrimary,
      ),
      1 => (
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
        colors.tertiary,
        colors.onTertiary,
      ),
      _ => (
        colors.secondaryContainer,
        colors.onSecondaryContainer,
        colors.secondary,
        colors.onSecondary,
      ),
    };
    final isActive = _isHovered || _isFocused || _isPressed;
    final size = widget.isCompact ? 116.0 : 168.0;
    // The shape runs over the edge of the card.
    final overflow = -size * 0.14;

    return Card(
      color: background,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, widget.demo.route),
        onHover: (value) => setState(() => _isHovered = value),
        onFocusChange: (value) => setState(() => _isFocused = value),
        onHighlightChanged: (value) => setState(() => _isPressed = value),
        child: Stack(
          children: [
            PositionedDirectional(
              end: overflow,
              bottom: overflow,
              child: MorphingShape(
                shape: isActive ? MaterialShapes.circle : widget.demo.shape,
                color: accent,
                size: size,
                child: Icon(widget.demo.icon, color: onAccent, size: size / 3),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: widget.isCompact ? 132 : 0,
                minWidth: .infinity,
              ),
              child: Padding(
                padding: widget.isCompact
                    ? const EdgeInsetsDirectional.fromSTEB(20, 20, 116, 20)
                    : const EdgeInsets.fromLTRB(24, 24, 24, 148),
                child: Column(
                  crossAxisAlignment: .start,
                  spacing: 4,
                  children: [
                    Text(
                      widget.demo.title,
                      style: theme.textTheme.headlineSmallEmphasized?.copyWith(
                        color: foreground,
                      ),
                    ),
                    Text(
                      widget.demo.description,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: foreground,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
