// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';
import 'package:nepali_utils/nepali_utils.dart';

/// The settings of the app that the user can change from the app bar.
class AppModel(var Locale _locale) extends ChangeNotifier {
  this {
    _updateLanguage();
  }

  Brightness _brightness = .light;
  Color? _color;

  /// The colors that the user can choose from. Null follows the season.
  static const seedColors = <(String, Color?)>[
    ('Season', null),
    ('Teal', Colors.teal),
    ('Crimson', Color(0xFFDC143C)),
    ('Orange', Colors.orange),
    ('Green', Colors.green),
    ('Blue', Colors.blue),
    ('Indigo', Colors.indigo),
    ('Purple', Colors.purple),
    ('Pink', Colors.pink),
  ];

  Locale get locale => _locale;

  Brightness get brightness => _brightness;

  Color? get color => _color;

  bool get isNepali => _locale.languageCode == 'ne';

  Language get language => isNepali ? .nepali : .english;

  void toggleLocale() {
    _locale = isNepali ? const Locale('en', 'US') : const Locale('ne', 'NP');
    _updateLanguage();
    notifyListeners();
  }

  void toggleBrightness() {
    _brightness = _brightness == .light ? .dark : .light;
    notifyListeners();
  }

  void updateColor(Color? color) {
    _color = color;
    notifyListeners();
  }

  void _updateLanguage() => NepaliUtils.defaultLanguage = language;
}

/// Provides the [AppModel] to the app.
class const AppScope({
  required final Widget Function(BuildContext context, AppModel model) builder,
  super.key,
}) extends StatefulWidget {
  /// The settings of the app. Rebuilds [context] when they change.
  static AppModel of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_InheritedAppScope>();
    assert(scope != null, 'No AppScope found in context');
    return scope!.notifier!;
  }

  @override
  State<AppScope> createState() => _AppScopeState();
}

class _AppScopeState extends State<AppScope> {
  final _model = AppModel(
    WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'ne'
        ? const Locale('ne', 'NP')
        : const Locale('en', 'US'),
  );

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _InheritedAppScope(
      notifier: _model,
      child: Builder(
        builder: (context) => widget.builder(context, AppScope.of(context)),
      ),
    );
  }
}

class const _InheritedAppScope({required super.notifier, required super.child})
    extends InheritedNotifier<AppModel>;
