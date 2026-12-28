// Copyright 2026 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Returns the Dart code of a call to [name], with an argument on each line.
///
/// Arguments that are null are left out. Pass null for an option that has its
/// default value, to keep the code short.
String codeOf(String name, Map<String, String?> arguments) {
  final lines = [
    for (final MapEntry(:key, :value) in arguments.entries)
      if (value != null) '  $key: ${value.replaceAll('\n', '\n  ')},\n',
  ];
  return '$name(\n${lines.join()})';
}

/// Shows Dart [code] with a button to copy it.
class const CodeView({required final String code, super.key})
    extends StatelessWidget {
  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: code));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Code copied')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 12, 20),
        child: Column(
          crossAxisAlignment: .stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Code',
                    style: theme.textTheme.titleMediumEmphasized,
                  ),
                ),
                IconButton(
                  tooltip: 'Copy code',
                  icon: const Icon(Icons.copy_rounded),
                  onPressed: () => _copy(context),
                ),
              ],
            ),
            SingleChildScrollView(
              scrollDirection: .horizontal,
              child: SelectableText(
                code,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontFamily: 'monospace',
                  fontFamilyFallback: const ['Menlo', 'Consolas'],
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
