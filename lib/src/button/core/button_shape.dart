import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/painting.dart';

import '../tapform_button_style.dart';
import '../tapform_button_types.dart';

/// Radius used by the rounded and squircle shapes when none is set.
const double defaultButtonRadius = 12;

/// Resolves the geometry of a button from [style]. Internal.
///
/// Returns `null` when nothing about the shape is configured, so the app's
/// Material button theme (or the Material 3 default) decides.
OutlinedBorder? resolveButtonShape(TapformButtonStyle style) {
  final custom = style.customShape;
  if (custom != null) return custom;
  final radius = style.borderRadius;
  final shape =
      style.shape ?? (radius != null ? TapformButtonShape.rounded : null);
  return switch (shape) {
    null => null,
    TapformButtonShape.square => const RoundedRectangleBorder(),
    TapformButtonShape.rounded => RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius ?? defaultButtonRadius),
      ),
    TapformButtonShape.squircle =>
      SquircleBorder(radius: radius ?? defaultButtonRadius),
    TapformButtonShape.stadium => const StadiumBorder(),
    TapformButtonShape.circle => const CircleBorder(),
  };
}

/// Continuous ("squircle") corners whose visual size matches a rounded
/// rectangle with the same [radius]. Internal.
///
/// Wraps [ContinuousRectangleBorder], whose corners look smaller than
/// circular corners of the same radius, and which draws stray marks on the
/// straight edges when its radius exceeds half the shortest side. This
/// border scales the radius to match and clamps it for each rectangle it
/// paints, so any radius is safe on any button size. It is also kept
/// through `copyWith` and shape animations.
class SquircleBorder extends OutlinedBorder {
  /// Creates a squircle border.
  const SquircleBorder({super.side, this.radius = defaultButtonRadius})
      : assert(radius >= 0);

  /// Visual corner size, comparable to a rounded rectangle's radius.
  final double radius;

  /// `ContinuousRectangleBorder` corners look about this much smaller than
  /// circular corners with the same radius.
  static const double _visualFactor = 2.3;

  /// The continuous border used for [rect], with the radius clamped so the
  /// straight edges never run backwards.
  ContinuousRectangleBorder borderFor(Rect rect) {
    final limit = math.max(0.0, (rect.shortestSide - side.width) / 2);
    return ContinuousRectangleBorder(
      side: side,
      borderRadius: BorderRadius.circular(
        math.min(radius * _visualFactor, limit),
      ),
    );
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.strokeInset);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      borderFor(rect).getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      borderFor(rect).getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) =>
      borderFor(rect).paint(canvas, rect, textDirection: textDirection);

  @override
  SquircleBorder copyWith({BorderSide? side, double? radius}) =>
      SquircleBorder(side: side ?? this.side, radius: radius ?? this.radius);

  @override
  ShapeBorder scale(double t) =>
      SquircleBorder(side: side.scale(t), radius: radius * t);

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is SquircleBorder) {
      return SquircleBorder(
        side: BorderSide.lerp(a.side, side, t),
        radius: lerpDouble(a.radius, radius, t)!,
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is SquircleBorder) {
      return SquircleBorder(
        side: BorderSide.lerp(side, b.side, t),
        radius: lerpDouble(radius, b.radius, t)!,
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  bool operator ==(Object other) =>
      other is SquircleBorder && other.side == side && other.radius == radius;

  @override
  int get hashCode => Object.hash(side, radius);

  @override
  String toString() => 'SquircleBorder($side, radius: $radius)';
}
