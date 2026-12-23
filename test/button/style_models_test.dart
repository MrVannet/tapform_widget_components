import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

const red = Color(0xFFFF0000);
const blue = Color(0xFF0000FF);

T roundTrip<T>(
        T Function(Map<String, Object?>) parse, Map<String, Object?> j) =>
    parse(jsonDecode(jsonEncode(j)) as Map<String, Object?>);

void main() {
  group('TapformButtonStyle (new properties)', () {
    const full = TapformButtonStyle(
      backgroundOpacity: 0.5,
      shape: TapformButtonShape.squircle,
      width: 120,
      height: 44,
      maxWidth: 300,
      maxHeight: 80,
      alignment: AlignmentDirectional.centerStart,
      textAlign: TextAlign.end,
      iconPosition: TapformIconPosition.edges,
      shadowColor: red,
      glass: TapformGlassStyle(blurSigma: 8, tint: blue),
      loadingIndicatorSize: 20,
      loadingIndicatorColor: red,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

    test('JSON round-trips every JSON property', () {
      expect(roundTrip(TapformButtonStyle.fromJson, full.toJson()), full);
    });

    test('Dart-only properties are left out of JSON', () {
      const style = TapformButtonStyle(
        borderRadius: 4,
        gradient: LinearGradient(colors: [red, blue]),
        shadows: [BoxShadow(color: red)],
        customShape: BeveledRectangleBorder(),
      );
      expect(style.toJson(), {'borderRadius': 4.0});
      expect(
        () => TapformButtonStyle.fromJson({'gradient': 'linear'}),
        throwsA(isA<TapformStyleFormatException>()),
      );
    });

    test('an alignment JSON cannot name throws on encoding', () {
      expect(
        () => const TapformButtonStyle(alignment: Alignment.topLeft).toJson(),
        throwsUnsupportedError,
      );
    });

    test('merge layers glass settings and replaces shadows', () {
      const base = TapformButtonStyle(
        glass: TapformGlassStyle(blurSigma: 10, tint: red),
        shadows: [BoxShadow(color: red)],
      );
      final merged = base.merge(
        const TapformButtonStyle(
          glass: TapformGlassStyle(tint: blue),
          shadows: [BoxShadow(color: blue)],
        ),
      );
      expect(merged.glass, const TapformGlassStyle(blurSigma: 10, tint: blue));
      expect(merged.shadows, const [BoxShadow(color: blue)]);
    });

    test('equality compares shadow lists by value', () {
      // Deliberately not const, so the lists are distinct instances.
      // ignore_for_file: prefer_const_constructors
      expect(
        const TapformButtonStyle(shadows: [BoxShadow(color: red)]),
        TapformButtonStyle(shadows: [const BoxShadow(color: red)]),
      );
      expect(
        const TapformButtonStyle(shadows: [BoxShadow(color: red)]).hashCode,
        TapformButtonStyle(shadows: [const BoxShadow(color: red)]).hashCode,
      );
    });

    test('lerp blends gradients, shadows and numbers; switches enums', () {
      const a = TapformButtonStyle(
        width: 100,
        gradient: LinearGradient(colors: [red, red]),
        shadows: [BoxShadow(color: red, blurRadius: 0)],
        shape: TapformButtonShape.square,
      );
      const b = TapformButtonStyle(
        width: 200,
        gradient: LinearGradient(colors: [blue, blue]),
        shadows: [BoxShadow(color: red, blurRadius: 10)],
        shape: TapformButtonShape.circle,
      );
      final mid = TapformButtonStyle.lerp(a, b, 0.5)!;
      expect(mid.width, 150);
      expect(mid.gradient!.colors.first, Color.lerp(red, blue, 0.5));
      expect(mid.shadows!.single.blurRadius, 5);
      expect(
          TapformButtonStyle.lerp(a, b, 0.4)!.shape, TapformButtonShape.square);
      expect(mid.shape, TapformButtonShape.circle);
    });

    test('iconPosition parses, merges, lerps and rejects unknown names', () {
      expect(
        TapformButtonStyle.fromJson({'iconPosition': 'edges'}).iconPosition,
        TapformIconPosition.edges,
      );
      expect(
        () => TapformButtonStyle.fromJson({'iconPosition': 'middle'}),
        throwsA(isA<TapformStyleFormatException>()),
      );
      const edges = TapformButtonStyle(iconPosition: TapformIconPosition.edges);
      expect(
        edges.merge(const TapformButtonStyle(borderRadius: 4)).iconPosition,
        TapformIconPosition.edges,
      );
      expect(
        TapformButtonStyle.lerp(edges, const TapformButtonStyle(), 0.4)
            ?.iconPosition,
        TapformIconPosition.edges,
      );
      expect(edges, isNot(const TapformButtonStyle()));
    });

    test('backgroundOpacity is checked', () {
      expect(
        () => TapformButtonStyle(backgroundOpacity: 1.5),
        throwsAssertionError,
      );
      expect(
        () => TapformButtonStyle.fromJson({'backgroundOpacity': 2}),
        throwsA(isA<TapformStyleFormatException>()),
      );
    });
  });

  group('TapformButtonMotion', () {
    const motion = TapformButtonMotion(
      duration: Duration(milliseconds: 160),
      curve: Curves.easeOutBack,
      pressScale: 0.94,
      enableAnimation: false,
      enableHapticFeedback: true,
    );

    test('JSON round-trips', () {
      expect(roundTrip(TapformButtonMotion.fromJson, motion.toJson()), motion);
    });

    test('merge lets the other settings win per property', () {
      final merged = motion.merge(const TapformButtonMotion(pressScale: 1));
      expect(merged.pressScale, 1);
      expect(merged.curve, Curves.easeOutBack);
    });

    test('lerp interpolates the press scale only', () {
      final mid = TapformButtonMotion.lerp(
        const TapformButtonMotion(pressScale: 0.9, enableAnimation: true),
        const TapformButtonMotion(pressScale: 1, enableAnimation: false),
        0.5,
      )!;
      expect(mid.pressScale, closeTo(0.95, 1e-9));
      expect(mid.enableAnimation, isFalse);
    });

    test('pressScale is bounded', () {
      expect(
        () => TapformButtonMotion(pressScale: 0.2),
        throwsAssertionError,
      );
    });

    test('an unnamed curve cannot be encoded', () {
      expect(
        () => const TapformButtonMotion(curve: Cubic(0, 0, 1, 1)).toJson(),
        throwsUnsupportedError,
      );
    });
  });

  group('TapformGlassStyle', () {
    const glass = TapformGlassStyle(
      blurSigma: 14,
      opacity: 0.4,
      tint: red,
      highlightColor: blue,
      innerShadowColor: red,
      fallbackColor: blue,
      useFallback: true,
    );

    test('JSON round-trips; the border gradient is Dart-only', () {
      expect(roundTrip(TapformGlassStyle.fromJson, glass.toJson()), glass);
      final withGradient = glass.copyWith(
        borderGradient: const LinearGradient(colors: [red, blue]),
      );
      expect(withGradient.toJson(), glass.toJson());
    });

    test('lerp blends numbers and colours', () {
      final mid = TapformGlassStyle.lerp(
        const TapformGlassStyle(blurSigma: 0, tint: red),
        const TapformGlassStyle(blurSigma: 20, tint: blue),
        0.5,
      )!;
      expect(mid.blurSigma, 10);
      expect(mid.tint, Color.lerp(red, blue, 0.5));
    });

    test('values are bounded', () {
      expect(() => TapformGlassStyle(opacity: 2), throwsAssertionError);
      expect(
        () => TapformGlassStyle.fromJson({'blurSigma': -1}),
        throwsA(isA<TapformStyleFormatException>()),
      );
    });
  });

  group('TapformButtonThemeData', () {
    test('JSON round-trips through the components theme', () {
      const theme = TapformComponentsTheme(
        button: TapformButtonThemeData(
          style: TapformButtonStyle(shape: TapformButtonShape.rounded),
          sizes: {
            TapformButtonSize.extraLarge: TapformButtonStyle(minHeight: 72),
          },
          variants: {
            TapformButtonVariant.glass: TapformButtonStyle(
              glass: TapformGlassStyle(blurSigma: 6),
            ),
          },
          customVariants: {
            'danger': TapformButtonStyle(backgroundColor: red),
          },
          motion: TapformButtonMotion(pressScale: 0.97),
        ),
      );
      expect(
        roundTrip(TapformComponentsTheme.fromJson, theme.toJson()),
        theme,
      );
    });

    test('copyWith replaces given properties', () {
      const theme = TapformButtonThemeData(
        motion: TapformButtonMotion(pressScale: 0.9),
      );
      final copy = theme.copyWith(
        style: const TapformButtonStyle(borderRadius: 3),
      );
      expect(copy.motion, theme.motion);
      expect(copy.style!.borderRadius, 3);
    });
  });
}
