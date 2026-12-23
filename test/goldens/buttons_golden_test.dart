// Golden images of every button type, in light and dark mode.
//
// Text renders as boxes (the test font), so these images check geometry,
// colour, gradient, glass and focus rendering, not typography. Font
// rasterisation differs between operating systems, so these tests are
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

Widget _gallery(Brightness brightness) {
  final theme = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.indigo,
      brightness: brightness,
    ),
  );
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme,
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TapformButton.primary(label: 'Primary', onPressed: () {}),
                TapformButton.tonal(label: 'Tonal', onPressed: () {}),
                TapformButton.outlined(label: 'Outlined', onPressed: () {}),
                TapformButton.pill(
                  label: 'Pill',
                  variant: TapformButtonVariant.tonal,
                  onPressed: () {},
                ),
                TapformButton.gradient(
                  label: 'Gradient',
                  style: const TapformButtonStyle(
                    shadows: [
                      BoxShadow(
                        color: Color(0x55000000),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  onPressed: () {},
                ),
                TapformButton.icon(
                  icon: const Icon(Icons.favorite),
                  semanticLabel: 'Like',
                  variant: TapformButtonVariant.primary,
                  onPressed: () {},
                ),
                TapformQuantityStepper(value: 3, max: 9, onChanged: (_) {}),
                const TapformButton.loading(
                  isLoading: true,
                  label: 'Loading',
                  loadingText: 'Saving',
                  onPressed: null,
                ),
                const TapformButton.primary(
                  label: 'Disabled',
                  onPressed: null,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final shape in TapformButtonShape.values)
                  TapformButton.outlined(
                    label:
                        shape == TapformButtonShape.circle ? 'O' : shape.name,
                    shape: shape,
                    style: shape == TapformButtonShape.circle
                        ? const TapformButtonStyle(width: 48, height: 48)
                        : null,
                    onPressed: () {},
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFFFF8A65),
                    Color(0xFFBA68C8),
                    Color(0xFF4FC3F7),
                  ],
                ),
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  TapformButton.glass(label: 'Glass', onPressed: () {}),
                  TapformButton.glass(
                    label: 'Fallback',
                    glass: const TapformGlassStyle(useFallback: true),
                    onPressed: () {},
                  ),
                  TapformButton.icon(
                    icon: const Icon(Icons.pause),
                    semanticLabel: 'Pause',
                    variant: TapformButtonVariant.glass,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('all button types (${brightness.name})', (tester) async {
      tester.view.physicalSize = const Size(900, 520);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_gallery(brightness));
      // The loading indicator never settles; advance past the transitions.
      await tester.pump(const Duration(milliseconds: 500));
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('buttons_${brightness.name}.png'),
      );
    });
  }
}
