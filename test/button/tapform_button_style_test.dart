import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapform_widget_components/tapform_widget_components.dart';

void main() {
  const red = Color(0xFFFF0000);
  const blue = Color(0xFF0000FF);

  group('TapformButtonStyle', () {
    test('copyWith replaces only given properties', () {
      const style = TapformButtonStyle(backgroundColor: red, borderRadius: 4);
      final copy = style.copyWith(borderRadius: 8);
      expect(copy.backgroundColor, red);
      expect(copy.borderRadius, 8);
    });

    test('merge lets non-null values of the other style win', () {
      const base = TapformButtonStyle(
        backgroundColor: red,
        borderRadius: 4,
        textStyle: TextStyle(fontSize: 12, letterSpacing: 1),
      );
      const over = TapformButtonStyle(
        backgroundColor: blue,
        textStyle: TextStyle(fontSize: 20),
      );
      final merged = base.merge(over);
      expect(merged.backgroundColor, blue);
      expect(merged.borderRadius, 4);
      expect(merged.textStyle!.fontSize, 20);
      expect(merged.textStyle!.letterSpacing, 1);
    });

    test('merge(null) returns the same style', () {
      const style = TapformButtonStyle(borderRadius: 4);
      expect(identical(style.merge(null), style), isTrue);
    });

    test('equality and hashCode compare all properties', () {
      const a =
          TapformButtonStyle(backgroundColor: red, padding: EdgeInsets.all(4));
      const b =
          TapformButtonStyle(backgroundColor: red, padding: EdgeInsets.all(4));
      const c =
          TapformButtonStyle(backgroundColor: blue, padding: EdgeInsets.all(4));
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
    });

    test('lerp interpolates values present on both sides', () {
      const a = TapformButtonStyle(borderRadius: 0, backgroundColor: red);
      const b = TapformButtonStyle(borderRadius: 10, backgroundColor: blue);
      final mid = TapformButtonStyle.lerp(a, b, 0.5)!;
      expect(mid.borderRadius, 5);
      expect(mid.backgroundColor, Color.lerp(red, blue, 0.5));
      expect(TapformButtonStyle.lerp(a, b, 0), a);
      expect(TapformButtonStyle.lerp(a, b, 1), b);
    });

    test('lerp switches one-sided values at the midpoint', () {
      const a = TapformButtonStyle(backgroundColor: red);
      const b = TapformButtonStyle(borderRadius: 10);
      expect(TapformButtonStyle.lerp(a, b, 0.4)!.backgroundColor, red);
      expect(TapformButtonStyle.lerp(a, b, 0.4)!.borderRadius, isNull);
      expect(TapformButtonStyle.lerp(a, b, 0.6)!.backgroundColor, isNull);
      expect(TapformButtonStyle.lerp(a, b, 0.6)!.borderRadius, 10);
      expect(TapformButtonStyle.lerp(null, b, 0.4), isNull);
      expect(TapformButtonStyle.lerp(null, b, 0.6), b);
    });
  });

  group('TapformTextFieldStyle', () {
    test('merge, copyWith and equality', () {
      const base = TapformTextFieldStyle(borderColor: red, borderRadius: 4);
      final merged = base.merge(const TapformTextFieldStyle(borderColor: blue));
      expect(merged,
          const TapformTextFieldStyle(borderColor: blue, borderRadius: 4));
      expect(base.copyWith(borderRadius: 8).borderRadius, 8);
    });

    test('hasBorderConfiguration reflects border properties only', () {
      expect(const TapformTextFieldStyle().hasBorderConfiguration, isFalse);
      expect(
        const TapformTextFieldStyle(fillColor: red).hasBorderConfiguration,
        isFalse,
      );
      expect(
        const TapformTextFieldStyle(borderWidth: 2).hasBorderConfiguration,
        isTrue,
      );
    });

    test('lerp interpolates every property present on both sides', () {
      const a = TapformTextFieldStyle(
        borderRadius: 0,
        borderColor: red,
        focusedBorderColor: red,
        errorColor: red,
        disabledBorderColor: red,
        borderWidth: 0,
        focusedBorderWidth: 0,
        fillColor: red,
        disabledFillColor: red,
        contentPadding: EdgeInsets.zero,
        textStyle: TextStyle(fontSize: 10),
        labelStyle: TextStyle(fontSize: 10),
        hintStyle: TextStyle(fontSize: 10),
        helperStyle: TextStyle(fontSize: 10),
        iconColor: red,
        cursorColor: red,
      );
      const b = TapformTextFieldStyle(
        borderRadius: 10,
        borderColor: blue,
        focusedBorderColor: blue,
        errorColor: blue,
        disabledBorderColor: blue,
        borderWidth: 2,
        focusedBorderWidth: 4,
        fillColor: blue,
        disabledFillColor: blue,
        contentPadding: EdgeInsets.all(10),
        textStyle: TextStyle(fontSize: 20),
        labelStyle: TextStyle(fontSize: 20),
        hintStyle: TextStyle(fontSize: 20),
        helperStyle: TextStyle(fontSize: 20),
        iconColor: blue,
        cursorColor: blue,
      );
      final mid = TapformTextFieldStyle.lerp(a, b, 0.5)!;
      final purple = Color.lerp(red, blue, 0.5);
      expect(mid.borderRadius, 5);
      expect(mid.focusedBorderWidth, 2);
      expect(mid.contentPadding, const EdgeInsets.all(5));
      expect(mid.textStyle!.fontSize, 15);
      expect(mid.helperStyle!.fontSize, 15);
      for (final color in [
        mid.borderColor,
        mid.focusedBorderColor,
        mid.errorColor,
        mid.disabledBorderColor,
        mid.fillColor,
        mid.disabledFillColor,
        mid.iconColor,
        mid.cursorColor,
      ]) {
        expect(color, purple);
      }
      expect(TapformTextFieldStyle.lerp(null, b, 0.7), b);
    });

    test('lerp switches borderType at the midpoint', () {
      const a =
          TapformTextFieldStyle(borderType: TapformInputBorderType.outline);
      const b =
          TapformTextFieldStyle(borderType: TapformInputBorderType.underline);
      expect(
        TapformTextFieldStyle.lerp(a, b, 0.4)!.borderType,
        TapformInputBorderType.outline,
      );
      expect(
        TapformTextFieldStyle.lerp(a, b, 0.6)!.borderType,
        TapformInputBorderType.underline,
      );
    });
  });
}
