import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show MaterialTapTargetSize;
import 'package:flutter/painting.dart';

import '../button/tapform_glass_style.dart';
import '../config/json_reader.dart';
import '../config/lerp.dart';
import '../config/tapform_style_format_exception.dart';
import 'tapform_text_field_types.dart';

/// Visual overrides that apply while a field is in one
/// [TapformFieldState].
///
/// Used in [TapformTextFieldStyle.states]. Every property is optional; a
/// `null` property keeps the value resolved for lower-precedence states.
@immutable
class TapformTextFieldStateStyle {
  /// Creates state overrides. All properties default to `null` (inherit).
  const TapformTextFieldStateStyle({
    this.backgroundColor,
    this.borderColor,
    this.borderWidth,
    this.textColor,
    this.labelColor,
    this.iconColor,
    this.helperColor,
    this.shadows,
  }) : assert(borderWidth == null || borderWidth >= 0);

  /// Parses state overrides from a decoded JSON object.
  ///
  /// Accepts `backgroundColor`, `borderColor`, `borderWidth`, `textColor`,
  /// `labelColor`, `iconColor` and `helperColor`. [shadows] is Dart-only.
  ///
  /// Throws `TapformStyleFormatException` on the first invalid or unknown
  /// value.
  factory TapformTextFieldStateStyle.fromJson(Map<String, Object?> json) =>
      parseTextFieldStateStyle(JsonReader.root(json));

  /// Background (fill) colour.
  final Color? backgroundColor;

  /// Border colour. For the gradient variant a solid colour here replaces
  /// the gradient.
  final Color? borderColor;

  /// Border width; 0 removes the border.
  final double? borderWidth;

  /// Colour of the input text.
  final Color? textColor;

  /// Colour of the label.
  final Color? labelColor;

  /// Colour of prefix and suffix icons.
  final Color? iconColor;

  /// Colour of the helper, success, warning or error message.
  final Color? helperColor;

  /// Shadows drawn outside the field's shape.
  final List<BoxShadow>? shadows;

  /// Returns a copy with the given properties replaced.
  TapformTextFieldStateStyle copyWith({
    Color? backgroundColor,
    Color? borderColor,
    double? borderWidth,
    Color? textColor,
    Color? labelColor,
    Color? iconColor,
    Color? helperColor,
    List<BoxShadow>? shadows,
  }) {
    return TapformTextFieldStateStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      textColor: textColor ?? this.textColor,
      labelColor: labelColor ?? this.labelColor,
      iconColor: iconColor ?? this.iconColor,
      helperColor: helperColor ?? this.helperColor,
      shadows: shadows ?? this.shadows,
    );
  }

  /// Returns overrides in which every non-null property of [other] wins.
  TapformTextFieldStateStyle merge(TapformTextFieldStateStyle? other) {
    if (other == null) return this;
    return copyWith(
      backgroundColor: other.backgroundColor,
      borderColor: other.borderColor,
      borderWidth: other.borderWidth,
      textColor: other.textColor,
      labelColor: other.labelColor,
      iconColor: other.iconColor,
      helperColor: other.helperColor,
      shadows: other.shadows,
    );
  }

  /// Interpolates two state styles. Properties that are `null` on one side
  /// switch at `t = 0.5`.
  static TapformTextFieldStateStyle? lerp(
    TapformTextFieldStateStyle? a,
    TapformTextFieldStateStyle? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    return TapformTextFieldStateStyle(
      backgroundColor: lerpColor(a.backgroundColor, b.backgroundColor, t),
      borderColor: lerpColor(a.borderColor, b.borderColor, t),
      borderWidth: lerpNullableDouble(a.borderWidth, b.borderWidth, t),
      textColor: lerpColor(a.textColor, b.textColor, t),
      labelColor: lerpColor(a.labelColor, b.labelColor, t),
      iconColor: lerpColor(a.iconColor, b.iconColor, t),
      helperColor: lerpColor(a.helperColor, b.helperColor, t),
      shadows: _lerpShadows(a.shadows, b.shadows, t),
    );
  }

  /// Encodes these overrides as JSON. [shadows] is omitted.
  Map<String, Object?> toJson() => {
        if (backgroundColor != null)
          'backgroundColor': colorToJson(backgroundColor!),
        if (borderColor != null) 'borderColor': colorToJson(borderColor!),
        if (borderWidth != null) 'borderWidth': borderWidth,
        if (textColor != null) 'textColor': colorToJson(textColor!),
        if (labelColor != null) 'labelColor': colorToJson(labelColor!),
        if (iconColor != null) 'iconColor': colorToJson(iconColor!),
        if (helperColor != null) 'helperColor': colorToJson(helperColor!),
      };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TapformTextFieldStateStyle &&
        other.backgroundColor == backgroundColor &&
        other.borderColor == borderColor &&
        other.borderWidth == borderWidth &&
        other.textColor == textColor &&
        other.labelColor == labelColor &&
        other.iconColor == iconColor &&
        other.helperColor == helperColor &&
        listEquals(other.shadows, shadows);
  }

  @override
  int get hashCode => Object.hash(
        backgroundColor,
        borderColor,
        borderWidth,
        textColor,
        labelColor,
        iconColor,
        helperColor,
        shadows == null ? null : Object.hashAll(shadows!),
      );

  @override
  String toString() => 'TapformTextFieldStateStyle(${toJson()})';
}

