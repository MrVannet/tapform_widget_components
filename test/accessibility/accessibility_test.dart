import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import '../helpers/app.dart';

/// Every button appearance and size (with a label and icon-only), a
/// quantity stepper, and every text field preset.
List<Widget> gallery({String label = 'Continue'}) => [
      for (final size in TapformButtonSize.values) ...[
        for (final variant in TapformButtonVariant.values) ...[
          TapformButton(
            label: label,
            variant: variant,
            size: size,
            leadingIcon: const Icon(Icons.check),
            onPressed: () {},
          ),
          TapformButton.icon(
            icon: const Icon(Icons.settings),
            semanticLabel: 'Settings',
            variant: variant,
            size: size,
            onPressed: () {},
          ),
        ],
      ],
      TapformQuantityStepper(value: 2, max: 9, onChanged: (_) {}),
      for (final type in TapformTextFieldType.values)
        TapformTextField(
          type: type,
          label: '$label ${type.name}',
          helperText: 'Helper text for $label',
          initialValue: 'Some value',
          showClearButton: true,
        ),
    ];

Widget scrollingGallery({String label = 'Continue', double? width}) {
  final list = ListView(
    padding: const EdgeInsets.all(16),
    children: [
      for (final child in gallery(label: label))
        Padding(padding: const EdgeInsets.only(bottom: 8), child: child),
    ],
  );
  return width == null ? list : SizedBox(width: width, child: list);
}

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('meets Flutter accessibility guidelines ($brightness)',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        app(scrollingGallery(), brightness: brightness),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  }

  testWidgets('no overflow at 320dp width with 2x text', (tester) async {
    tester.view.physicalSize = const Size(320, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(2),
            ),
            child: Scaffold(
              body: scrollingGallery(
                label: 'Submit your application for review now',
              ),
            ),
          ),
        ),
      ),
    );
    // Scroll through the whole list so every item is laid out.
    await tester.drag(find.byType(ListView), const Offset(0, -10000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('buttons in a Row lay out without errors', (tester) async {
    await tester.pumpWidget(
      app(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TapformButton(
              label: 'Back',
              leadingIcon: const Icon(Icons.arrow_back),
              onPressed: () {},
            ),
            TapformButton(label: 'Next', onPressed: () {}),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  group('reduced motion', () {
    testWidgets('button state changes complete without animation frames',
        (tester) async {
      const style = TapformButtonStyle(
        backgroundColor: Color(0xFF0000FF),
        disabledBackgroundColor: Color(0xFFFF0000),
      );
      await tester.pumpWidget(
        app(
          const TapformButton(label: 'Go', style: style, onPressed: null),
          disableAnimations: true,
        ),
      );
      await tester.pumpWidget(
        app(
          TapformButton(label: 'Go', style: style, onPressed: () {}),
          disableAnimations: true,
        ),
      );
      // One frame later the final colour is already applied: no transition.
      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byType(FilledButton),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(material.color, const Color(0xFF0000FF));
      expect(material.animationDuration, Duration.zero);
    });

    testWidgets('password toggle swaps icons instantly', (tester) async {
      await tester.pumpWidget(
        app(
          const TapformTextField(type: TapformTextFieldType.password),
          disableAnimations: true,
        ),
      );
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      // One frame later the old icon is gone: no cross-fade.
      expect(find.byIcon(Icons.visibility), findsNothing);
      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
    });
  });
}
