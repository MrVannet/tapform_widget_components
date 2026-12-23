import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

import '../config/curves.dart';
import '../config/json_reader.dart';
import '../config/lerp.dart';

/// Motion settings of a `TapformButton`: state transitions, the press
/// animation and haptic feedback.
///
/// Every property is optional; a `null` property inherits from the next
/// layer (`TapformButtonThemeData.motion`, then `TapformComponentsTheme`'s
/// animation settings, then the defaults documented on each property).
///
/// When the platform asks to reduce motion (`MediaQuery.disableAnimations`),
/// transitions are instant and the press animation is off, whatever these
/// settings say.
@immutable
class TapformButtonMotion {
  /// Creates motion settings. All properties default to `null` (inherit).
  const TapformButtonMotion({
    this.duration,
    this.curve,
    this.pressScale,
    this.enableAnimation,
    this.enableHapticFeedback,
  }) : assert(
          pressScale == null || (pressScale >= 0.5 && pressScale <= 1),
          'pressScale must be between 0.5 and 1.',
        );

  /// Motion with every animation turned off.
  static const TapformButtonMotion none = TapformButtonMotion(
    enableAnimation: false,
  );

  /// Parses motion settings from a decoded JSON object.
  ///
  /// Accepts `durationMs` (integer, 0–2000), `curve` (one of `linear`,
  /// `easeIn`, `easeOut`, `easeInOut`, `easeOutCubic`, `fastOutSlowIn`,
  /// `easeOutBack`), `pressScale` (0.5–1), `enableAnimation` and
  /// `enableHapticFeedback` (booleans).
  ///
  /// Throws `TapformStyleFormatException` on the first invalid or unknown
  /// value.
  factory TapformButtonMotion.fromJson(Map<String, Object?> json) =>
      parseButtonMotion(JsonReader.root(json));

  /// Duration of colour, border, elevation, loading and press transitions.
  /// Defaults to `TapformComponentsTheme.animationDuration` (150 ms).
  final Duration? duration;

  /// Curve of those transitions. Defaults to
  /// `TapformComponentsTheme.animationCurve` (`Curves.easeInOut`).
  final Curve? curve;

  /// Scale of the button while pressed, from 0.5 to 1. Defaults to 0.96;
  /// 1 turns the press animation off.
  final double? pressScale;

  /// Whether the button animates at all. Defaults to `true`. When `false`,
  /// transitions are instant and there is no press animation.
  final bool? enableAnimation;

  /// Whether a light haptic tap is played when the button is activated.
  /// Defaults to `false`. Has no effect on platforms without haptics.
  final bool? enableHapticFeedback;

  /// Returns a copy with the given properties replaced.
  TapformButtonMotion copyWith({
    Duration? duration,
    Curve? curve,
    double? pressScale,
    bool? enableAnimation,
    bool? enableHapticFeedback,
  }) {
    return TapformButtonMotion(
      duration: duration ?? this.duration,
      curve: curve ?? this.curve,
      pressScale: pressScale ?? this.pressScale,
      enableAnimation: enableAnimation ?? this.enableAnimation,
      enableHapticFeedback: enableHapticFeedback ?? this.enableHapticFeedback,
    );
  }

  /// Returns settings in which every non-null property of [other] wins.
  TapformButtonMotion merge(TapformButtonMotion? other) {
    if (other == null) return this;
    return copyWith(
      duration: other.duration,
      curve: other.curve,
      pressScale: other.pressScale,
      enableAnimation: other.enableAnimation,
      enableHapticFeedback: other.enableHapticFeedback,
    );
  }

  /// Interpolates two motion settings. [pressScale] is interpolated; the
  /// other properties switch at `t = 0.5`.
  static TapformButtonMotion? lerp(
    TapformButtonMotion? a,
    TapformButtonMotion? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    return TapformButtonMotion(
      duration: lerpDiscrete(a.duration, b.duration, t),
      curve: lerpDiscrete(a.curve, b.curve, t),
      pressScale: lerpNullableDouble(a.pressScale, b.pressScale, t),
      enableAnimation: lerpDiscrete(a.enableAnimation, b.enableAnimation, t),
      enableHapticFeedback: lerpDiscrete(
        a.enableHapticFeedback,
        b.enableHapticFeedback,
        t,
      ),
    );
  }

  /// Encodes these settings as JSON accepted by
  /// [TapformButtonMotion.fromJson].
  ///
  /// Throws [UnsupportedError] if [curve] is not one that JSON can name.
  Map<String, Object?> toJson() => {
        if (duration != null) 'durationMs': duration!.inMilliseconds,
        if (curve != null) 'curve': curveToJson(curve!),
        if (pressScale != null) 'pressScale': pressScale,
        if (enableAnimation != null) 'enableAnimation': enableAnimation,
        if (enableHapticFeedback != null)
          'enableHapticFeedback': enableHapticFeedback,
      };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TapformButtonMotion &&
        other.duration == duration &&
        other.curve == curve &&
        other.pressScale == pressScale &&
        other.enableAnimation == enableAnimation &&
        other.enableHapticFeedback == enableHapticFeedback;
  }

  @override
  int get hashCode => Object.hash(
        duration,
        curve,
        pressScale,
        enableAnimation,
        enableHapticFeedback,
      );

  @override
  String toString() => 'TapformButtonMotion(duration: $duration, '
      'curve: $curve, pressScale: $pressScale, '
      'enableAnimation: $enableAnimation, '
      'enableHapticFeedback: $enableHapticFeedback)';
}

/// Parses [TapformButtonMotion] from [reader]. Internal.
TapformButtonMotion parseButtonMotion(JsonReader reader) {
  reader.checkKeys(const {
    'durationMs',
    'curve',
    'pressScale',
    'enableAnimation',
    'enableHapticFeedback',
  });
  final durationMs = reader.integer('durationMs', min: 0, max: 2000);
  return TapformButtonMotion(
    duration: durationMs == null ? null : Duration(milliseconds: durationMs),
    curve: reader.choice('curve', namedCurves),
    pressScale: reader.number('pressScale', min: 0.5, max: 1),
    enableAnimation: reader.boolean('enableAnimation'),
    enableHapticFeedback: reader.boolean('enableHapticFeedback'),
  );
}