/// Visual properties of a field.
///
/// Every property is optional. A `null` property inherits from lower
/// layers, which are, from highest to lowest precedence:
///
/// 1. the field's own parameters (`backgroundColor:`, `borderRadius:` …);
/// 2. the field's `style`;
/// 3. `TapformTextFieldThemeData.variants` for the field's variant;
/// 4. `TapformTextFieldThemeData.sizes` for the field's size;
/// 5. `TapformTextFieldThemeData.style`;
/// 6. the app's `InputDecorationTheme` (text styles, padding, fill colour);
/// 7. the package defaults for the variant, derived from the `ColorScheme`.
///
/// **States.** Values for a specific [TapformFieldState] always win over
/// base values, whichever layer they come from. So a theme can set a base
/// [borderColor] without losing the focused or error border colours, and a
/// field resolves its colours by taking the base value from the highest
/// layer that sets it, then each active state's value (in the order of
/// [TapformFieldState]) from the highest layer that sets it. The shortcut
/// properties ([focusedBorderColor], [errorColor], [disabledBackgroundColor]
/// and so on) are state values; an entry in [states] for the same state
/// and layer wins over a shortcut.
///
/// Instances are immutable. Use [copyWith] to change properties and [merge]
/// to layer one style over another.
@immutable
class TapformTextFieldStyle {
  /// Creates a text field style. All properties default to `null` (inherit).
  const TapformTextFieldStyle({
    this.shape,
    this.borderRadius,
    this.borderWidth,
    this.focusedBorderWidth,
    this.backgroundColor,
    this.backgroundOpacity,
    this.foregroundColor,
    this.textColor,
    this.hintColor,
    this.labelColor,
    this.helperColor,
    this.iconColor,
    this.cursorColor,
    this.selectionColor,
    this.borderColor,
    this.focusedBorderColor,
    this.hoverBorderColor,
    this.errorColor,
    this.errorBorderColor,
    this.successColor,
    this.warningColor,
    this.disabledBorderColor,
    this.disabledBackgroundColor,
    this.readOnlyBackgroundColor,
    this.focusGlowColor,
    this.borderGradient,
    this.shadows,
    this.glass,
    this.neumorphicDepth,
    this.neumorphicInset,
    this.lightShadowColor,
    this.darkShadowColor,
    this.contentPadding,
    this.minHeight,
    this.maxHeight,
    this.iconSize,
    this.tapTargetSize,
    this.textStyle,
    this.labelStyle,
    this.floatingLabelStyle,
    this.hintStyle,
    this.helperStyle,
    this.errorStyle,
    this.counterStyle,
    this.states = const {},
  })  : assert(borderWidth == null || borderWidth >= 0),
        assert(focusedBorderWidth == null || focusedBorderWidth >= 0),
        assert(
          backgroundOpacity == null ||
              (backgroundOpacity >= 0 && backgroundOpacity <= 1),
          'backgroundOpacity must be between 0 and 1',
        ),
        assert(neumorphicDepth == null || neumorphicDepth >= 0),
        assert(minHeight == null || minHeight >= 0),
        assert(
          minHeight == null || maxHeight == null || minHeight <= maxHeight,
          'minHeight must not exceed maxHeight',
        );

  /// Parses a style from a decoded JSON object.
  ///
  /// Accepts the keys named after this class's properties except the
  /// Dart-only [borderGradient] and [shadows]. Enums use their Dart names
  /// (`"shape": "pill"`, `"tapTargetSize": "shrinkWrap"`), colours are
  /// `#RGB`, `#RRGGBB` or `#AARRGGBB`, `borderRadius` is a number or
  /// `{topLeft, topRight, bottomLeft, bottomRight}`, `glass` follows
  /// `TapformGlassStyle.fromJson` and `states` maps [TapformFieldState]
  /// names to `TapformTextFieldStateStyle.fromJson` objects.
  ///
  /// Throws `TapformStyleFormatException` on the first invalid or unknown
  /// value.
  factory TapformTextFieldStyle.fromJson(Map<String, Object?> json) =>
      parseTextFieldStyle(JsonReader.root(json));

  /// The geometry. When `null`, the variant decides (and a set
  /// [borderRadius] wins over the variant's corner radius).
  final TapformTextFieldShape? shape;

  /// Corner radii. Overrides the radius implied by [shape], except for
  /// [TapformTextFieldShape.pill], which is always fully rounded. For
  /// [TapformTextFieldShape.squircle] the top-left radius sets the corner
  /// size.
  final BorderRadius? borderRadius;

  /// Border width while not focused; 0 removes the border.
  final double? borderWidth;

  /// Border width while focused.
  final double? focusedBorderWidth;

  /// Background (fill) colour; transparent removes the fill.
  final Color? backgroundColor;

  /// Multiplies the opacity of the background colour, from 0 to 1.
  final double? backgroundOpacity;

  /// Default colour of the input text and icons, used when [textColor] or
  /// [iconColor] is not set.
  final Color? foregroundColor;

