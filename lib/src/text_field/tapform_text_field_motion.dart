import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';

import '../config/curves.dart';
import '../config/json_reader.dart';
import '../config/lerp.dart';

/// Animation settings of a field.
///
/// Resolved per property from the field's `motion` (and its
/// `enableAnimation`, `animationDuration`, `animationCurve`,
/// `enableFocusGlow`, `enableErrorShake` and `enableHapticFeedback`
/// parameters), then `TapformTextFieldThemeData.motion`, then the package
/// defaults.
///
/// When the platform asks to reduce motion (`MediaQuery.disableAnimations`)
/// the package's own animations (shake, glow fade, gradient rotation, glass
/// highlight, counter, clear and check icons, growth of multi-line fields)
/// complete instantly or do not run. The border colour and floating-label
/// transitions inside Flutter's `InputDecorator` use Flutter's fixed
/// 167-millisecond duration and are not affected by these settings.
@immutable
class TapformTextFieldMotion {
  /// Creates motion settings. All properties default to `null` (inherit).
  const TapformTextFieldMotion({
    this.enableAnimation,
    this.duration,
    this.curve,
    this.enableFocusGlow,
    this.enableErrorShake,
    this.enableHapticFeedback,
    this.animateGradient,
    this.gradientCycleDuration,
  });

  /// Settings that turn every package animation and haptic off.
  static const TapformTextFieldMotion none = TapformTextFieldMotion(
    enableAnimation: false,
    enableFocusGlow: false,
    enableErrorShake: false,
    enableHapticFeedback: false,
    animateGradient: false,
  );

  /// Parses motion settings from a decoded JSON object.
  ///
  /// Accepts `enableAnimation`, `durationMs` (0 to 2000), `curve` (a name
  /// accepted by `TapformComponentsTheme.fromJson`), `enableFocusGlow`,
  /// `enableErrorShake`, `enableHapticFeedback`, `animateGradient` and
  /// `gradientCycleMs` (500 to 20000).
  ///
  /// Throws `TapformStyleFormatException` on the first invalid or unknown
  /// value.
  factory TapformTextFieldMotion.fromJson(Map<String, Object?> json) =>
      parseTextFieldMotion(JsonReader.root(json));

  /// Whether the package animates the field at all. Defaults to `true`.
  final bool? enableAnimation;

  /// Duration of the package's state transitions. Defaults to
  /// `TapformComponentsTheme.animationDuration` (150 milliseconds).
  final Duration? duration;

  /// Curve of the package's state transitions. Defaults to
  /// `TapformComponentsTheme.animationCurve`.
  final Curve? curve;

  /// Whether a soft glow surrounds the focused field. Defaults to `true`
  /// for the gradient, shadow and glass variants and `false` otherwise.
  final bool? enableFocusGlow;

  /// Whether the field shakes briefly when validation fails. Defaults to
  /// `true`. The shake runs when a validation produces an error (form
  /// submission, focus loss or an asynchronous result), never on ordinary
  /// rebuilds.
  final bool? enableErrorShake;

  /// Whether a light haptic accompanies validation errors, completed codes
  /// and quantity steps. Defaults to `false`.
  final bool? enableHapticFeedback;

  /// Whether the gradient border rotates slowly while the field has focus.
  /// Defaults to `false`. Never runs while the field is unfocused or motion
  /// is reduced.
  final bool? animateGradient;

  /// Time for one rotation of an animated gradient border. Defaults to
  /// 3 seconds.
  final Duration? gradientCycleDuration;

  /// Returns a copy with the given properties replaced.
  TapformTextFieldMotion copyWith({
    bool? enableAnimation,
    Duration? duration,
    Curve? curve,
    bool? enableFocusGlow,
    bool? enableErrorShake,
    bool? enableHapticFeedback,
    bool? animateGradient,
    Duration? gradientCycleDuration,
  }) {
    return TapformTextFieldMotion(
      enableAnimation: enableAnimation ?? this.enableAnimation,
      duration: duration ?? this.duration,
      curve: curve ?? this.curve,
      enableFocusGlow: enableFocusGlow ?? this.enableFocusGlow,
      enableErrorShake: enableErrorShake ?? this.enableErrorShake,
      enableHapticFeedback: enableHapticFeedback ?? this.enableHapticFeedback,
      animateGradient: animateGradient ?? this.animateGradient,
      gradientCycleDuration:
          gradientCycleDuration ?? this.gradientCycleDuration,
    );
  }

