import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../config/json_reader.dart';
import '../config/lerp.dart';

/// The kind of border drawn around an `TapformTextField`.
enum TapformInputBorderType {
  /// A rounded rectangle around the whole field.
  outline,

  /// A line under the field.
  underline,

  /// No border.
  none,
}

/// Visual properties of an `TapformTextField`.
///
/// Every property is optional. A `null` property inherits from the
/// `TapformComponentsTheme`, then from the app's `InputDecorationTheme`, then
/// from the Material 3 defaults. When every border property is `null`, the
/// border comes entirely from the app's input decoration theme.
///
/// Instances are immutable. Use [copyWith] to change properties and [merge]
/// to layer one style over another.
@immutable
class TapformTextFieldStyle {
  /// Creates a text field style. All properties default to `null` (inherit).
  const TapformTextFieldStyle({
    this.borderType,
    this.borderRadius,
    this.borderColor,
    this.focusedBorderColor,
    this.errorColor,
    this.disabledBorderColor,
    this.borderWidth,
    this.focusedBorderWidth,
    this.fillColor,
    this.disabledFillColor,
    this.contentPadding,
    this.textStyle,
    this.labelStyle,
    this.hintStyle,
    this.helperStyle,
    this.iconColor,
    this.cursorColor,
  });

  /// Parses a style from a decoded JSON object.
  ///
  /// Accepts the keys named after this class's properties. `borderType` is
  /// `"outline"`, `"underline"` or `"none"`; other value rules match
  /// `TapformButtonStyle.fromJson`.
  ///
  /// Throws `TapformStyleFormatException` on the first invalid or unknown value.
  factory TapformTextFieldStyle.fromJson(Map<String, Object?> json) =>
      parseTextFieldStyle(JsonReader.root(json));

  /// Border kind. When `null` and any other border property is set,
  /// [TapformInputBorderType.outline] is used.
  final TapformInputBorderType? borderType;

  /// Corner radius of an outline border.
  final double? borderRadius;

  /// Border colour while enabled and not focused.
  final Color? borderColor;

  /// Border colour while focused.
  final Color? focusedBorderColor;

  /// Colour of the border and message while showing an error.
  final Color? errorColor;

  /// Border colour while disabled.
  final Color? disabledBorderColor;

  /// Border width while not focused.
  final double? borderWidth;

  /// Border width while focused.
  final double? focusedBorderWidth;

  /// Background fill. Setting it turns filling on.
  final Color? fillColor;

  /// Background fill while disabled.
  final Color? disabledFillColor;

  /// Padding around the input text.
  final EdgeInsets? contentPadding;

  /// Style of the input text.
  final TextStyle? textStyle;

  /// Style of the floating label.
  final TextStyle? labelStyle;

  /// Style of the hint.
  final TextStyle? hintStyle;

  /// Style of the helper text.
  final TextStyle? helperStyle;

  /// Colour of prefix and suffix icons.
  final Color? iconColor;

  /// Colour of the text cursor.
  final Color? cursorColor;

  /// Whether any border property is set.
  bool get hasBorderConfiguration =>
      borderType != null ||
      borderRadius != null ||
      borderColor != null ||
      focusedBorderColor != null ||
      errorColor != null ||
      disabledBorderColor != null ||
      borderWidth != null ||
      focusedBorderWidth != null;

  /// Returns a copy with the given properties replaced.
  ///
  /// A property cannot be reset to `null` with [copyWith]; construct a new
  /// style instead.
  TapformTextFieldStyle copyWith({
    TapformInputBorderType? borderType,
    double? borderRadius,
    Color? borderColor,
    Color? focusedBorderColor,
    Color? errorColor,
    Color? disabledBorderColor,
    double? borderWidth,
    double? focusedBorderWidth,
    Color? fillColor,
    Color? disabledFillColor,
    EdgeInsets? contentPadding,
    TextStyle? textStyle,
    TextStyle? labelStyle,
    TextStyle? hintStyle,
    TextStyle? helperStyle,
    Color? iconColor,
    Color? cursorColor,
  }) {
    return TapformTextFieldStyle(
      borderType: borderType ?? this.borderType,
      borderRadius: borderRadius ?? this.borderRadius,
      borderColor: borderColor ?? this.borderColor,
      focusedBorderColor: focusedBorderColor ?? this.focusedBorderColor,
      errorColor: errorColor ?? this.errorColor,
      disabledBorderColor: disabledBorderColor ?? this.disabledBorderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      focusedBorderWidth: focusedBorderWidth ?? this.focusedBorderWidth,
      fillColor: fillColor ?? this.fillColor,
      disabledFillColor: disabledFillColor ?? this.disabledFillColor,
      contentPadding: contentPadding ?? this.contentPadding,
      textStyle: textStyle ?? this.textStyle,
      labelStyle: labelStyle ?? this.labelStyle,
      hintStyle: hintStyle ?? this.hintStyle,
      helperStyle: helperStyle ?? this.helperStyle,
      iconColor: iconColor ?? this.iconColor,
      cursorColor: cursorColor ?? this.cursorColor,
    );
  }

