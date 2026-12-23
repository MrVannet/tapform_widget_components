import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../config/json_reader.dart';
import '../config/lerp.dart';

/// Settings of the translucent "glass" appearance
/// (`TapformButtonVariant.glass`).
///
/// The glass look blurs what is behind the button with a `BackdropFilter`
/// clipped to the button's shape, tints it, adds a soft highlight and a
/// specular (light-catching) border. It is inspired by iOS materials; it is
/// drawn with Flutter's own rendering and does not reproduce Apple's native
/// Liquid Glass exactly.
///
/// Every property is optional; `null` uses the default documented on it.
///
/// **Fallback.** When [useFallback] is `true`, or the platform asks for high
/// contrast (`MediaQuery.highContrast`), the button is drawn opaque with
/// [fallbackColor] and no blur, for readability.
///
/// **Cost.** Each glass button adds one backdrop blur. Prefer a handful of
/// glass buttons over many in a scrolling list, or set [useFallback].
@immutable
class TapformGlassStyle {
  /// Creates glass settings. All properties default to `null`.
  const TapformGlassStyle({
    this.blurSigma,
    this.opacity,
    this.tint,
    this.highlightColor,
    this.borderGradient,
    this.innerShadowColor,
    this.fallbackColor,
    this.useFallback,
  })  : assert(blurSigma == null || blurSigma >= 0, 'blurSigma must be >= 0'),
        assert(
          opacity == null || (opacity >= 0 && opacity <= 1),
          'opacity must be between 0 and 1',
        );

  /// Parses glass settings from a decoded JSON object.
  ///
  /// Accepts `blurSigma` (0–50), `opacity` (0–1), `useFallback` (boolean)
  /// and the colours `tint`, `highlightColor`, `innerShadowColor` and
  /// `fallbackColor`. [borderGradient] can only be set from Dart.
  ///
  /// Throws `TapformStyleFormatException` on the first invalid or unknown
  /// value.
  factory TapformGlassStyle.fromJson(Map<String, Object?> json) =>
      parseGlassStyle(JsonReader.root(json));

  /// Strength of the background blur. Defaults to 12. 0 turns the blur off.
  final double? blurSigma;

  /// Opacity of the [tint] layer, from 0 to 1. Defaults to 0.3 in light mode
  /// and 0.2 in dark mode.
  final double? opacity;

  /// Colour of the tint layer. Defaults to the `ColorScheme.surface`.
  final Color? tint;

  /// Colour of the soft top highlight and the default specular border.
  /// Defaults to white.
  final Color? highlightColor;

  /// Gradient of the 1-pixel specular border. Defaults to [highlightColor]
  /// fading from the top-left corner to the bottom-right.
  final Gradient? borderGradient;

  /// Colour of a soft shadow along the inside edge. Defaults to none.
  final Color? innerShadowColor;

  /// Opaque colour used instead of the glass effect when the fallback is
  /// active. Defaults to `ColorScheme.surfaceContainerHigh`.
  final Color? fallbackColor;

  /// Whether to draw the opaque fallback instead of the glass effect.
  /// Defaults to `false`; the fallback is also used when the platform asks
  /// for high contrast.
  final bool? useFallback;

  /// Returns a copy with the given properties replaced.
  TapformGlassStyle copyWith({
    double? blurSigma,
    double? opacity,
    Color? tint,
    Color? highlightColor,
    Gradient? borderGradient,
    Color? innerShadowColor,
    Color? fallbackColor,
    bool? useFallback,
  }) {
    return TapformGlassStyle(
      blurSigma: blurSigma ?? this.blurSigma,
      opacity: opacity ?? this.opacity,
      tint: tint ?? this.tint,
      highlightColor: highlightColor ?? this.highlightColor,
      borderGradient: borderGradient ?? this.borderGradient,
      innerShadowColor: innerShadowColor ?? this.innerShadowColor,
      fallbackColor: fallbackColor ?? this.fallbackColor,
      useFallback: useFallback ?? this.useFallback,
    );
  }