  /// Colour of the input text.
  final Color? textColor;

  /// Colour of the hint.
  final Color? hintColor;

  /// Colour of the label.
  final Color? labelColor;

  /// Colour of the helper text.
  final Color? helperColor;

  /// Colour of prefix and suffix icons.
  final Color? iconColor;

  /// Colour of the text cursor.
  final Color? cursorColor;

  /// Colour of selected text's highlight.
  final Color? selectionColor;

  /// Border colour in the idle state.
  final Color? borderColor;

  /// Border colour while focused.
  final Color? focusedBorderColor;

  /// Border colour while hovered.
  final Color? hoverBorderColor;

  /// Colour of the border, label and message while showing an error.
  final Color? errorColor;

  /// Border colour while showing an error; defaults to [errorColor].
  final Color? errorBorderColor;

  /// Colour of the border, icon and message in the success state.
  final Color? successColor;

  /// Colour of the border, icon and message in the warning state.
  final Color? warningColor;

  /// Border colour while disabled.
  final Color? disabledBorderColor;

  /// Background colour while disabled.
  final Color? disabledBackgroundColor;

  /// Background colour while read-only.
  final Color? readOnlyBackgroundColor;

  /// Colour of the focus glow. Defaults to the focused border colour at
  /// low opacity. The glow is turned on with
  /// `TapformTextFieldMotion.enableFocusGlow`.
  final Color? focusGlowColor;

  /// The border of the gradient variant. Any Flutter [Gradient] works.
  /// Dart-only (not available in JSON).
  final Gradient? borderGradient;

  /// Shadows drawn outside the field's shape. Dart-only.
  final List<BoxShadow>? shadows;

  /// Settings of the glass variant.
  final TapformGlassStyle? glass;

  /// Distance of the neumorphic light and dark shadows, in logical pixels.
  final double? neumorphicDepth;

  /// Whether the neumorphic surface looks pressed into the background
  /// instead of raised.
  final bool? neumorphicInset;

  /// The neumorphic highlight (top-left) shadow colour.
  final Color? lightShadowColor;

  /// The neumorphic dark (bottom-right) shadow colour.
  final Color? darkShadowColor;

  /// Padding around the input text, inside the border.
  final EdgeInsetsGeometry? contentPadding;

  /// Minimum height of the field's surface. Defaults to the size's height.
  final double? minHeight;

  /// Maximum height of the field's surface, for example to cap a growing
  /// multi-line field. Defaults to unbounded.
  final double? maxHeight;

  /// Size of prefix and suffix icons.
  final double? iconSize;

  /// Whether fields smaller than 48 logical pixels still accept taps across
  /// a 48-pixel-high area ([MaterialTapTargetSize.padded], the default) or
  /// only across their visible area ([MaterialTapTargetSize.shrinkWrap]).
  final MaterialTapTargetSize? tapTargetSize;

  /// Style of the input text.
  final TextStyle? textStyle;

  /// Style of the label while it rests in the input area, or above the
  /// field.
  final TextStyle? labelStyle;

  /// Style of the label while it floats.
  final TextStyle? floatingLabelStyle;

  /// Style of the hint.
  final TextStyle? hintStyle;

  /// Style of the helper, success and warning messages.
  final TextStyle? helperStyle;

  /// Style of the error message.
  final TextStyle? errorStyle;

  /// Style of the character counter.
  final TextStyle? counterStyle;

  /// Overrides per state. See the class documentation for precedence.
  ///
  /// The map must not be modified after it is passed in.
  final Map<TapformFieldState, TapformTextFieldStateStyle> states;