  /// Returns settings in which every non-null property of [other] wins.
  TapformTextFieldMotion merge(TapformTextFieldMotion? other) {
    if (other == null) return this;
    return copyWith(
      enableAnimation: other.enableAnimation,
      duration: other.duration,
      curve: other.curve,
      enableFocusGlow: other.enableFocusGlow,
      enableErrorShake: other.enableErrorShake,
      enableHapticFeedback: other.enableHapticFeedback,
      animateGradient: other.animateGradient,
      gradientCycleDuration: other.gradientCycleDuration,
    );
  }

  /// Interpolates two motion settings; every property switches at
  /// `t = 0.5`.
  static TapformTextFieldMotion? lerp(
    TapformTextFieldMotion? a,
    TapformTextFieldMotion? b,
    double t,
  ) =>
      lerpDiscrete(a, b, t);

  /// Encodes these settings as JSON accepted by
  /// [TapformTextFieldMotion.fromJson].
  ///
  /// Throws [UnsupportedError] if [curve] is not one that JSON can name.
  Map<String, Object?> toJson() => {
        if (enableAnimation != null) 'enableAnimation': enableAnimation,
        if (duration != null) 'durationMs': duration!.inMilliseconds,
        if (curve != null) 'curve': curveToJson(curve!),
        if (enableFocusGlow != null) 'enableFocusGlow': enableFocusGlow,
        if (enableErrorShake != null) 'enableErrorShake': enableErrorShake,
        if (enableHapticFeedback != null)
          'enableHapticFeedback': enableHapticFeedback,
        if (animateGradient != null) 'animateGradient': animateGradient,
        if (gradientCycleDuration != null)
          'gradientCycleMs': gradientCycleDuration!.inMilliseconds,
      };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TapformTextFieldMotion &&
        other.enableAnimation == enableAnimation &&
        other.duration == duration &&
        other.curve == curve &&
        other.enableFocusGlow == enableFocusGlow &&
        other.enableErrorShake == enableErrorShake &&
        other.enableHapticFeedback == enableHapticFeedback &&
        other.animateGradient == animateGradient &&
        other.gradientCycleDuration == gradientCycleDuration;
  }

  @override
  int get hashCode => Object.hash(
        enableAnimation,
        duration,
        curve,
        enableFocusGlow,
        enableErrorShake,
        enableHapticFeedback,
        animateGradient,
        gradientCycleDuration,
      );

  @override
  String toString() => 'TapformTextFieldMotion(enableAnimation: '
      '$enableAnimation, duration: $duration, curve: $curve, '
      'enableFocusGlow: $enableFocusGlow, enableErrorShake: '
      '$enableErrorShake, enableHapticFeedback: $enableHapticFeedback, '
      'animateGradient: $animateGradient, gradientCycleDuration: '
      '$gradientCycleDuration)';
}

/// Parses [TapformTextFieldMotion] from [reader]. Internal.
TapformTextFieldMotion parseTextFieldMotion(JsonReader reader) {
  reader.checkKeys(const {
    'enableAnimation',
    'durationMs',
    'curve',
    'enableFocusGlow',
    'enableErrorShake',
    'enableHapticFeedback',
    'animateGradient',
    'gradientCycleMs',
  });
  final durationMs = reader.integer('durationMs', min: 0, max: 2000);
  final cycleMs = reader.integer('gradientCycleMs', min: 500, max: 20000);
  return TapformTextFieldMotion(
    enableAnimation: reader.boolean('enableAnimation'),
    duration: durationMs == null ? null : Duration(milliseconds: durationMs),
    curve: reader.choice('curve', namedCurves),
    enableFocusGlow: reader.boolean('enableFocusGlow'),
    enableErrorShake: reader.boolean('enableErrorShake'),
    enableHapticFeedback: reader.boolean('enableHapticFeedback'),
    animateGradient: reader.boolean('animateGradient'),
    gradientCycleDuration:
        cycleMs == null ? null : Duration(milliseconds: cycleMs),
  );
}
