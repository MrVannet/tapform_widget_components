import 'dart:ui' show lerpDouble;

import 'package:flutter/painting.dart';

// Interpolation helpers shared by the style classes. Internal.
//
// When a value is null on exactly one side, these switch at t = 0.5 instead
// of blending with a default, so an inherited (null) value never fades
// through transparency or zero during an animated theme change.

/// Interpolates two nullable colours.
Color? lerpColor(Color? a, Color? b, double t) =>
    a == null || b == null ? _discrete(a, b, t) : Color.lerp(a, b, t);

/// Interpolates two nullable doubles.
double? lerpNullableDouble(double? a, double? b, double t) =>
    a == null || b == null ? _discrete(a, b, t) : lerpDouble(a, b, t);

/// Interpolates two nullable edge insets.
EdgeInsets? lerpEdgeInsets(EdgeInsets? a, EdgeInsets? b, double t) =>
    a == null || b == null ? _discrete(a, b, t) : EdgeInsets.lerp(a, b, t);

/// Interpolates two nullable text styles.
TextStyle? lerpTextStyle(TextStyle? a, TextStyle? b, double t) =>
    a == null || b == null || a.inherit != b.inherit
        ? _discrete(a, b, t)
        : TextStyle.lerp(a, b, t);

/// Switches from [a] to [b] at the midpoint.
T? lerpDiscrete<T>(T? a, T? b, double t) => _discrete(a, b, t);

T? _discrete<T>(T? a, T? b, double t) => t < 0.5 ? a : b;
