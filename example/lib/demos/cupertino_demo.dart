// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:material_ui/material_ui.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';

import '../widgets/code_view.dart';
import '../widgets/demo_scaffold.dart';
import '../widgets/options.dart';
import '../widgets/result_card.dart';

enum _Kind { sheet, inline, adaptive }

/// Shows [showCupertinoDatePicker], [NepaliCupertinoDatePicker] and
/// [showAdaptiveDatePicker].
class const CupertinoDemo(final Demo demo, {super.key}) extends StatefulWidget {
  @override
  State<CupertinoDemo> createState() => _CupertinoDemoState();
}

class _CupertinoDemoState extends State<CupertinoDemo> {
  static final _firstDate = NepaliDateTime(2000);
  static final _lastDate = NepaliDateTime(2099, 12, 30);

  NepaliDateTime _date = NepaliDateTime.now();

  _Kind _kind = .sheet;
  DateOrder _dateOrder = .mdy;
  Language? _language;
  TargetPlatform _platform = .iOS;

  // The Material picker has no order, and takes its language from the app.
  bool get _isCupertino => _kind != .adaptive || _platform == .iOS;

  void _handleDateChanged(NepaliDateTime date) => setState(() => _date = date);

  Future<void> _pick(BuildContext context) async {
    if (_kind == .sheet) {
      showCupertinoDatePicker(
        context: context,
        initialDate: _date,
        firstDate: _firstDate,
        lastDate: _lastDate,
        dateOrder: _dateOrder,
        language: _language,
        onDateChanged: _handleDateChanged,
      );
      return;
    }
    final date = await showAdaptiveDatePicker(
      context: context,
      initialDate: _date,
      firstDate: _firstDate,
      lastDate: _lastDate,
      dateOrder: _dateOrder,
      language: _language,
    );
    if (date != null && mounted) _handleDateChanged(date);
  }

  Widget _buildPicker(BuildContext context) {
    if (_kind == .inline) {
      // The picker is always light, so its text is always dark.
      return Container(
        height: 216,
        clipBehavior: .antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: DefaultTextStyle(
          style: const TextStyle(color: Colors.black, fontSize: 20),
          child: NepaliCupertinoDatePicker(
            key: ValueKey((_dateOrder, _language)),
            initialDate: _date,
            minimumYear: 2000,
            maximumYear: 2099,
            dateOrder: _dateOrder,
            language: _language,
            onDateChanged: _handleDateChanged,
          ),
        ),
      );
    }

    // showAdaptiveDatePicker reads the platform from the theme.
    final theme = Theme.of(context);
    return Theme(
      data: _kind == .adaptive ? theme.copyWith(platform: _platform) : theme,
      child: Builder(
        builder: (context) => PickButton(
          icon: Icons.phone_iphone_rounded,
          label: 'Pick a date',
          onPressed: () => _pick(context),
        ),
      ),
    );
  }

  String get _code {
    final order = _isCupertino && _dateOrder != .mdy ? '$_dateOrder' : null;
    final language = _isCupertino && _language != null ? '$_language' : null;
    if (_kind == .inline) {
      return codeOf('NepaliCupertinoDatePicker', {
        'initialDate': 'NepaliDateTime.now()',
        'minimumYear': '2000',
        'maximumYear': '2099',
        'dateOrder': order,
        'language': language,
        'onDateChanged': '(date) => print(date)',
      });
    }

    final isSheet = _kind == .sheet;
    final call = codeOf(
      isSheet ? 'showCupertinoDatePicker' : 'showAdaptiveDatePicker',
      {
        'context': 'context',
        'initialDate': 'NepaliDateTime.now()',
        'firstDate': 'NepaliDateTime(2000)',
        'lastDate': 'NepaliDateTime(2099, 12, 30)',
        'dateOrder': order,
        'language': language,
        'onDateChanged': isSheet ? '(date) => print(date)' : null,
      },
    );
    return isSheet ? '$call;' : 'final date = await $call;';
  }

  @override
  Widget build(BuildContext context) {
    return DemoScaffold(
      demo: widget.demo,
      result: ResultCard.date(context, _date),
      code: _code,
      options: [
        if (_kind == .adaptive)
          OptionChoice(
            title: 'Simulated platform',
            value: _platform,
            choices: const {
              TargetPlatform.iOS: 'iOS',
              TargetPlatform.android: 'Android',
            },
            onChanged: (value) => setState(() => _platform = value),
          ),
        if (_isCupertino) ...[
          OptionChoice(
            title: 'Date order',
            value: _dateOrder,
            choices: const {
              DateOrder.mdy: 'M D Y',
              DateOrder.dmy: 'D M Y',
              DateOrder.ymd: 'Y M D',
              DateOrder.ydm: 'Y D M',
            },
            onChanged: (value) => setState(() => _dateOrder = value),
          ),
          OptionChoice<Language?>(
            title: 'Language',
            value: _language,
            choices: const {
              null: 'App',
              Language.english: 'English',
              Language.nepali: 'नेपाली',
            },
            onChanged: (value) => setState(() => _language = value),
          ),
        ],
      ],
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 24,
        children: [
          ToggleGroup(
            size: .small,
            value: _kind,
            choices: const {
              _Kind.sheet: 'Bottom sheet',
              _Kind.inline: 'Inline',
              _Kind.adaptive: 'Adaptive',
            },
            onChanged: (value) => setState(() => _kind = value),
          ),
          _buildPicker(context),
        ],
      ),
    );
  }
}
