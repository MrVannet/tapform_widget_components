import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

void main() {
  const red = Color(0xFFFF0000);
  const blue = Color(0xFF0000FF);
  final purple = Color.lerp(red, blue, 0.5);

  group('TapformTextFieldStyle', () {
    test('merge, copyWith and equality', () {
      final base = TapformTextFieldStyle(
        borderColor: red,
        borderRadius: BorderRadius.circular(4),
      );
      final merged = base.merge(const TapformTextFieldStyle(borderColor: blue));
      expect(
        merged,
        TapformTextFieldStyle(
          borderColor: blue,
          borderRadius: BorderRadius.circular(4),
        ),
      );
      expect(merged.hashCode, isNot(base.hashCode));
      expect(
        base.copyWith(borderRadius: BorderRadius.circular(8)).borderRadius,
        BorderRadius.circular(8),
      );
      expect(base.merge(null), same(base));
    });

    test('merge combines state styles per state and per property', () {
      const a = TapformTextFieldStyle(
        states: {
          TapformFieldState.focused: TapformTextFieldStateStyle(
            borderColor: red,
            borderWidth: 2,
          ),
          TapformFieldState.error: TapformTextFieldStateStyle(textColor: red),
        },
      );
      const b = TapformTextFieldStyle(
        states: {
          TapformFieldState.focused: TapformTextFieldStateStyle(
            borderColor: blue,
          ),
        },
      );
      final merged = a.merge(b);
      expect(
        merged.states[TapformFieldState.focused],
        const TapformTextFieldStateStyle(borderColor: blue, borderWidth: 2),
      );
      expect(
        merged.states[TapformFieldState.error],
        const TapformTextFieldStateStyle(textColor: red),
      );
    });

    test('merge merges text styles instead of replacing them', () {
      const a = TapformTextFieldStyle(
        textStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
      );
      const b = TapformTextFieldStyle(textStyle: TextStyle(fontSize: 20));
      final merged = a.merge(b);
      expect(merged.textStyle!.fontSize, 20);
      expect(merged.textStyle!.fontWeight, FontWeight.w700);
    });

    test('lerp interpolates numeric and colour properties', () {
      final a = const TapformTextFieldStyle(
        borderRadius: BorderRadius.zero,
        borderColor: red,
        focusedBorderColor: red,
        errorColor: red,
        disabledBorderColor: red,
        backgroundColor: red,
        disabledBackgroundColor: red,
        borderWidth: 0,
        focusedBorderWidth: 0,
        contentPadding: EdgeInsets.zero,
        textStyle: TextStyle(fontSize: 10),
        helperStyle: TextStyle(fontSize: 10),
        iconColor: red,
        cursorColor: red,
        minHeight: 40,
      );
      final b = TapformTextFieldStyle(
        borderRadius: BorderRadius.circular(10),
        borderColor: blue,
        focusedBorderColor: blue,
        errorColor: blue,
        disabledBorderColor: blue,
        backgroundColor: blue,
        disabledBackgroundColor: blue,
        borderWidth: 2,
        focusedBorderWidth: 4,
        contentPadding: const EdgeInsets.all(10),
        textStyle: const TextStyle(fontSize: 20),
        helperStyle: const TextStyle(fontSize: 20),
        iconColor: blue,
        cursorColor: blue,
        minHeight: 60,
      );
      final mid = TapformTextFieldStyle.lerp(a, b, 0.5)!;
      expect(mid.borderRadius, BorderRadius.circular(5));
      expect(mid.focusedBorderWidth, 2);
      expect(mid.minHeight, 50);
      expect(mid.contentPadding, const EdgeInsets.all(5));
      expect(mid.textStyle!.fontSize, 15);
      expect(mid.helperStyle!.fontSize, 15);
      for (final color in [
        mid.borderColor,
        mid.focusedBorderColor,
        mid.errorColor,
        mid.disabledBorderColor,
        mid.backgroundColor,
        mid.disabledBackgroundColor,
        mid.iconColor,
        mid.cursorColor,
      ]) {
        expect(color, purple);
      }
      expect(TapformTextFieldStyle.lerp(null, b, 0.7), b);
      expect(TapformTextFieldStyle.lerp(null, null, 0.5), isNull);
    });

    test('lerp switches discrete values at the midpoint', () {
      const a = TapformTextFieldStyle(
        shape: TapformTextFieldShape.square,
        neumorphicInset: false,
      );
      const b = TapformTextFieldStyle(
        shape: TapformTextFieldShape.pill,
        neumorphicInset: true,
      );
      expect(
        TapformTextFieldStyle.lerp(a, b, 0.4)!.shape,
        TapformTextFieldShape.square,
      );
      expect(
        TapformTextFieldStyle.lerp(a, b, 0.6)!.shape,
        TapformTextFieldShape.pill,
      );
      expect(TapformTextFieldStyle.lerp(a, b, 0.6)!.neumorphicInset, isTrue);
    });

    test('lerp interpolates state styles', () {
      const a = TapformTextFieldStyle(
        states: {
          TapformFieldState.error: TapformTextFieldStateStyle(borderColor: red),
        },
      );
      const b = TapformTextFieldStyle(
        states: {
          TapformFieldState.error: TapformTextFieldStateStyle(
            borderColor: blue,
          ),
        },
      );
      expect(
        TapformTextFieldStyle.lerp(a, b, 0.5)!
            .states[TapformFieldState.error]!
            .borderColor,
        purple,
      );
    });

    test('JSON round trip keeps every JSON-representable property', () {
      final style = TapformTextFieldStyle.fromJson(const {
        'shape': 'largeRounded',
        'borderWidth': 1.5,
        'focusedBorderWidth': 2,
        'backgroundColor': '#FFEEEEEE',
        'borderColor': '#FF0000FF',
        'errorColor': '#FFB3261E',
        'contentPadding': {'horizontal': 12, 'vertical': 8},
        'minHeight': 44,
        'textStyle': {'fontSize': 15},
        'states': {
          'focused': {'borderColor': '#FFFF0000', 'borderWidth': 3},
        },
      });
      expect(style.shape, TapformTextFieldShape.largeRounded);
      expect(style.borderWidth, 1.5);
      expect(style.backgroundColor, const Color(0xFFEEEEEE));
      expect(
        style.contentPadding,
        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      );
      expect(style.textStyle!.fontSize, 15);
      expect(
        style.states[TapformFieldState.focused],
        const TapformTextFieldStateStyle(borderColor: red, borderWidth: 3),
      );
      expect(TapformTextFieldStyle.fromJson(style.toJson()), style);
    });

    test('borderRadius accepts a number or per-corner object', () {
      expect(
        TapformTextFieldStyle.fromJson(const {'borderRadius': 6}).borderRadius,
        BorderRadius.circular(6),
      );
      final corners = TapformTextFieldStyle.fromJson(const {
        'borderRadius': {'topLeft': 4, 'bottomRight': 12},
      });
      expect(
        corners.borderRadius,
        const BorderRadius.only(
          topLeft: Radius.circular(4),
          bottomRight: Radius.circular(12),
        ),
      );
      expect(TapformTextFieldStyle.fromJson(corners.toJson()), corners);
    });

    test('fromJson rejects unknown keys, states and invalid values', () {
      for (final json in <Map<String, Object?>>[
        {'unknown': 1},
        {'shape': 'hexagon'},
        {'borderWidth': -1},
        {
          'states': {'pressed': <String, Object?>{}},
        },
        {
          'borderRadius': {'top': 3},
        },
      ]) {
        expect(
          () => TapformTextFieldStyle.fromJson(json),
          throwsA(isA<TapformStyleFormatException>()),
          reason: '$json',
        );
      }
    });
  });

  group('TapformTextFieldMotion', () {
    test('fromJson parses and validates ranges', () {
      final motion = TapformTextFieldMotion.fromJson(const {
        'enableAnimation': true,
        'durationMs': 200,
        'curve': 'easeOut',
        'enableErrorShake': false,
        'gradientCycleMs': 4000,
      });
      expect(motion.duration, const Duration(milliseconds: 200));
      expect(motion.curve, Curves.easeOut);
      expect(motion.enableErrorShake, isFalse);
      expect(motion.gradientCycleDuration, const Duration(seconds: 4));
      expect(TapformTextFieldMotion.fromJson(motion.toJson()), motion);
      expect(
        () => TapformTextFieldMotion.fromJson(const {'durationMs': 5000}),
        throwsA(isA<TapformStyleFormatException>()),
      );
      expect(
        () => TapformTextFieldMotion.fromJson(const {'gradientCycleMs': 10}),
        throwsA(isA<TapformStyleFormatException>()),
      );
    });

    test('merge lets non-null values of the other win', () {
      const a = TapformTextFieldMotion(
        enableErrorShake: true,
        enableFocusGlow: true,
      );
      final merged = a.merge(const TapformTextFieldMotion(
        enableErrorShake: false,
      ));
      expect(merged.enableErrorShake, isFalse);
      expect(merged.enableFocusGlow, isTrue);
    });

    test('none disables every effect', () {
      const none = TapformTextFieldMotion.none;
      expect(none.enableAnimation, isFalse);
      expect(none.enableErrorShake, isFalse);
      expect(none.animateGradient, isFalse);
    });
  });

  group('TapformTextFieldThemeData', () {
    test('fromJson parses defaults, maps and motion', () {
      final theme = TapformTextFieldThemeData.fromJson(const {
        'variant': 'filled',
        'size': 'large',
        'style': {'shape': 'pill'},
        'sizes': {
          'small': {'minHeight': 36},
        },
        'variants': {
          'glass': {'borderWidth': 2},
        },
        'motion': {'enableErrorShake': false},
      });
      expect(theme.variant, TapformTextFieldVariant.filled);
      expect(theme.size, TapformTextFieldSize.large);
      expect(theme.style!.shape, TapformTextFieldShape.pill);
      expect(theme.sizes[TapformTextFieldSize.small]!.minHeight, 36);
      expect(theme.variants[TapformTextFieldVariant.glass]!.borderWidth, 2);
      expect(theme.motion!.enableErrorShake, isFalse);
      expect(TapformTextFieldThemeData.fromJson(theme.toJson()), theme);
    });

    test('fromJson rejects unknown sizes and variants', () {
      expect(
        () => TapformTextFieldThemeData.fromJson(const {
          'sizes': {'huge': <String, Object?>{}},
        }),
        throwsA(isA<TapformStyleFormatException>()),
      );
      expect(
        () => TapformTextFieldThemeData.fromJson(const {
          'variants': {'chrome': <String, Object?>{}},
        }),
        throwsA(isA<TapformStyleFormatException>()),
      );
    });

    test('lerp interpolates styles per map key', () {
      const a = TapformTextFieldThemeData(
        style: TapformTextFieldStyle(borderColor: red),
        sizes: {
          TapformTextFieldSize.small: TapformTextFieldStyle(minHeight: 30),
        },
      );
      const b = TapformTextFieldThemeData(
        style: TapformTextFieldStyle(borderColor: blue),
        sizes: {
          TapformTextFieldSize.small: TapformTextFieldStyle(minHeight: 40),
        },
      );
      final mid = TapformTextFieldThemeData.lerp(a, b, 0.5)!;
      expect(mid.style!.borderColor, purple);
      expect(mid.sizes[TapformTextFieldSize.small]!.minHeight, 35);
    });
  });
}
