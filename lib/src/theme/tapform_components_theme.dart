import 'package:flutter/material.dart' show Theme, ThemeExtension;
import 'package:flutter/widgets.dart';

import '../button/tapform_button_theme.dart';
import '../config/curves.dart';
import '../config/json_reader.dart';
import '../config/lerp.dart';
import '../config/tapform_style_format_exception.dart';
import '../text_field/tapform_text_field_theme.dart';

/// Central styling for the package's buttons and fields.
///
/// Add it to `ThemeData.extensions` of the app's light and dark themes.
/// Mounted components rebuild when the theme changes, and `MaterialApp`
/// animates between themes using [lerp].
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData.light().copyWith(extensions: [lightComponents]),
///   darkTheme: ThemeData.dark().copyWith(extensions: [darkComponents]),
/// )
/// ```
///
/// To restyle part of a screen, wrap it in a `Theme` whose data has a
/// different extension.
///
/// Every property is optional. Anything left unset falls back to the
/// Material theme, so the components follow the app's `ColorScheme`
/// without any configuration.
///
@immutable
class TapformComponentsTheme extends ThemeExtension<TapformComponentsTheme> {
  /// Creates a components theme.
  const TapformComponentsTheme({
    this.button,
    this.textField,
    this.animationDuration,
    this.animationCurve,
  });

  /// Parses a theme from a decoded JSON object (schema version 1).
  ///
  /// ```json
  /// {
  ///   "version": 1,
  ///   "animationDurationMs": 150,
  ///   "animationCurve": "easeInOut",
  ///   "button": {
  ///     "style": { "shape": "squircle", "borderRadius": 12 },
  ///     "sizes": { "large": { "minHeight": 60 } },
  ///     "variants": { "primary": { "backgroundColor": "#1565C0" } },
  ///     "customVariants": { "danger": { "backgroundColor": "#B3261E" } },
  ///     "motion": { "pressScale": 0.95 }
  ///   },
  ///   "textField": {
  ///     "variant": "filled",
  ///     "style": { "shape": "largeRounded" },
  ///     "variants": { "glass": { "glass": { "blurSigma": 20 } } },
  ///     "motion": { "enableErrorShake": false }
  ///   }
  /// }
  /// ```
  ///
  /// `version`, if present, must be `1`. `animationDurationMs` is an integer
  /// from 0 to 2000. `animationCurve` is one of `linear`, `easeIn`,
  /// `easeOut`, `easeInOut`, `easeOutCubic`, `fastOutSlowIn` or
  /// `easeOutBack`. `button` follows `TapformButtonThemeData.fromJson` and
  /// `textField` follows `TapformTextFieldThemeData.fromJson`.
  ///
  /// Parsing is strict: unknown keys, wrong types, non-finite numbers and
  /// out-of-range values throw [TapformStyleFormatException], and nothing is
  /// applied. JSON can never supply callbacks, widgets or other code.
  factory TapformComponentsTheme.fromJson(Map<String, Object?> json) =>
      _parseTheme(JsonReader.root(json));

  /// Settings for buttons and quantity steppers.
  final TapformButtonThemeData? button;

  /// Settings for `TapformTextField` and the specialised fields.
  final TapformTextFieldThemeData? textField;

  /// Duration of state transitions. Defaults to 150 milliseconds. When the
  /// platform asks to reduce motion, transitions are instant. Buttons can
  /// override it with `TapformButtonMotion.duration` and fields with
  /// `TapformTextFieldMotion.duration`.
  final Duration? animationDuration;

  /// Curve of state transitions. Defaults to [Curves.easeInOut].
  final Curve? animationCurve;

  /// The duration used when [animationDuration] is `null`.
  static const Duration defaultAnimationDuration = Duration(milliseconds: 150);

  /// Returns the theme from the closest `Theme`, or an empty theme when
  /// none is registered. Never returns `null`.
  ///
  /// The calling widget rebuilds when the theme changes.
  static TapformComponentsTheme of(BuildContext context) =>
      Theme.of(context).extension<TapformComponentsTheme>() ??
      const TapformComponentsTheme();

  /// The animation duration to use in [context]: [Duration.zero] when the
  /// platform asks to reduce motion, otherwise [animationDuration] or
  /// [defaultAnimationDuration].
  Duration effectiveAnimationDuration(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return Duration.zero;
    }
    return animationDuration ?? defaultAnimationDuration;
  }

  /// The animation curve to use: [animationCurve] or [Curves.easeInOut].
  Curve get effectiveAnimationCurve => animationCurve ?? Curves.easeInOut;

  @override
  TapformComponentsTheme copyWith({
    TapformButtonThemeData? button,
    TapformTextFieldThemeData? textField,
    Duration? animationDuration,
    Curve? animationCurve,
  }) {
    return TapformComponentsTheme(
      button: button ?? this.button,
      textField: textField ?? this.textField,
      animationDuration: animationDuration ?? this.animationDuration,
      animationCurve: animationCurve ?? this.animationCurve,
    );
  }

  @override
  TapformComponentsTheme lerp(
    covariant ThemeExtension<TapformComponentsTheme>? other,
    double t,
  ) {
    if (other is! TapformComponentsTheme) return this;
    return TapformComponentsTheme(
      button: TapformButtonThemeData.lerp(button, other.button, t),
      textField: TapformTextFieldThemeData.lerp(textField, other.textField, t),
      animationDuration: lerpDiscrete(
        animationDuration,
        other.animationDuration,
        t,
      ),
      animationCurve: lerpDiscrete(animationCurve, other.animationCurve, t),
    );
  }

  /// Encodes this theme as JSON accepted by [TapformComponentsTheme.fromJson].
  ///
  /// Throws [UnsupportedError] if a curve is not one that the JSON schema
  /// can name, if a text style uses a font weight other than
  /// `FontWeight.w100` to `FontWeight.w900`, or if a button alignment is not
  /// one of the JSON alignments. Dart-only button properties (gradients,
  /// shadows, custom shapes) are omitted.
  Map<String, Object?> toJson() => {
        'version': 1,
        if (animationDuration != null)
          'animationDurationMs': animationDuration!.inMilliseconds,
        if (animationCurve != null)
          'animationCurve': curveToJson(animationCurve!),
        if (button != null) 'button': button!.toJson(),
        if (textField != null) 'textField': textField!.toJson(),
      };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TapformComponentsTheme &&
        other.button == button &&
        other.textField == textField &&
        other.animationDuration == animationDuration &&
        other.animationCurve == animationCurve;
  }

  @override
  int get hashCode => Object.hash(
        button,
        textField,
        animationDuration,
        animationCurve,
      );
}

TapformComponentsTheme _parseTheme(JsonReader reader) {
  reader.checkKeys(const {
    'version',
    'animationDurationMs',
    'animationCurve',
    'button',
    'textField',
  });
  final version = reader.integer('version', min: 0, max: 1 << 30);
  if (version != null && version != 1) {
    throw TapformStyleFormatException(
      reader.pathOf('version'),
      'unsupported schema version $version; expected 1',
    );
  }
  final durationMs = reader.integer('animationDurationMs', min: 0, max: 2000);
  final button = reader.object('button');
  final textField = reader.object('textField');
  return TapformComponentsTheme(
    animationDuration:
        durationMs == null ? null : Duration(milliseconds: durationMs),
    animationCurve: reader.choice('animationCurve', namedCurves),
    button: button == null ? null : parseButtonTheme(button),
    textField: textField == null ? null : parseTextFieldTheme(textField),
  );
}