  /// Returns a copy with the given properties replaced.
  ///
  /// A property cannot be reset to `null` with [copyWith]; construct a new
  /// style instead.
  TapformTextFieldStyle copyWith({
    TapformTextFieldShape? shape,
    BorderRadius? borderRadius,
    double? borderWidth,
    double? focusedBorderWidth,
    Color? backgroundColor,
    double? backgroundOpacity,
    Color? foregroundColor,
    Color? textColor,
    Color? hintColor,
    Color? labelColor,
    Color? helperColor,
    Color? iconColor,
    Color? cursorColor,
    Color? selectionColor,
    Color? borderColor,
    Color? focusedBorderColor,
    Color? hoverBorderColor,
    Color? errorColor,
    Color? errorBorderColor,
    Color? successColor,
    Color? warningColor,
    Color? disabledBorderColor,
    Color? disabledBackgroundColor,
    Color? readOnlyBackgroundColor,
    Color? focusGlowColor,
    Gradient? borderGradient,
    List<BoxShadow>? shadows,
    TapformGlassStyle? glass,
    double? neumorphicDepth,
    bool? neumorphicInset,
    Color? lightShadowColor,
    Color? darkShadowColor,
    EdgeInsetsGeometry? contentPadding,
    double? minHeight,
    double? maxHeight,
    double? iconSize,
    MaterialTapTargetSize? tapTargetSize,
    TextStyle? textStyle,
    TextStyle? labelStyle,
    TextStyle? floatingLabelStyle,
    TextStyle? hintStyle,
    TextStyle? helperStyle,
    TextStyle? errorStyle,
    TextStyle? counterStyle,
    Map<TapformFieldState, TapformTextFieldStateStyle>? states,
  }) {
    return TapformTextFieldStyle(
      shape: shape ?? this.shape,
      borderRadius: borderRadius ?? this.borderRadius,
      borderWidth: borderWidth ?? this.borderWidth,
      focusedBorderWidth: focusedBorderWidth ?? this.focusedBorderWidth,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      backgroundOpacity: backgroundOpacity ?? this.backgroundOpacity,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      textColor: textColor ?? this.textColor,
      hintColor: hintColor ?? this.hintColor,
      labelColor: labelColor ?? this.labelColor,
      helperColor: helperColor ?? this.helperColor,
      iconColor: iconColor ?? this.iconColor,
      cursorColor: cursorColor ?? this.cursorColor,
      selectionColor: selectionColor ?? this.selectionColor,
      borderColor: borderColor ?? this.borderColor,
      focusedBorderColor: focusedBorderColor ?? this.focusedBorderColor,
      hoverBorderColor: hoverBorderColor ?? this.hoverBorderColor,
      errorColor: errorColor ?? this.errorColor,
      errorBorderColor: errorBorderColor ?? this.errorBorderColor,
      successColor: successColor ?? this.successColor,
      warningColor: warningColor ?? this.warningColor,
      disabledBorderColor: disabledBorderColor ?? this.disabledBorderColor,
      disabledBackgroundColor:
          disabledBackgroundColor ?? this.disabledBackgroundColor,
      readOnlyBackgroundColor:
          readOnlyBackgroundColor ?? this.readOnlyBackgroundColor,
      focusGlowColor: focusGlowColor ?? this.focusGlowColor,
      borderGradient: borderGradient ?? this.borderGradient,
      shadows: shadows ?? this.shadows,
      glass: glass ?? this.glass,
      neumorphicDepth: neumorphicDepth ?? this.neumorphicDepth,
      neumorphicInset: neumorphicInset ?? this.neumorphicInset,
      lightShadowColor: lightShadowColor ?? this.lightShadowColor,
      darkShadowColor: darkShadowColor ?? this.darkShadowColor,
      contentPadding: contentPadding ?? this.contentPadding,
      minHeight: minHeight ?? this.minHeight,
      maxHeight: maxHeight ?? this.maxHeight,
      iconSize: iconSize ?? this.iconSize,
      tapTargetSize: tapTargetSize ?? this.tapTargetSize,
      textStyle: textStyle ?? this.textStyle,
      labelStyle: labelStyle ?? this.labelStyle,
      floatingLabelStyle: floatingLabelStyle ?? this.floatingLabelStyle,
      hintStyle: hintStyle ?? this.hintStyle,
      helperStyle: helperStyle ?? this.helperStyle,
      errorStyle: errorStyle ?? this.errorStyle,
      counterStyle: counterStyle ?? this.counterStyle,
      states: states ?? this.states,
    );
  }

  /// Returns a style in which every non-null property of [other] replaces
  /// the property of this style. Text styles are combined with
  /// [TextStyle.merge], glass styles with `TapformGlassStyle.merge`, and
  /// [states] entry by entry. Returns this style when [other] is `null`.
  TapformTextFieldStyle merge(TapformTextFieldStyle? other) {
    if (other == null) return this;
    TextStyle? text(TextStyle? a, TextStyle? b) => a?.merge(b) ?? b;
    return copyWith(
      shape: other.shape,
      borderRadius: other.borderRadius,
      borderWidth: other.borderWidth,
      focusedBorderWidth: other.focusedBorderWidth,
      backgroundColor: other.backgroundColor,
      backgroundOpacity: other.backgroundOpacity,
      foregroundColor: other.foregroundColor,
      textColor: other.textColor,
      hintColor: other.hintColor,
      labelColor: other.labelColor,
      helperColor: other.helperColor,
      iconColor: other.iconColor,
      cursorColor: other.cursorColor,
      selectionColor: other.selectionColor,
      borderColor: other.borderColor,
      focusedBorderColor: other.focusedBorderColor,
      hoverBorderColor: other.hoverBorderColor,
      errorColor: other.errorColor,
      errorBorderColor: other.errorBorderColor,
      successColor: other.successColor,
      warningColor: other.warningColor,
      disabledBorderColor: other.disabledBorderColor,
      disabledBackgroundColor: other.disabledBackgroundColor,
      readOnlyBackgroundColor: other.readOnlyBackgroundColor,
      focusGlowColor: other.focusGlowColor,
      borderGradient: other.borderGradient,
      shadows: other.shadows,
      glass: glass?.merge(other.glass) ?? other.glass,
      neumorphicDepth: other.neumorphicDepth,
      neumorphicInset: other.neumorphicInset,
      lightShadowColor: other.lightShadowColor,
      darkShadowColor: other.darkShadowColor,
      contentPadding: other.contentPadding,
      minHeight: other.minHeight,
      maxHeight: other.maxHeight,
      iconSize: other.iconSize,
      tapTargetSize: other.tapTargetSize,
      textStyle: text(textStyle, other.textStyle),
      labelStyle: text(labelStyle, other.labelStyle),
      floatingLabelStyle: text(floatingLabelStyle, other.floatingLabelStyle),
      hintStyle: text(hintStyle, other.hintStyle),
      helperStyle: text(helperStyle, other.helperStyle),
      errorStyle: text(errorStyle, other.errorStyle),
      counterStyle: text(counterStyle, other.counterStyle),
      states: _mergeStates(states, other.states),
    );
  }

