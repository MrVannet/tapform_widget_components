import 'package:flutter/material.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import 'section.dart';

/// Shows every text field preset and state.
class TextFieldsPage extends StatefulWidget {
  /// Creates the text fields page.
  const TextFieldsPage({super.key});

  @override
  State<TextFieldsPage> createState() => _TextFieldsPageState();
}

class _TextFieldsPageState extends State<TextFieldsPage> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 16);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Section(
          title: 'Presets',
          children: [
            const TapformTextField(label: 'Standard', hint: 'Any text'),
            gap,
            const TapformTextField(
                type: TapformTextFieldType.email, label: 'Email'),
            gap,
            const TapformTextField(
              type: TapformTextFieldType.password,
              label: 'Password',
            ),
            gap,
            TapformTextField(
              type: TapformTextFieldType.search,
              label: 'Search (debounced)',
              helperText: _search.isEmpty
                  ? 'Results update 300 ms after you stop typing'
                  : 'Searching for "$_search"',
              onDebouncedChanged: (value) => setState(() => _search = value),
            ),
            gap,
            const TapformTextField(
              type: TapformTextFieldType.numeric,
              label: 'Quantity',
              helperText: 'Digits only',
            ),
            gap,
            const TapformTextField(
              type: TapformTextFieldType.numeric,
              label: 'Amount',
              helperText: 'Decimal and negative allowed',
              allowDecimal: true,
              allowNegative: true,
            ),
            gap,
            const TapformTextField(
              type: TapformTextFieldType.multiline,
              label: 'Notes',
              maxLength: 280,
            ),
          ],
        ),
        Section(
          title: 'States',
          children: [
            const TapformTextField(
              label: 'Read-only',
              initialValue: 'You can copy this',
              readOnly: true,
              showClearButton: true,
            ),
            gap,
            const TapformTextField(
              label: 'Disabled',
              initialValue: 'Not editable',
              enabled: false,
            ),
            gap,
            const TapformTextField(
              label: 'Username',
              initialValue: 'ada',
              errorText: 'This username is already taken',
            ),
            gap,
            const TapformTextField(
              label: 'Custom style',
              style: TapformTextFieldStyle(
                borderType: TapformInputBorderType.underline,
                focusedBorderWidth: 3,
              ),
              prefixIcon: Icon(Icons.person),
              showClearButton: true,
            ),
          ],
        ),
      ],
    );
  }
}