  /// Returns a style in which every non-null property of [other] replaces
  /// the property of this style. Text styles are combined with
  /// [TextStyle.merge]. Returns this style when [other] is `null`.
  TapformTextFieldStyle merge(TapformTextFieldStyle? other) {
    if (other == null) return this;
    return copyWith(
      borderType: other.borderType,
      borderRadius: other.borderRadius,
      borderColor: other.borderColor,
      focusedBorderColor: other.focusedBorderColor,
      errorColor: other.errorColor,
      disabledBorderColor: other.disabledBorderColor,
      borderWidth: other.borderWidth,
      focusedBorderWidth: other.focusedBorderWidth,
      fillColor: other.fillColor,
      disabledFillColor: other.disabledFillColor,
      contentPadding: other.contentPadding,
      textStyle: textStyle?.merge(other.textStyle) ?? other.textStyle,
      labelStyle: labelStyle?.merge(other.labelStyle) ?? other.labelStyle,
      hintStyle: hintStyle?.merge(other.hintStyle) ?? other.hintStyle,
      helperStyle: helperStyle?.merge(other.helperStyle) ?? other.helperStyle,
      iconColor: other.iconColor,
      cursorColor: other.cursorColor,
    );
  }

  /// Linearly interpolates between two styles, for animated theme changes.
  ///
  /// Properties that are `null` on one side, and [borderType], switch at
  /// `t = 0.5`.
  static TapformTextFieldStyle? lerp(
    TapformTextFieldStyle? a,
    TapformTextFieldStyle? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    return TapformTextFieldStyle(
      borderType: lerpDiscrete(a.borderType, b.borderType, t),
      borderRadius: lerpNullableDouble(a.borderRadius, b.borderRadius, t),
      borderColor: lerpColor(a.borderColor, b.borderColor, t),
      focusedBorderColor: lerpColor(
        a.focusedBorderColor,
        b.focusedBorderColor,
        t,
      ),
      errorColor: lerpColor(a.errorColor, b.errorColor, t),
      disabledBorderColor: lerpColor(
        a.disabledBorderColor,
        b.disabledBorderColor,
        t,
      ),
      borderWidth: lerpNullableDouble(a.borderWidth, b.borderWidth, t),
      focusedBorderWidth: lerpNullableDouble(
        a.focusedBorderWidth,
        b.focusedBorderWidth,
        t,
      ),
      fillColor: lerpColor(a.fillColor, b.fillColor, t),
      disabledFillColor: lerpColor(a.disabledFillColor, b.disabledFillColor, t),
      contentPadding: lerpEdgeInsets(a.contentPadding, b.contentPadding, t),
      textStyle: lerpTextStyle(a.textStyle, b.textStyle, t),
      labelStyle: lerpTextStyle(a.labelStyle, b.labelStyle, t),
      hintStyle: lerpTextStyle(a.hintStyle, b.hintStyle, t),
      helperStyle: lerpTextStyle(a.helperStyle, b.helperStyle, t),
      iconColor: lerpColor(a.iconColor, b.iconColor, t),
      cursorColor: lerpColor(a.cursorColor, b.cursorColor, t),
    );
  }