  /// Linearly interpolates between two styles, for animated theme changes.
  ///
  /// Properties that are `null` on one side, and enums and booleans, switch
  /// at `t = 0.5`.
  static TapformTextFieldStyle? lerp(
    TapformTextFieldStyle? a,
    TapformTextFieldStyle? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    return TapformTextFieldStyle(
      shape: lerpDiscrete(a.shape, b.shape, t),
      borderRadius: a.borderRadius == null || b.borderRadius == null
          ? lerpDiscrete(a.borderRadius, b.borderRadius, t)
          : BorderRadius.lerp(a.borderRadius, b.borderRadius, t),
      borderWidth: lerpNullableDouble(a.borderWidth, b.borderWidth, t),
      focusedBorderWidth: lerpNullableDouble(
        a.focusedBorderWidth,
        b.focusedBorderWidth,
        t,
      ),
      backgroundColor: lerpColor(a.backgroundColor, b.backgroundColor, t),
      backgroundOpacity: lerpNullableDouble(
        a.backgroundOpacity,
        b.backgroundOpacity,
        t,
      ),
      foregroundColor: lerpColor(a.foregroundColor, b.foregroundColor, t),
      textColor: lerpColor(a.textColor, b.textColor, t),
      hintColor: lerpColor(a.hintColor, b.hintColor, t),
      labelColor: lerpColor(a.labelColor, b.labelColor, t),
      helperColor: lerpColor(a.helperColor, b.helperColor, t),
      iconColor: lerpColor(a.iconColor, b.iconColor, t),
      cursorColor: lerpColor(a.cursorColor, b.cursorColor, t),
      selectionColor: lerpColor(a.selectionColor, b.selectionColor, t),
      borderColor: lerpColor(a.borderColor, b.borderColor, t),
      focusedBorderColor: lerpColor(
        a.focusedBorderColor,
        b.focusedBorderColor,
        t,
      ),
      hoverBorderColor: lerpColor(a.hoverBorderColor, b.hoverBorderColor, t),
      errorColor: lerpColor(a.errorColor, b.errorColor, t),
      errorBorderColor: lerpColor(a.errorBorderColor, b.errorBorderColor, t),
      successColor: lerpColor(a.successColor, b.successColor, t),
      warningColor: lerpColor(a.warningColor, b.warningColor, t),
      disabledBorderColor: lerpColor(
        a.disabledBorderColor,
        b.disabledBorderColor,
        t,
      ),
      disabledBackgroundColor: lerpColor(
        a.disabledBackgroundColor,
        b.disabledBackgroundColor,
        t,
      ),
      readOnlyBackgroundColor: lerpColor(
        a.readOnlyBackgroundColor,
        b.readOnlyBackgroundColor,
        t,
      ),
      focusGlowColor: lerpColor(a.focusGlowColor, b.focusGlowColor, t),
      borderGradient: a.borderGradient == null || b.borderGradient == null
          ? lerpDiscrete(a.borderGradient, b.borderGradient, t)
          : Gradient.lerp(a.borderGradient, b.borderGradient, t),
      shadows: _lerpShadows(a.shadows, b.shadows, t),
      glass: TapformGlassStyle.lerp(a.glass, b.glass, t),
      neumorphicDepth: lerpNullableDouble(
        a.neumorphicDepth,
        b.neumorphicDepth,
        t,
      ),
      neumorphicInset: lerpDiscrete(a.neumorphicInset, b.neumorphicInset, t),
      lightShadowColor: lerpColor(a.lightShadowColor, b.lightShadowColor, t),
      darkShadowColor: lerpColor(a.darkShadowColor, b.darkShadowColor, t),
      contentPadding: a.contentPadding == null || b.contentPadding == null
          ? lerpDiscrete(a.contentPadding, b.contentPadding, t)
          : EdgeInsetsGeometry.lerp(a.contentPadding, b.contentPadding, t),
      minHeight: lerpNullableDouble(a.minHeight, b.minHeight, t),
      maxHeight: lerpNullableDouble(a.maxHeight, b.maxHeight, t),
      iconSize: lerpNullableDouble(a.iconSize, b.iconSize, t),
      tapTargetSize: lerpDiscrete(a.tapTargetSize, b.tapTargetSize, t),
      textStyle: lerpTextStyle(a.textStyle, b.textStyle, t),
      labelStyle: lerpTextStyle(a.labelStyle, b.labelStyle, t),
      floatingLabelStyle: lerpTextStyle(
        a.floatingLabelStyle,
        b.floatingLabelStyle,
        t,
      ),
      hintStyle: lerpTextStyle(a.hintStyle, b.hintStyle, t),
      helperStyle: lerpTextStyle(a.helperStyle, b.helperStyle, t),
      errorStyle: lerpTextStyle(a.errorStyle, b.errorStyle, t),
      counterStyle: lerpTextStyle(a.counterStyle, b.counterStyle, t),
      states: _lerpStates(a.states, b.states, t),
    );
  }

