import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../button/core/button_shape.dart' show SquircleBorder;
import '../../button/painting/button_backgrounds.dart'
    show paintOuterShadows, withGradientTransform;
import '../tapform_text_field_types.dart';

// Input borders used by the field renderer. Internal.
//
// `InputDecorator` paints the fill inside `getOuterPath` first and then calls
// `paint`, without clipping. These borders paint outer shadows (clipped to
// the outside of the shape, so they never darken the fill), inner shadows
// (clipped to the inside, over the fill and under the text) and the stroke.
// `InputDecorator` animates between two borders with `ShapeBorder.lerp`, so
// both classes interpolate their shadows as well as their sides.

/// Corner radius, in logical pixels, of each rounded [TapformTextFieldShape].
double? shapeRadius(TapformTextFieldShape shape) => switch (shape) {
      TapformTextFieldShape.square => 0,
      TapformTextFieldShape.smallRounded => 4,
      TapformTextFieldShape.mediumRounded => 8,
      TapformTextFieldShape.largeRounded => 16,
      TapformTextFieldShape.extraRounded => 24,
      TapformTextFieldShape.pill => null,
      TapformTextFieldShape.squircle => 12,
    };

/// The geometry for [shape], with [radius] overriding its corners.
OutlinedBorder fieldShape(TapformTextFieldShape shape, BorderRadius? radius) {
  return switch (shape) {
    TapformTextFieldShape.pill => const StadiumBorder(),
    TapformTextFieldShape.squircle =>
      SquircleBorder(radius: radius?.topLeft.x ?? shapeRadius(shape)!),
    _ => RoundedRectangleBorder(
        borderRadius: radius ?? BorderRadius.circular(shapeRadius(shape) ?? 0),
      ),
  };
}

/// The radius of [shape] as a [BorderRadius], or `null` when it cannot be
/// expressed as one (pill and squircle), in which case a notched
/// [OutlineInputBorder] cannot draw it.
BorderRadius? notchableRadius(
  TapformTextFieldShape shape,
  BorderRadius? radius,
) {
  if (shape == TapformTextFieldShape.pill ||
      shape == TapformTextFieldShape.squircle) {
    return null;
  }
  return radius ?? BorderRadius.circular(shapeRadius(shape) ?? 0);
}

/// A side of [width] in [color], or [BorderSide.none] when the border should
/// not be drawn. (A zero-width [BorderSide] would draw a hairline.)
BorderSide fieldSide(Color color, double width) => width <= 0 || color.a == 0
    ? BorderSide.none
    : BorderSide(color: color, width: width);

void _paintInnerShadows(
  Canvas canvas,
  Rect rect,
  ShapeBorder shape,
  List<BoxShadow> shadows,
  TextDirection? textDirection,
) {
  if (shadows.isEmpty) return;
  final outline = shape.getOuterPath(rect, textDirection: textDirection);
  canvas
    ..save()
    ..clipPath(outline);
  for (final shadow in shadows) {
    final extent = shadow.blurRadius * 2 +
        math.max(shadow.offset.dx.abs(), shadow.offset.dy.abs()) +
        shadow.spreadRadius.abs() +
        1;
    final hole = shape.getOuterPath(
      rect.shift(shadow.offset).deflate(shadow.spreadRadius),
      textDirection: textDirection,
    );
    final frame = Path.combine(
      PathOperation.difference,
      Path()..addRect(rect.inflate(extent)),
      hole,
    );
    canvas.drawPath(
      frame,
      Paint()
        ..color = shadow.color
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, shadow.blurSigma),
    );
  }
  canvas.restore();
}

/// A non-notched border of any [OutlinedBorder] geometry, with outer and
/// inner shadows. The label floats inside the field, as with a filled
/// field.
class FieldShapeBorder extends InputBorder {
  /// Creates the border.
  const FieldShapeBorder({
    required this.shape,
    super.borderSide = BorderSide.none,
    this.shadows = const [],
    this.innerShadows = const [],
  });

  /// The geometry; its own side is ignored.
  final OutlinedBorder shape;

  /// Shadows painted outside the shape.
  final List<BoxShadow> shadows;

  /// Shadows painted inside the shape, over the fill.
  final List<BoxShadow> innerShadows;

  OutlinedBorder get _stroked => shape.copyWith(side: borderSide);

  @override
  bool get isOutline => false;

  @override
  FieldShapeBorder copyWith({
    BorderSide? borderSide,
    OutlinedBorder? shape,
    List<BoxShadow>? shadows,
    List<BoxShadow>? innerShadows,
  }) {
    return FieldShapeBorder(
      shape: shape ?? this.shape,
      borderSide: borderSide ?? this.borderSide,
      shadows: shadows ?? this.shadows,
      innerShadows: innerShadows ?? this.innerShadows,
    );
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(borderSide.width);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _stroked.getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      shape.getOuterPath(rect, textDirection: textDirection);

  @override
  FieldShapeBorder scale(double t) => FieldShapeBorder(
        shape: shape.scale(t) as OutlinedBorder,
        borderSide: borderSide.scale(t),
        shadows: [for (final s in shadows) s.scale(t)],
        innerShadows: [for (final s in innerShadows) s.scale(t)],
      );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is FieldShapeBorder) return _lerp(a, this, t);
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is FieldShapeBorder) return _lerp(this, b, t);
    return super.lerpTo(b, t);
  }

  static FieldShapeBorder _lerp(
    FieldShapeBorder a,
    FieldShapeBorder b,
    double t,
  ) {
    return FieldShapeBorder(
      shape: OutlinedBorder.lerp(a.shape, b.shape, t) ?? b.shape,
      borderSide: BorderSide.lerp(a.borderSide, b.borderSide, t),
      shadows: BoxShadow.lerpList(a.shadows, b.shadows, t) ?? const [],
      innerShadows:
          BoxShadow.lerpList(a.innerShadows, b.innerShadows, t) ?? const [],
    );
  }

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    paintOuterShadows(canvas, rect, shape, shadows, textDirection);
    _paintInnerShadows(canvas, rect, shape, innerShadows, textDirection);
    if (borderSide.style != BorderStyle.none && borderSide.width > 0) {
      _stroked.paint(canvas, rect, textDirection: textDirection);
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FieldShapeBorder &&
        other.shape == shape &&
        other.borderSide == borderSide &&
        _listEquals(other.shadows, shadows) &&
        _listEquals(other.innerShadows, innerShadows);
  }

  @override
  int get hashCode => Object.hash(
        shape,
        borderSide,
        Object.hashAll(shadows),
        Object.hashAll(innerShadows),
      );
}