  /// Encodes this style as JSON accepted by [TapformTextFieldStyle.fromJson].
  Map<String, Object?> toJson() => textFieldStyleToJson(this);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TapformTextFieldStyle &&
        other.borderType == borderType &&
        other.borderRadius == borderRadius &&
        other.borderColor == borderColor &&
        other.focusedBorderColor == focusedBorderColor &&
        other.errorColor == errorColor &&
        other.disabledBorderColor == disabledBorderColor &&
        other.borderWidth == borderWidth &&
        other.focusedBorderWidth == focusedBorderWidth &&
        other.fillColor == fillColor &&
        other.disabledFillColor == disabledFillColor &&
        other.contentPadding == contentPadding &&
        other.textStyle == textStyle &&
        other.labelStyle == labelStyle &&
        other.hintStyle == hintStyle &&
        other.helperStyle == helperStyle &&
        other.iconColor == iconColor &&
        other.cursorColor == cursorColor;
  }

  @override
  int get hashCode => Object.hash(
        borderType,
        borderRadius,
        borderColor,
        focusedBorderColor,
        errorColor,
        disabledBorderColor,
        borderWidth,
        focusedBorderWidth,
        fillColor,
        disabledFillColor,
        contentPadding,
        textStyle,
        labelStyle,
        hintStyle,
        helperStyle,
        iconColor,
        cursorColor,
      );

  @override
  String toString() => 'TapformTextFieldStyle(${toJson()})';
}

const Map<String, TapformInputBorderType> _borderTypes = {
  'outline': TapformInputBorderType.outline,
  'underline': TapformInputBorderType.underline,
  'none': TapformInputBorderType.none,
};

const Set<String> _textFieldStyleKeys = {
  'borderType',
  'borderRadius',
  'borderColor',
  'focusedBorderColor',
  'errorColor',
  'disabledBorderColor',
  'borderWidth',
  'focusedBorderWidth',
  'fillColor',
  'disabledFillColor',
  'contentPadding',
  'textStyle',
  'labelStyle',
  'hintStyle',
  'helperStyle',
  'iconColor',
  'cursorColor',
};

/// Parses an [TapformTextFieldStyle] from [reader]. Internal.
TapformTextFieldStyle parseTextFieldStyle(JsonReader reader) {
  reader.checkKeys(_textFieldStyleKeys);
  return TapformTextFieldStyle(
    borderType: reader.choice('borderType', _borderTypes),
    borderRadius: reader.number('borderRadius', min: 0, max: 1000),
    borderColor: reader.color('borderColor'),
    focusedBorderColor: reader.color('focusedBorderColor'),
    errorColor: reader.color('errorColor'),
    disabledBorderColor: reader.color('disabledBorderColor'),
    borderWidth: reader.number('borderWidth', min: 0, max: 100),
    focusedBorderWidth: reader.number('focusedBorderWidth', min: 0, max: 100),
    fillColor: reader.color('fillColor'),
    disabledFillColor: reader.color('disabledFillColor'),
    contentPadding: reader.edgeInsets('contentPadding', max: 1000),
    textStyle: reader.textStyle('textStyle'),
    labelStyle: reader.textStyle('labelStyle'),
    hintStyle: reader.textStyle('hintStyle'),
    helperStyle: reader.textStyle('helperStyle'),
    iconColor: reader.color('iconColor'),
    cursorColor: reader.color('cursorColor'),
  );
}

/// Encodes [style] as JSON. Internal.
Map<String, Object?> textFieldStyleToJson(TapformTextFieldStyle style) => {
      if (style.borderType != null) 'borderType': style.borderType!.name,
      if (style.borderRadius != null) 'borderRadius': style.borderRadius,
      if (style.borderColor != null)
        'borderColor': colorToJson(style.borderColor!),
      if (style.focusedBorderColor != null)
        'focusedBorderColor': colorToJson(style.focusedBorderColor!),
      if (style.errorColor != null)
        'errorColor': colorToJson(style.errorColor!),
      if (style.disabledBorderColor != null)
        'disabledBorderColor': colorToJson(style.disabledBorderColor!),
      if (style.borderWidth != null) 'borderWidth': style.borderWidth,
      if (style.focusedBorderWidth != null)
        'focusedBorderWidth': style.focusedBorderWidth,
      if (style.fillColor != null) 'fillColor': colorToJson(style.fillColor!),
      if (style.disabledFillColor != null)
        'disabledFillColor': colorToJson(style.disabledFillColor!),
      if (style.contentPadding != null)
        'contentPadding': edgeInsetsToJson(style.contentPadding!),
      if (style.textStyle != null)
        'textStyle': textStyleToJson(style.textStyle!),
      if (style.labelStyle != null)
        'labelStyle': textStyleToJson(style.labelStyle!),
      if (style.hintStyle != null)
        'hintStyle': textStyleToJson(style.hintStyle!),
      if (style.helperStyle != null)
        'helperStyle': textStyleToJson(style.helperStyle!),
      if (style.iconColor != null) 'iconColor': colorToJson(style.iconColor!),
      if (style.cursorColor != null)
        'cursorColor': colorToJson(style.cursorColor!),
    };