  /// Encodes this style as JSON accepted by [TapformTextFieldStyle.fromJson].
  ///
  /// The Dart-only [borderGradient], [shadows] and state shadows are
  /// omitted, as are a [contentPadding] that is not an [EdgeInsets] and
  /// `TapformGlassStyle.borderGradient`.
  Map<String, Object?> toJson() => textFieldStyleToJson(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TapformTextFieldStyle &&
        other.shape == shape &&
        other.borderRadius == borderRadius &&
        other.borderWidth == borderWidth &&
        other.focusedBorderWidth == focusedBorderWidth &&
        other.backgroundColor == backgroundColor &&
        other.backgroundOpacity == backgroundOpacity &&
        other.foregroundColor == foregroundColor &&
        other.textColor == textColor &&
        other.hintColor == hintColor &&
        other.labelColor == labelColor &&
        other.helperColor == helperColor &&
        other.iconColor == iconColor &&
        other.cursorColor == cursorColor &&
        other.selectionColor == selectionColor &&
        other.borderColor == borderColor &&
        other.focusedBorderColor == focusedBorderColor &&
        other.hoverBorderColor == hoverBorderColor &&
        other.errorColor == errorColor &&
        other.errorBorderColor == errorBorderColor &&
        other.successColor == successColor &&
        other.warningColor == warningColor &&
        other.disabledBorderColor == disabledBorderColor &&
        other.disabledBackgroundColor == disabledBackgroundColor &&
        other.readOnlyBackgroundColor == readOnlyBackgroundColor &&
        other.focusGlowColor == focusGlowColor &&
        other.borderGradient == borderGradient &&
        listEquals(other.shadows, shadows) &&
        other.glass == glass &&
        other.neumorphicDepth == neumorphicDepth &&
        other.neumorphicInset == neumorphicInset &&
        other.lightShadowColor == lightShadowColor &&
        other.darkShadowColor == darkShadowColor &&
        other.contentPadding == contentPadding &&
        other.minHeight == minHeight &&
        other.maxHeight == maxHeight &&
        other.iconSize == iconSize &&
        other.tapTargetSize == tapTargetSize &&
        other.textStyle == textStyle &&
        other.labelStyle == labelStyle &&
        other.floatingLabelStyle == floatingLabelStyle &&
        other.hintStyle == hintStyle &&
        other.helperStyle == helperStyle &&
        other.errorStyle == errorStyle &&
        other.counterStyle == counterStyle &&
        mapEquals(other.states, states);
  }

  @override
  int get hashCode => Object.hashAll([
        shape,
        borderRadius,
        borderWidth,
        focusedBorderWidth,
        backgroundColor,
        backgroundOpacity,
        foregroundColor,
        textColor,
        hintColor,
        labelColor,
        helperColor,
        iconColor,
        cursorColor,
        selectionColor,
        borderColor,
        focusedBorderColor,
        hoverBorderColor,
        errorColor,
        errorBorderColor,
        successColor,
        warningColor,
        disabledBorderColor,
        disabledBackgroundColor,
        readOnlyBackgroundColor,
        focusGlowColor,
        borderGradient,
        shadows == null ? null : Object.hashAll(shadows!),
        glass,
        neumorphicDepth,
        neumorphicInset,
        lightShadowColor,
        darkShadowColor,
        contentPadding,
        minHeight,
        maxHeight,
        iconSize,
        tapTargetSize,
        textStyle,
        labelStyle,
        floatingLabelStyle,
        hintStyle,
        helperStyle,
        errorStyle,
        counterStyle,
        Object.hashAllUnordered(
          states.entries.map((e) => Object.hash(e.key, e.value)),
        ),
      ]);

  @override
  String toString() => 'TapformTextFieldStyle(${toJson()})';
}

List<BoxShadow>? _lerpShadows(
  List<BoxShadow>? a,
  List<BoxShadow>? b,
  double t,
) =>
    a == null || b == null
        ? lerpDiscrete(a, b, t)
        : BoxShadow.lerpList(a, b, t);

Map<TapformFieldState, TapformTextFieldStateStyle> _mergeStates(
  Map<TapformFieldState, TapformTextFieldStateStyle> a,
  Map<TapformFieldState, TapformTextFieldStateStyle> b,
) {
  if (b.isEmpty) return a;
  if (a.isEmpty) return b;
  return Map.unmodifiable({
    for (final key in {...a.keys, ...b.keys})
      key: a[key]?.merge(b[key]) ?? b[key]!,
  });
}

Map<TapformFieldState, TapformTextFieldStateStyle> _lerpStates(
  Map<TapformFieldState, TapformTextFieldStateStyle> a,
  Map<TapformFieldState, TapformTextFieldStateStyle> b,
  double t,
) {
  if (identical(a, b)) return a;
  final result = <TapformFieldState, TapformTextFieldStateStyle>{};
  for (final key in {...a.keys, ...b.keys}) {
    final value = TapformTextFieldStateStyle.lerp(a[key], b[key], t);
    if (value != null) result[key] = value;
  }
  return Map.unmodifiable(result);
}