/// A Material outlined (notched) border that can also paint outer shadows,
/// for the focus glow and shadows of outlined fields.
class GlowOutlineInputBorder extends OutlineInputBorder {
  /// Creates the border.
  const GlowOutlineInputBorder({
    super.borderSide,
    super.borderRadius,
    super.gapPadding,
    this.shadows = const [],
  });

  /// Shadows painted outside the border.
  final List<BoxShadow> shadows;

  @override
  GlowOutlineInputBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
    List<BoxShadow>? shadows,
  }) {
    return GlowOutlineInputBorder(
      borderSide: borderSide ?? this.borderSide,
      borderRadius: borderRadius ?? this.borderRadius,
      gapPadding: gapPadding ?? this.gapPadding,
      shadows: shadows ?? this.shadows,
    );
  }

  @override
  GlowOutlineInputBorder scale(double t) => GlowOutlineInputBorder(
        borderSide: borderSide.scale(t),
        borderRadius: borderRadius * t,
        gapPadding: gapPadding * t,
        shadows: [for (final s in shadows) s.scale(t)],
      );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is OutlineInputBorder) {
      final from = a is GlowOutlineInputBorder ? a.shadows : <BoxShadow>[];
      return GlowOutlineInputBorder(
        borderRadius: BorderRadius.lerp(a.borderRadius, borderRadius, t)!,
        borderSide: BorderSide.lerp(a.borderSide, borderSide, t),
        gapPadding: outlineGapLerp(a.gapPadding, gapPadding, t),
        shadows: BoxShadow.lerpList(from, shadows, t) ?? const [],
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is OutlineInputBorder) {
      final to = b is GlowOutlineInputBorder ? b.shadows : <BoxShadow>[];
      return GlowOutlineInputBorder(
        borderRadius: BorderRadius.lerp(borderRadius, b.borderRadius, t)!,
        borderSide: BorderSide.lerp(borderSide, b.borderSide, t),
        gapPadding: outlineGapLerp(gapPadding, b.gapPadding, t),
        shadows: BoxShadow.lerpList(shadows, to, t) ?? const [],
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    paintOuterShadows(
      canvas,
      rect,
      RoundedRectangleBorder(borderRadius: borderRadius),
      shadows,
      textDirection,
    );
    if (borderSide.style == BorderStyle.none || borderSide.width <= 0) return;
    super.paint(
      canvas,
      rect,
      gapStart: gapStart,
      gapExtent: gapExtent,
      gapPercentage: gapPercentage,
      textDirection: textDirection,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GlowOutlineInputBorder &&
      super == other &&
      _listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(super.hashCode, Object.hashAll(shadows));
}

/// Interpolates the notch gap padding.
double outlineGapLerp(double a, double b, double t) => a + (b - a) * t;

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Paints a gradient (or a solid colour given as a two-stop gradient)
/// stroke inside [shape], optionally rotated by [rotation] (in turns, from 0
/// to 1). Repaints with [rotation] without rebuilding the field.
class GradientStrokePainter extends CustomPainter {
  /// Creates the painter.
  GradientStrokePainter({
    required this.shape,
    required this.gradient,
    required this.width,
    required this.textDirection,
    this.rotation,
  }) : super(repaint: rotation);

  /// The field's geometry.
  final OutlinedBorder shape;

  /// The stroke's gradient.
  final Gradient gradient;

  /// The stroke width; 0 paints nothing.
  final double width;

  /// Text direction, for directional gradients and shapes.
  final TextDirection textDirection;

  /// Rotation in turns, or `null` for none.
  final Animation<double>? rotation;

  @override
  void paint(Canvas canvas, Size size) {
    if (width <= 0) return;
    final rect = Offset.zero & size;
    final strokeRect = rect.deflate(width / 2);
    final turns = rotation?.value ?? 0;
    final shader = (turns == 0
            ? gradient
            : withGradientTransform(
                gradient,
                GradientRotation(turns * 2 * math.pi),
              ))
        .createShader(rect, textDirection: textDirection);
    canvas.drawPath(
      shape.getOuterPath(strokeRect, textDirection: textDirection),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..shader = shader,
    );
  }

  @override
  bool shouldRepaint(GradientStrokePainter oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.gradient != gradient ||
      oldDelegate.width != width ||
      oldDelegate.textDirection != textDirection ||
      oldDelegate.rotation != rotation;
}

/// A gradient that paints [color] everywhere, so solid and gradient strokes
/// can be interpolated.
Gradient solidGradient(Color color) => LinearGradient(colors: [color, color]);
