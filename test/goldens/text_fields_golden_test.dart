// Golden images of every text field variant and state, in light and dark
// mode.
//
// Text renders as boxes (the test font), so these images check geometry,
// colour, borders, shadows, glass and gradient rendering, not typography.
// Font rasterisation differs between operating systems, so these tests are
// tagged and only run locally:
//
//   flutter test --tags golden                   # compare
//   flutter test --tags golden --update-goldens  # regenerate
//
// CI runs `flutter test --exclude-tags golden`.
@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

Widget _frame(Brightness brightness, Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.indigo,
        brightness: brightness,
      ),
    ),
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

Widget _grid(List<Widget> children) {
  return Wrap(
    spacing: 16,
    runSpacing: 16,
    children: [
      for (final child in children) SizedBox(width: 280, child: child),
    ],
  );
}

Widget _variants() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _grid([
        for (final variant in TapformTextFieldVariant.values)
          if (variant != TapformTextFieldVariant.glass)
            TapformTextField(
              variant: variant,
              label: variant.name,
              initialValue:
                  variant == TapformTextFieldVariant.floating ? 'Value' : null,
              hintText: 'Hint',
              prefixIcon: const Icon(Icons.search),
            ),
      ]),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFF8A65), Color(0xFFBA68C8), Color(0xFF4FC3F7)],
          ),
        ),
        child: _grid([
          const TapformTextField.glass(label: 'glass', hintText: 'Hint'),
          const TapformTextField.glass(
            label: 'fallback',
            hintText: 'Hint',
            fallbackColor: Color(0xCCFFFFFF),
            style: TapformTextFieldStyle(
              glass: TapformGlassStyle(useFallback: true),
            ),
          ),
        ]),
      ),
    ],
  );
}

Widget _states() {
  return _grid(const [
    TapformTextField(label: 'Filled', initialValue: 'Ada'),
    TapformTextField(
      label: 'Required',
      isRequired: true,
      helperText: 'Helper text',
    ),
    TapformTextField(
      label: 'Read-only',
      initialValue: 'Copy me',
      readOnly: true,
    ),
    TapformTextField(
      label: 'Disabled',
      initialValue: 'Not editable',
      enabled: false,
    ),
    TapformTextField(
      label: 'Error',
      initialValue: 'ada',
      errorText: 'Already taken',
    ),
    TapformTextField(
      label: 'Warning',
      initialValue: 'ada@example',
      warningText: 'Check the domain',
    ),
    TapformTextField(
      label: 'Success',
      initialValue: 'ada_lovelace',
      successText: 'Available',
    ),
    TapformTextField(
      label: 'Counter',
      initialValue: 'Hello',
      maxLength: 20,
      showCounter: true,
    ),
    TapformTextField(
      label: 'Pill',
      shape: TapformTextFieldShape.pill,
      hintText: 'Search',
    ),
    TapformTextField(
      label: 'Squircle',
      variant: TapformTextFieldVariant.filled,
      shape: TapformTextFieldShape.squircle,
    ),
    TapformTextField.currency(label: 'Price', initialValue: '1234.5'),
    TapformTextField.percentage(label: 'Discount', initialValue: '15'),
  ]);
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('text field variants (${brightness.name})', (tester) async {
      tester.view.physicalSize = const Size(920, 560);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_frame(brightness, _variants()));
      await tester.pump(const Duration(milliseconds: 500));
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('text_field_variants_${brightness.name}.png'),
      );
    });

    testWidgets('text field states (${brightness.name})', (tester) async {
      tester.view.physicalSize = const Size(920, 520);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_frame(brightness, _states()));
      await tester.pump(const Duration(milliseconds: 500));
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('text_field_states_${brightness.name}.png'),
      );
    });
  }

  const focused = {
    'outlined': TapformTextField(label: 'Outlined', enableFocusGlow: true),
    'shadow': TapformTextField.shadow(label: 'Shadow'),
    'gradient': TapformTextField.gradient(label: 'Gradient'),
    'neumorphic': TapformTextField.neumorphic(label: 'Neumorphic'),
  };
  for (final MapEntry(key: name, value: field) in focused.entries) {
    testWidgets('focused $name field', (tester) async {
      tester.view.physicalSize = const Size(340, 120);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_frame(Brightness.light, field));
      await tester.tap(find.byType(TextField));
      // One frame starts the focus transitions, the next finishes them.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('text_field_focused_$name.png'),
      );
    });
  }
}