const Set<String> _stateStyleKeys = {
  'backgroundColor',
  'borderColor',
  'borderWidth',
  'textColor',
  'labelColor',
  'iconColor',
  'helperColor',
};

/// Parses a [TapformTextFieldStateStyle] from [reader]. Internal.
TapformTextFieldStateStyle parseTextFieldStateStyle(JsonReader reader) {
  reader.checkKeys(_stateStyleKeys);
  return TapformTextFieldStateStyle(
    backgroundColor: reader.color('backgroundColor'),
    borderColor: reader.color('borderColor'),
    borderWidth: reader.number('borderWidth', min: 0, max: 100),
    textColor: reader.color('textColor'),
    labelColor: reader.color('labelColor'),
    iconColor: reader.color('iconColor'),
    helperColor: reader.color('helperColor'),
  );
}

const Set<String> _textFieldStyleKeys = {
  'shape',
  'borderRadius',
  'borderWidth',
  'focusedBorderWidth',
  'backgroundColor',
  'backgroundOpacity',
  'foregroundColor',
  'textColor',
  'hintColor',
  'labelColor',
  'helperColor',
  'iconColor',
  'cursorColor',
  'selectionColor',
  'borderColor',
  'focusedBorderColor',
  'hoverBorderColor',
  'errorColor',
  'errorBorderColor',
  'successColor',
  'warningColor',
  'disabledBorderColor',
  'disabledBackgroundColor',
  'readOnlyBackgroundColor',
  'focusGlowColor',
  'glass',
  'neumorphicDepth',
  'neumorphicInset',
  'lightShadowColor',
  'darkShadowColor',
  'contentPadding',
  'minHeight',
  'maxHeight',
  'iconSize',
  'tapTargetSize',
  'textStyle',
  'labelStyle',
  'floatingLabelStyle',
  'hintStyle',
  'helperStyle',
  'errorStyle',
  'counterStyle',
  'states',
};

const Map<String, MaterialTapTargetSize> _tapTargetSizes = {
  'padded': MaterialTapTargetSize.padded,
  'shrinkWrap': MaterialTapTargetSize.shrinkWrap,
};

/// Parses a [TapformTextFieldStyle] from [reader]. Internal.
TapformTextFieldStyle parseTextFieldStyle(JsonReader reader) {
  reader.checkKeys(_textFieldStyleKeys);
  final glass = reader.object('glass');
  final minHeight = reader.number('minHeight', min: 0, max: 1000);
  final maxHeight = reader.number('maxHeight', min: 0, max: 10000);
  if (minHeight != null && maxHeight != null && minHeight > maxHeight) {
    throw TapformStyleFormatException(
      reader.pathOf('maxHeight'),
      'maxHeight must not be smaller than minHeight',
    );
  }
  return TapformTextFieldStyle(
    shape: reader.choice('shape', TapformTextFieldShape.values.asNameMap()),
    borderRadius: _readBorderRadius(reader, 'borderRadius'),
    borderWidth: reader.number('borderWidth', min: 0, max: 100),
    focusedBorderWidth: reader.number('focusedBorderWidth', min: 0, max: 100),
    backgroundColor: reader.color('backgroundColor'),
    backgroundOpacity: reader.number('backgroundOpacity', min: 0, max: 1),
    foregroundColor: reader.color('foregroundColor'),
    textColor: reader.color('textColor'),
    hintColor: reader.color('hintColor'),
    labelColor: reader.color('labelColor'),
    helperColor: reader.color('helperColor'),
    iconColor: reader.color('iconColor'),
    cursorColor: reader.color('cursorColor'),
    selectionColor: reader.color('selectionColor'),
    borderColor: reader.color('borderColor'),
    focusedBorderColor: reader.color('focusedBorderColor'),
    hoverBorderColor: reader.color('hoverBorderColor'),
    errorColor: reader.color('errorColor'),
    errorBorderColor: reader.color('errorBorderColor'),
    successColor: reader.color('successColor'),
    warningColor: reader.color('warningColor'),
    disabledBorderColor: reader.color('disabledBorderColor'),
    disabledBackgroundColor: reader.color('disabledBackgroundColor'),
    readOnlyBackgroundColor: reader.color('readOnlyBackgroundColor'),
    focusGlowColor: reader.color('focusGlowColor'),
    glass: glass == null ? null : parseGlassStyle(glass),
    neumorphicDepth: reader.number('neumorphicDepth', min: 0, max: 50),
    neumorphicInset: reader.boolean('neumorphicInset'),
    lightShadowColor: reader.color('lightShadowColor'),
    darkShadowColor: reader.color('darkShadowColor'),
    contentPadding: reader.edgeInsets('contentPadding', max: 1000),
    minHeight: minHeight,
    maxHeight: maxHeight,
    iconSize: reader.number('iconSize', min: 1, max: 200),
    tapTargetSize: reader.choice('tapTargetSize', _tapTargetSizes),
    textStyle: reader.textStyle('textStyle'),
    labelStyle: reader.textStyle('labelStyle'),
    floatingLabelStyle: reader.textStyle('floatingLabelStyle'),
    hintStyle: reader.textStyle('hintStyle'),
    helperStyle: reader.textStyle('helperStyle'),
    errorStyle: reader.textStyle('errorStyle'),
    counterStyle: reader.textStyle('counterStyle'),
    states: _parseStates(reader.object('states')),
  );
}

