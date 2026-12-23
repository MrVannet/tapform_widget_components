import 'dart:ui' as ui;

import 'package:flutter/material.dart';

// Background layers for buttons whose fill is not a plain colour. Internal.
//
// They are installed with `ButtonStyle.backgroundBuilder`, which places them
// inside the button's Material, behind the content. Material paints ink
// (hover, focus and press highlights) before its child, so:
//
// * the gradient is painted with `Ink`, which joins the ink layer, so the
//   highlights added later are painted over it;
// * the glass layers are translucent, so the highlights show through them;
// * custom shadows are painted only outside the shape, never over the ink.

/// Paints [shadows] outside [shape] only, like CSS box shadows, so they never
/// darken a translucent fill or cover the button's highlights.
class OuterShadowPainter extends CustomPainter {
  /// Creates the painter.
  const OuterShadowPainter({
    required this.shape,
    required this.shadows,
    required this.textDirection,
  });

  /// The button's shape.
  final ShapeBorder shape;

  /// The shadows to paint.
  final List<BoxShadow> shadows;

  /// Text direction, for directional shapes.
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) => paintOuterShadows(
        canvas,
        Offset.zero & size,
        shape,
        shadows,
        textDirection,
      );

  @override
  bool shouldRepaint(OuterShadowPainter oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.textDirection != textDirection ||
      !_listEquals(oldDelegate.shadows, shadows);
}

/// Paints [shadows] for [shape] laid out in [rect], outside the shape only,
/// so they never darken a translucent fill. Internal; shared with the text
/// field borders.
void paintOuterShadows(
  Canvas canvas,
  Rect rect,
  ShapeBorder shape,
  List<BoxShadow> shadows,
  TextDirection? textDirection,
) {
  if (shadows.isEmpty) return;
  final outline = shape.getOuterPath(rect, textDirection: textDirection);
  var extent = 0.0;
  for (final shadow in shadows) {
    extent = [
      extent,
      shadow.blurRadius * 2 + shadow.spreadRadius.abs(),
      shadow.offset.dx.abs() + shadow.blurRadius * 2,
      shadow.offset.dy.abs() + shadow.blurRadius * 2,
    ].reduce((a, b) => a > b ? a : b);
  }
  final outside = Path.combine(
    PathOperation.difference,
    Path()..addRect(rect.inflate(extent + 1)),
    outline,
  );
  canvas
    ..save()
    ..clipPath(outside);
  for (final shadow in shadows) {
    final shadowRect = rect.shift(shadow.offset).inflate(shadow.spreadRadius);
    canvas.drawPath(
      shape.getOuterPath(shadowRect, textDirection: textDirection),
      shadow.toPaint(),
    );
  }
  canvas.restore();
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Wraps [child] with the outer shadow painter when [shadows] is not empty.
Widget withOuterShadows({
  required BuildContext context,
  required ShapeBorder shape,
  required List<BoxShadow>? shadows,
  required Widget child,
}) {
  if (shadows == null || shadows.isEmpty) return child;
  return CustomPaint(
    painter: OuterShadowPainter(
      shape: shape,
      shadows: shadows,
      textDirection: Directionality.of(context),
    ),
    child: child,
  );
}

/// The gradient fill of a gradient button.
Widget gradientBackground({
  required BuildContext context,
  required Set<WidgetState> states,
  required ShapeBorder shape,
  required Gradient gradient,
  required Color disabledColor,
  required List<BoxShadow>? shadows,
  required Widget? child,
}) {
  final disabled = states.contains(WidgetState.disabled);
  return withOuterShadows(
    context: context,
    shape: shape,
    shadows: disabled ? null : shadows,
    child: Ink(
      decoration: ShapeDecoration(
        shape: shape,
        gradient: disabled ? null : gradient,
        color: disabled ? disabledColor : null,
      ),
      child: child,
    ),
  );
}

/// Resolved settings of the glass appearance. Internal.
@immutable
class GlassLayers {
  /// Creates resolved glass settings.
  const GlassLayers({
    required this.blurSigma,
    required this.tint,
    required this.highlightColor,
    required this.borderGradient,
    required this.innerShadowColor,
    required this.fallbackColor,
    required this.useFallback,
  });

  /// Blur strength.
  final double blurSigma;

  /// Tint colour, with its opacity applied.
  final Color tint;

  /// Highlight colour.
  final Color highlightColor;

  /// Specular border gradient.
  final Gradient borderGradient;

  /// Inner shadow colour, or null for none.
  final Color? innerShadowColor;

  /// Opaque fallback colour.
  final Color fallbackColor;

  /// Whether to draw the fallback.
  final bool useFallback;
}

/// The layered background of a glass button.
Widget glassBackground({
  required BuildContext context,
  required Set<WidgetState> states,
  required ShapeBorder shape,
  required GlassLayers glass,
  required List<BoxShadow>? shadows,
  required Widget? child,
}) {
  final disabled = states.contains(WidgetState.disabled);
  final textDirection = Directionality.of(context);
  final Widget fill;
  if (glass.useFallback) {
    fill = ColoredBox(
      color: disabled
          ? glass.fallbackColor.withValues(alpha: glass.fallbackColor.a * 0.5)
          : glass.fallbackColor,
    );
  } else {
    final tint = disabled
        ? glass.tint.withValues(alpha: glass.tint.a * 0.5)
        : glass.tint;
    fill = glass.blurSigma > 0
        ? BackdropFilter(
            filter: ui.ImageFilter.blur(
              sigmaX: glass.blurSigma,
              sigmaY: glass.blurSigma,
            ),
            child: ColoredBox(color: tint),
          )
        : ColoredBox(color: tint);
  }
  return withOuterShadows(
    context: context,
    shape: shape,
    shadows: disabled ? null : shadows,
    child: ClipPath(
      clipper: ShapeBorderClipper(shape: shape, textDirection: textDirection),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(child: fill),
          if (!glass.useFallback)
            Positioned.fill(
              child: CustomPaint(
                painter: GlassHighlightPainter(
                  shape: shape,
                  highlightColor: glass.highlightColor
                      .withValues(alpha: disabled ? 0.5 : 1),
                  borderGradient: glass.borderGradient,
                  innerShadowColor: glass.innerShadowColor,
                  textDirection: textDirection,
                ),
              ),
            ),
          if (child != null) child,
        ],
      ),
    ),
  );
}

