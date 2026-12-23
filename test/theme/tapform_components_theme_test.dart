import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

void main() {
  const red = Color(0xFFFF0000);
  const blue = Color(0xFF0000FF);

  test('equality compares map contents', () {
    final a = const TapformComponentsTheme(
      button: TapformButtonThemeData(
        customVariants: {'danger': TapformButtonStyle(backgroundColor: red)},
      ),
    );
    final b = const TapformComponentsTheme(
      button: TapformButtonThemeData(
        customVariants: {'danger': TapformButtonStyle(backgroundColor: red)},
      ),
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });

  test('lerp interpolates map entries key by key', () {
    const a = TapformComponentsTheme(
      button: TapformButtonThemeData(
        variants: {
          TapformButtonVariant.primary: TapformButtonStyle(
            backgroundColor: red,
          ),
        },
        motion: TapformButtonMotion(pressScale: 0.9),
      ),
    );
    const b = TapformComponentsTheme(
      button: TapformButtonThemeData(
        variants: {
          TapformButtonVariant.primary: TapformButtonStyle(
            backgroundColor: blue,
          ),
          TapformButtonVariant.text: TapformButtonStyle(borderRadius: 2),
        },
        motion: TapformButtonMotion(pressScale: 1),
      ),
    );
    final mid = a.lerp(b, 0.5).button!;
    expect(
      mid.variants[TapformButtonVariant.primary]!.backgroundColor,
      Color.lerp(red, blue, 0.5),
    );
    expect(mid.variants[TapformButtonVariant.text]!.borderRadius, 2);
    expect(mid.motion!.pressScale, closeTo(0.95, 1e-9));
    expect(
      a.lerp(b, 0.2).button!.variants[TapformButtonVariant.text],
      isNull,
    );
  });

  test('copyWith replaces given properties', () {
    const theme =
        TapformComponentsTheme(animationDuration: Duration(seconds: 1));
    final copy = theme.copyWith(animationCurve: Curves.linear);
    expect(copy.animationDuration, const Duration(seconds: 1));
    expect(copy.animationCurve, Curves.linear);
  });

  testWidgets('of() returns an empty theme when none is registered',
      (tester) async {
    late TapformComponentsTheme found;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            found = TapformComponentsTheme.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(found, const TapformComponentsTheme());
  });

  testWidgets('effectiveAnimationDuration is zero when motion is reduced',
      (tester) async {
    late Duration normal;
    late Duration reduced;
    const theme =
        TapformComponentsTheme(animationDuration: Duration(milliseconds: 99));
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            normal = theme.effectiveAnimationDuration(context);
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: Builder(
                builder: (context) {
                  reduced = theme.effectiveAnimationDuration(context);
                  return const SizedBox();
                },
              ),
            );
          },
        ),
      ),
    );
    expect(normal, const Duration(milliseconds: 99));
    expect(reduced, Duration.zero);
  });
}