Map<TapformFieldState, TapformTextFieldStateStyle> _parseStates(
  JsonReader? reader,
) {
  if (reader == null) return const {};
  final names = TapformFieldState.values.asNameMap();
  reader.checkKeys(names.keys.toSet());
  return Map.unmodifiable({
    for (final key in reader.keys)
      names[key]!: parseTextFieldStateStyle(reader.object(key)!),
  });
}

BorderRadius? _readBorderRadius(JsonReader reader, String key) {
  if (reader.isNumber(key)) {
    return BorderRadius.circular(reader.number(key, min: 0, max: 1000)!);
  }
  final corners = reader.object(key);
  if (corners == null) return null;
  corners.checkKeys(
    const {'topLeft', 'topRight', 'bottomLeft', 'bottomRight'},
  );
  Radius corner(String name) =>
      Radius.circular(corners.number(name, min: 0, max: 1000) ?? 0);
  return BorderRadius.only(
    topLeft: corner('topLeft'),
    topRight: corner('topRight'),
    bottomLeft: corner('bottomLeft'),
    bottomRight: corner('bottomRight'),
  );
}

Object? _borderRadiusToJson(BorderRadius radius) {
  final corners = [
    radius.topLeft,
    radius.topRight,
    radius.bottomLeft,
    radius.bottomRight,
  ];
  if (corners.every((c) => c.x == c.y && c.x == corners.first.x)) {
    return corners.first.x;
  }
  return {
    'topLeft': radius.topLeft.x,
    'topRight': radius.topRight.x,
    'bottomLeft': radius.bottomLeft.x,
    'bottomRight': radius.bottomRight.x,
  };
}

/// Encodes [style] as JSON. Internal.
Map<String, Object?> textFieldStyleToJson(TapformTextFieldStyle style) {
  final colors = <String, Color?>{
    'backgroundColor': style.backgroundColor,
    'foregroundColor': style.foregroundColor,
    'textColor': style.textColor,
    'hintColor': style.hintColor,
    'labelColor': style.labelColor,
    'helperColor': style.helperColor,
    'iconColor': style.iconColor,
    'cursorColor': style.cursorColor,
    'selectionColor': style.selectionColor,
    'borderColor': style.borderColor,
    'focusedBorderColor': style.focusedBorderColor,
    'hoverBorderColor': style.hoverBorderColor,
    'errorColor': style.errorColor,
    'errorBorderColor': style.errorBorderColor,
    'successColor': style.successColor,
    'warningColor': style.warningColor,
    'disabledBorderColor': style.disabledBorderColor,
    'disabledBackgroundColor': style.disabledBackgroundColor,
    'readOnlyBackgroundColor': style.readOnlyBackgroundColor,
    'focusGlowColor': style.focusGlowColor,
    'lightShadowColor': style.lightShadowColor,
    'darkShadowColor': style.darkShadowColor,
  };
  final textStyles = <String, TextStyle?>{
    'textStyle': style.textStyle,
    'labelStyle': style.labelStyle,
    'floatingLabelStyle': style.floatingLabelStyle,
    'hintStyle': style.hintStyle,
    'helperStyle': style.helperStyle,
    'errorStyle': style.errorStyle,
    'counterStyle': style.counterStyle,
  };
  final padding = style.contentPadding;
  return {
    if (style.shape != null) 'shape': style.shape!.name,
    if (style.borderRadius != null)
      'borderRadius': _borderRadiusToJson(style.borderRadius!),
    if (style.borderWidth != null) 'borderWidth': style.borderWidth,
    if (style.focusedBorderWidth != null)
      'focusedBorderWidth': style.focusedBorderWidth,
    if (style.backgroundOpacity != null)
      'backgroundOpacity': style.backgroundOpacity,
    for (final e in colors.entries)
      if (e.value != null) e.key: colorToJson(e.value!),
    if (style.glass != null) 'glass': style.glass!.toJson(),
    if (style.neumorphicDepth != null) 'neumorphicDepth': style.neumorphicDepth,
    if (style.neumorphicInset != null) 'neumorphicInset': style.neumorphicInset,
    if (padding is EdgeInsets) 'contentPadding': edgeInsetsToJson(padding),
    if (style.minHeight != null) 'minHeight': style.minHeight,
    if (style.maxHeight != null) 'maxHeight': style.maxHeight,
    if (style.iconSize != null) 'iconSize': style.iconSize,
    if (style.tapTargetSize != null) 'tapTargetSize': style.tapTargetSize!.name,
    for (final e in textStyles.entries)
      if (e.value != null) e.key: textStyleToJson(e.value!),
    if (style.states.isNotEmpty)
      'states': {
        for (final e in style.states.entries) e.key.name: e.value.toJson(),
      },
  };
}
