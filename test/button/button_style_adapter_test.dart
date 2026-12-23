import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

import '../helpers/app.dart';

const red = Color(0xFFFF0000);
const green = Color(0xFF00FF00);

ButtonStyle materialStyleOf(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byType(FilledButton)).style!;

void main() {
  testWidgets('overlay colour uses Material 3 opacities per state',
      (tester) async {
    await tester.pumpWidget(
      app(
        TapformButton(
          label: 'Go',
          style: const TapformButtonStyle(overlayColor: red),
          onPressed: () {},
        ),
      ),
    );
    final overlay = materialStyleOf(tester).overlayColor!;
    expect(overlay.resolve({WidgetState.hovered}), red.withValues(alpha: 0.08));
    expect(overlay.resolve({WidgetState.focused}), red.withValues(alpha: 0.1));
    expect(overlay.resolve({WidgetState.pressed}), red.withValues(alpha: 0.1));
    expect(overlay.resolve(<WidgetState>{}), isNull);
  });

  testWidgets('no overlay or splash while loading', (tester) async {
    await tester.pumpWidget(
      app(
        TapformButton(
          label: 'Go',
          isLoading: true,
          style: const TapformButtonStyle(overlayColor: red),
          onPressed: () {},
        ),
      ),
    );
    final style = materialStyleOf(tester);
    expect(
      style.overlayColor!.resolve({WidgetState.pressed}),
      Colors.transparent,
    );
    expect(style.splashFactory, NoSplash.splashFactory);
    expect(
      style.mouseCursor!.resolve(<WidgetState>{}),
      SystemMouseCursors.progress,
    );
  });

  testWidgets('border uses borderColor, width and a disabled colour',
      (tester) async {
    await tester.pumpWidget(
      app(
        TapformButton(
          label: 'Go',
          style: const TapformButtonStyle(
            borderColor: green,
            borderWidth: 3,
            disabledForegroundColor: red,
          ),
          onPressed: () {},
        ),
      ),
    );
    final side = materialStyleOf(tester).side!;
    expect(side.resolve(<WidgetState>{}),
        const BorderSide(color: green, width: 3));
    expect(
      side.resolve({WidgetState.disabled}),
      BorderSide(color: red.withValues(alpha: 0.12), width: 3),
    );
  });

  testWidgets('border width alone falls back to the scheme outline',
      (tester) async {
    await tester.pumpWidget(
      app(
        TapformButton(
          label: 'Go',
          style: const TapformButtonStyle(borderWidth: 2),
          onPressed: () {},
        ),
      ),
    );
    final scheme = ThemeData().colorScheme;
    expect(
      materialStyleOf(tester).side!.resolve(<WidgetState>{}),
      BorderSide(color: scheme.outline, width: 2),
    );
  });

  testWidgets('elevation applies to enabled states only', (tester) async {
    await tester.pumpWidget(
      app(
        TapformButton(
          label: 'Go',
          style: const TapformButtonStyle(elevation: 6),
          onPressed: () {},
        ),
      ),
    );
    final elevation = materialStyleOf(tester).elevation!;
    expect(elevation.resolve(<WidgetState>{}), 6);
    expect(elevation.resolve({WidgetState.disabled}), isNull);
  });
}