  /// Returns settings in which every non-null property of [other] wins.
  TapformGlassStyle merge(TapformGlassStyle? other) {
    if (other == null) return this;
    return copyWith(
      blurSigma: other.blurSigma,
      opacity: other.opacity,
      tint: other.tint,
      highlightColor: other.highlightColor,
      borderGradient: other.borderGradient,
      innerShadowColor: other.innerShadowColor,
      fallbackColor: other.fallbackColor,
      useFallback: other.useFallback,
    );
  }

  /// Interpolates two glass settings, for animated theme changes.
  static TapformGlassStyle? lerp(
    TapformGlassStyle? a,
    TapformGlassStyle? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    return TapformGlassStyle(
      blurSigma: lerpNullableDouble(a.blurSigma, b.blurSigma, t),
      opacity: lerpNullableDouble(a.opacity, b.opacity, t),
      tint: lerpColor(a.tint, b.tint, t),
      highlightColor: lerpColor(a.highlightColor, b.highlightColor, t),
      borderGradient: a.borderGradient == null || b.borderGradient == null
          ? lerpDiscrete(a.borderGradient, b.borderGradient, t)
          : Gradient.lerp(a.borderGradient, b.borderGradient, t),
      innerShadowColor: lerpColor(a.innerShadowColor, b.innerShadowColor, t),
      fallbackColor: lerpColor(a.fallbackColor, b.fallbackColor, t),
      useFallback: lerpDiscrete(a.useFallback, b.useFallback, t),
    );
  }

  /// Encodes these settings as JSON accepted by [TapformGlassStyle.fromJson].
  ///
  /// [borderGradient] is not encoded, because JSON cannot describe
  /// gradients.
  Map<String, Object?> toJson() => {
        if (blurSigma != null) 'blurSigma': blurSigma,
        if (opacity != null) 'opacity': opacity,
        if (tint != null) 'tint': colorToJson(tint!),
        if (highlightColor != null)
          'highlightColor': colorToJson(highlightColor!),
        if (innerShadowColor != null)
          'innerShadowColor': colorToJson(innerShadowColor!),
        if (fallbackColor != null) 'fallbackColor': colorToJson(fallbackColor!),
        if (useFallback != null) 'useFallback': useFallback,
      };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TapformGlassStyle &&
        other.blurSigma == blurSigma &&
        other.opacity == opacity &&
        other.tint == tint &&
        other.highlightColor == highlightColor &&
        other.borderGradient == borderGradient &&
        other.innerShadowColor == innerShadowColor &&
        other.fallbackColor == fallbackColor &&
        other.useFallback == useFallback;
  }

  @override
  int get hashCode => Object.hash(
        blurSigma,
        opacity,
        tint,
        highlightColor,
        borderGradient,
        innerShadowColor,
        fallbackColor,
        useFallback,
      );

  @override
  String toString() => 'TapformGlassStyle(${toJson()}'
      '${borderGradient == null ? '' : ', borderGradient: $borderGradient'})';
}

/// Parses [TapformGlassStyle] from [reader]. Internal.
TapformGlassStyle parseGlassStyle(JsonReader reader) {
  reader.checkKeys(const {
    'blurSigma',
    'opacity',
    'tint',
    'highlightColor',
    'innerShadowColor',
    'fallbackColor',
    'useFallback',
  });
  return TapformGlassStyle(
    blurSigma: reader.number('blurSigma', min: 0, max: 50),
    opacity: reader.number('opacity', min: 0, max: 1),
    tint: reader.color('tint'),
    highlightColor: reader.color('highlightColor'),
    innerShadowColor: reader.color('innerShadowColor'),
    fallbackColor: reader.color('fallbackColor'),
    useFallback: reader.boolean('useFallback'),
  );
}