/// Paints the soft top highlight, optional inner shadow and specular border
/// of the glass appearance.
class GlassHighlightPainter extends CustomPainter {
  /// Creates the painter.
  const GlassHighlightPainter({
    required this.shape,
    required this.highlightColor,
    required this.borderGradient,
    required this.innerShadowColor,
    required this.textDirection,
  });

  /// The button's shape.
  final ShapeBorder shape;

  /// Colour of the top highlight.
  final Color highlightColor;

  /// Gradient of the specular border.
  final Gradient borderGradient;

  /// Colour of the inner shadow, or null for none.
  final Color? innerShadowColor;

  /// Text direction, for directional shapes and gradients.
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = shape.getOuterPath(rect, textDirection: textDirection);

    // A soft sheen over the top half.
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.center,
          colors: [
            highlightColor.withValues(alpha: highlightColor.a * 0.28),
            highlightColor.withValues(alpha: 0),
          ],
        ).createShader(rect, textDirection: textDirection),
    );

    final innerShadow = innerShadowColor;
    if (innerShadow != null) {
      canvas
        ..save()
        ..clipPath(path)
        ..drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 6
            ..color = innerShadow
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        )
        ..restore();
    }

    // The specular border, inset so the stroke stays inside the clip.
    final borderRect = rect.deflate(0.5);
    canvas.drawPath(
      shape.getOuterPath(borderRect, textDirection: textDirection),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = borderGradient.createShader(
          borderRect,
          textDirection: textDirection,
        ),
    );
  }

  @override
  bool shouldRepaint(GlassHighlightPainter oldDelegate) =>
      oldDelegate.shape != shape ||
      oldDelegate.highlightColor != highlightColor ||
      oldDelegate.borderGradient != borderGradient ||
      oldDelegate.innerShadowColor != innerShadowColor ||
      oldDelegate.textDirection != textDirection;
}

/// The default specular border gradient for [highlight].
Gradient defaultGlassBorderGradient(Color highlight) => LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        highlight.withValues(alpha: highlight.a * 0.7),
        highlight.withValues(alpha: highlight.a * 0.12),
        highlight.withValues(alpha: highlight.a * 0.35),
      ],
      stops: const [0, 0.55, 1],
    );

/// Returns [gradient] with [transform] applied, for the animated gradient.
/// Gradients other than linear, radial and sweep are returned unchanged.
Gradient withGradientTransform(Gradient gradient, GradientTransform transform) {
  return switch (gradient) {
    final LinearGradient g => LinearGradient(
        begin: g.begin,
        end: g.end,
        colors: g.colors,
        stops: g.stops,
        tileMode: g.tileMode,
        transform: transform,
      ),
    final RadialGradient g => RadialGradient(
        center: g.center,
        radius: g.radius,
        colors: g.colors,
        stops: g.stops,
        tileMode: g.tileMode,
        focal: g.focal,
        focalRadius: g.focalRadius,
        transform: transform,
      ),
    final SweepGradient g => SweepGradient(
        center: g.center,
        startAngle: g.startAngle,
        endAngle: g.endAngle,
        colors: g.colors,
        stops: g.stops,
        tileMode: g.tileMode,
        transform: transform,
      ),
    _ => gradient,
  };
}

/// WCAG contrast ratio between two opaque colours, from 1 to 21.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// The lowest contrast of [foreground] against any colour of [gradient].
double minContrastOver(Gradient gradient, Color foreground) {
  var lowest = double.infinity;
  for (final color in gradient.colors) {
    final ratio = contrastRatio(color.withValues(alpha: 1), foreground);
    if (ratio < lowest) lowest = ratio;
  }
  return lowest;
}

/// Picks white or near-black, whichever stays more readable across every
/// colour of [gradient].
Color readableForegroundOver(Gradient gradient) {
  const light = Color(0xFFFFFFFF);
  const dark = Color(0xFF111111);
  return minContrastOver(gradient, light) >= minContrastOver(gradient, dark)
      ? light
      : dark;
}
