// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

import '../seasons.dart';
import 'app_actions.dart';
import 'code_view.dart';
import 'morphing_shape.dart';
import 'scenery.dart';

/// A feature of the library that is shown in the app.
class const Demo({
  /// The name of the route, which is also the link on the web.
  required final String route,
  required final String title,
  required final String description,
  required final IconData icon,
  required final RoundedPolygon shape,

  /// Builds the page of the demo.
  required final Widget Function(Demo demo) builder,
});

/// The page of a [demo], with the widget to try, its options and its code.
class const DemoScaffold({
  required final Demo demo,

  /// The widget to try.
  required final Widget child,

  /// Shows what the user picked.
  required final Widget result,
  required final List<Widget> options,

  /// The Dart code for the current options.
  required final String code,
  super.key,
}) extends StatefulWidget {
  @override
  State<DemoScaffold> createState() => _DemoScaffoldState();
}

class _DemoScaffoldState extends State<DemoScaffold> {
  // Keeps the state of the demo when the window is resized to the other layout.
  final _childKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isWide = MediaQuery.sizeOf(context).width >= 840;

    final child = Card(
      key: _childKey,
      child: Padding(padding: const EdgeInsets.all(20), child: widget.child),
    );
    final options = Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text('Options', style: textTheme.titleMediumEmphasized),
            ),
            ...widget.options,
          ],
        ),
      ),
    );
    final code = CodeView(code: widget.code);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(actions: const [AppActions()]),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            _Header(demo: widget.demo),
            // The calendars would add the height of the app bar as padding.
            MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Column(
                      crossAxisAlignment: .stretch,
                      spacing: 16,
                      children: [
                        if (isWide)
                          Row(
                            crossAxisAlignment: .start,
                            spacing: 16,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: .stretch,
                                  spacing: 16,
                                  children: [child, widget.result, code],
                                ),
                              ),
                              SizedBox(width: 340, child: options),
                            ],
                          )
                        else ...[
                          child,
                          widget.result,
                          options,
                          code,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The title of the [demo] in front of the landscape of the current season.
class const _Header({required final Demo demo}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompact = MediaQuery.sizeOf(context).width < 600;

    return Scenery(
      season: Season.ofMonth(NepaliDateTime.now().month),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          MediaQuery.paddingOf(context).top + 8,
          16,
          isCompact ? 56 : 80,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Row(
              spacing: isCompact ? 16 : 24,
              children: [
                MorphingShape(
                  shape: demo.shape,
                  color: theme.colorScheme.primary,
                  size: isCompact ? 80 : 120,
                  child: Icon(
                    demo.icon,
                    color: theme.colorScheme.onPrimary,
                    size: isCompact ? 32 : 48,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        demo.title,
                        style: isCompact
                            ? theme.textTheme.headlineMediumEmphasized
                            : theme.textTheme.displayMediumEmphasized,
                      ),
                      Text(demo.description, style: theme.textTheme.bodyLarge),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
