import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show MaterialTapTargetSize;
import 'package:flutter/painting.dart';

import '../config/json_reader.dart';
import '../config/lerp.dart';
import 'tapform_button_types.dart';
import 'tapform_glass_style.dart';

/// Visual properties of a `TapformButton`.
///
/// Every property is optional. A `null` property inherits its value from the
/// next layer: the `TapformButtonThemeData` entries, then the app's Material
/// button themes, then the Material 3 defaults derived from the active
/// `ColorScheme`. Because colours fall back to the `ColorScheme`, light and
/// dark mode work without setting any colour.
///
/// Instances are immutable. Use [copyWith] to change properties and [merge]
/// to layer one style over another.
///
/// [gradient], [shadows], [customShape] and `TapformGlassStyle.borderGradient`
/// can only be set from Dart; JSON cannot describe them.
@immutable
class TapformButtonStyle {
  /// Creates a button style. All properties default to `null` (inherit).
  const TapformButtonStyle({
    this.backgroundColor,
    this.foregroundColor,
    this.disabledBackgroundColor,
    this.disabledForegroundColor,
    this.backgroundOpacity,
    this.overlayColor,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    this.shape,
    this.customShape,
    this.padding,
    this.width,
    this.height,
    this.minWidth,
    this.minHeight,
    this.maxWidth,
    this.maxHeight,
    this.alignment,
    this.iconSize,
    this.iconSpacing,
    this.textStyle,
    this.textAlign,
    this.iconPosition,
    this.elevation,
    this.shadowColor,
    this.shadows,
    this.gradient,
    this.glass,
    this.loadingIndicatorSize,
    this.loadingIndicatorColor,
    this.tapTargetSize,
  }) : assert(
          backgroundOpacity == null ||
              (backgroundOpacity >= 0 && backgroundOpacity <= 1),
          'backgroundOpacity must be between 0 and 1.',
        );

  /// Parses a style from a decoded JSON object.
  ///
  /// Only the keys named after this class's properties are accepted, except
  /// the Dart-only [gradient], [shadows] and [customShape]. Colours are
  /// `#RGB`, `#RRGGBB` or `#AARRGGBB` strings; numbers must be finite and
  /// within documented bounds; `padding` is a number, a
  /// `{horizontal, vertical}` object or a `{left, top, right, bottom}`
  /// object; `textStyle` accepts `fontSize`, `fontWeight` (100–900),
  /// `letterSpacing`, `fontFamily` and `color`; `shape` is a
  /// [TapformButtonShape] name; `alignment` is `start`, `center` or `end`;
  /// `textAlign` is `start`, `center` or `end`; `iconPosition` is a
  /// [TapformIconPosition] name; `tapTargetSize` is `padded`
  /// or `shrinkWrap`; `glass` follows `TapformGlassStyle.fromJson`.
  ///
  /// Throws `TapformStyleFormatException` on the first invalid or unknown
  /// value.
  factory TapformButtonStyle.fromJson(Map<String, Object?> json) =>
      parseButtonStyle(JsonReader.root(json));

  /// Background colour in enabled states. Ignored by the gradient and glass
  /// appearances, which use [gradient] and [glass].
  final Color? backgroundColor;

  /// Colour of the label, icons, focus ring and loading indicator in enabled
  /// states.
  final Color? foregroundColor;

  /// Background colour when the button is disabled.
  final Color? disabledBackgroundColor;

  /// Label and icon colour when the button is disabled.
  final Color? disabledForegroundColor;

  /// Opacity applied to the enabled background colour, from 0 to 1. Useful
  /// for a softer tonal button. Applies to the primary, tonal, outlined and
  /// text appearances.
  final double? backgroundOpacity;

  /// Base colour of the hover, focus and press highlight. The Material 3
  /// opacities are applied (8% hovered, 10% focused and pressed).
  final Color? overlayColor;

  /// Border colour. A border is drawn when this or [borderWidth] is set.
  final Color? borderColor;

  /// Border width in logical pixels.
  final double? borderWidth;

  /// Corner radius in logical pixels for [TapformButtonShape.rounded] and
  /// [TapformButtonShape.squircle]. Setting it without a [shape] selects
  /// [TapformButtonShape.rounded]; `0` gives square corners.
  final double? borderRadius;

  /// The button's geometry. See [TapformButtonShape] for the defaults.
  final TapformButtonShape? shape;

  /// A custom geometry that replaces [shape] and [borderRadius]. Its border
  /// side is replaced by [borderColor] and [borderWidth].
  final OutlinedBorder? customShape;

  /// Padding between the button's edge and its content.
  final EdgeInsets? padding;

  /// A fixed width in logical pixels.
  final double? width;

  /// A fixed height in logical pixels. A fixed height can clip a label at
  /// large text sizes; prefer [minHeight].
  final double? height;

  /// Minimum width in logical pixels.
  final double? minWidth;

  /// Minimum visual height in logical pixels. The interactive area stays
  /// at least 48×48 unless [tapTargetSize] is
  /// `MaterialTapTargetSize.shrinkWrap`.
  final double? minHeight;

  /// Maximum width in logical pixels.
  final double? maxWidth;

  /// Maximum height in logical pixels.
  final double? maxHeight;

  /// Alignment of the content inside the button. Defaults to the centre.
  final AlignmentGeometry? alignment;

  /// Size of icons, and the default size of the loading indicator.
  final double? iconSize;

  /// Horizontal gap between an icon and the label, and between the loading
  /// indicator and the loading text.
  final double? iconSpacing;

  /// Text style of the label. Its colour is replaced by [foregroundColor].
  final TextStyle? textStyle;

  /// Alignment of a multi-line label. Defaults to [TextAlign.center].
  final TextAlign? textAlign;

  /// Where the leading and trailing icons go. Defaults to
  /// [TapformIconPosition.besideLabel]; [TapformIconPosition.edges] pins
  /// them to the sides of a full-width or fixed-width button.
  final TapformIconPosition? iconPosition;

  /// Elevation in enabled states. The shadow is drawn by Material with
  /// [shadowColor].
  final double? elevation;

  /// Colour of the elevation shadow.
  final Color? shadowColor;

  /// Custom shadows drawn around (never under) the button's shape, in
  /// addition to the elevation shadow. Not applied to icon-only buttons.
  final List<BoxShadow>? shadows;

  /// The fill of the gradient appearance. Any Flutter [Gradient] works:
  /// [LinearGradient], [RadialGradient] or [SweepGradient]. Defaults to the
  /// `ColorScheme`'s primary to tertiary colours.
  final Gradient? gradient;

  /// Settings of the glass appearance.
  final TapformGlassStyle? glass;

  /// Size of the loading indicator. Defaults to [iconSize].
  final double? loadingIndicatorSize;

  /// Colour of the loading indicator. Defaults to the foreground colour.
  final Color? loadingIndicatorColor;

  /// The size of the interactive area. Defaults to
  /// `MaterialTapTargetSize.padded`, which keeps it at least 48×48 on every
  /// platform. `shrinkWrap` makes it match the visual size.
  final MaterialTapTargetSize? tapTargetSize;

  /// Returns a copy with the given properties replaced.
  ///
  /// A property cannot be reset to `null` with [copyWith]; construct a new
  /// style instead.
  TapformButtonStyle copyWith({
    Color? backgroundColor,
    Color? foregroundColor,
    Color? disabledBackgroundColor,
    Color? disabledForegroundColor,
    double? backgroundOpacity,
    Color? overlayColor,
    Color? borderColor,
    double? borderWidth,
    double? borderRadius,
    TapformButtonShape? shape,
    OutlinedBorder? customShape,
    EdgeInsets? padding,
    double? width,
    double? height,
    double? minWidth,
    double? minHeight,
    double? maxWidth,
    double? maxHeight,
    AlignmentGeometry? alignment,
    double? iconSize,
    double? iconSpacing,
    TextStyle? textStyle,
    TextAlign? textAlign,
    TapformIconPosition? iconPosition,
    double? elevation,
    Color? shadowColor,
    List<BoxShadow>? shadows,
    Gradient? gradient,
    TapformGlassStyle? glass,
    double? loadingIndicatorSize,
    Color? loadingIndicatorColor,
    MaterialTapTargetSize? tapTargetSize,
  }) {
    return TapformButtonStyle(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      foregroundColor: foregroundColor ?? this.foregroundColor,
      disabledBackgroundColor:
          disabledBackgroundColor ?? this.disabledBackgroundColor,
      disabledForegroundColor:
          disabledForegroundColor ?? this.disabledForegroundColor,
      backgroundOpacity: backgroundOpacity ?? this.backgroundOpacity,
      overlayColor: overlayColor ?? this.overlayColor,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      borderRadius: borderRadius ?? this.borderRadius,
      shape: shape ?? this.shape,
      customShape: customShape ?? this.customShape,
      padding: padding ?? this.padding,
      width: width ?? this.width,
      height: height ?? this.height,
      minWidth: minWidth ?? this.minWidth,
      minHeight: minHeight ?? this.minHeight,
      maxWidth: maxWidth ?? this.maxWidth,
      maxHeight: maxHeight ?? this.maxHeight,
      alignment: alignment ?? this.alignment,
      iconSize: iconSize ?? this.iconSize,
      iconSpacing: iconSpacing ?? this.iconSpacing,
      textStyle: textStyle ?? this.textStyle,
      textAlign: textAlign ?? this.textAlign,
      iconPosition: iconPosition ?? this.iconPosition,
      elevation: elevation ?? this.elevation,
      shadowColor: shadowColor ?? this.shadowColor,
      shadows: shadows ?? this.shadows,
      gradient: gradient ?? this.gradient,
      glass: glass ?? this.glass,
      loadingIndicatorSize: loadingIndicatorSize ?? this.loadingIndicatorSize,
      loadingIndicatorColor:
          loadingIndicatorColor ?? this.loadingIndicatorColor,
      tapTargetSize: tapTargetSize ?? this.tapTargetSize,
    );
  }

  /// Returns a style in which every non-null property of [other] replaces
  /// the property of this style. [textStyle]s are combined with
  /// [TextStyle.merge] and [glass] settings with [TapformGlassStyle.merge].
  /// Returns this style when [other] is `null`.
  TapformButtonStyle merge(TapformButtonStyle? other) {
    if (other == null) return this;
    return copyWith(
      backgroundColor: other.backgroundColor,
      foregroundColor: other.foregroundColor,
      disabledBackgroundColor: other.disabledBackgroundColor,
      disabledForegroundColor: other.disabledForegroundColor,
      backgroundOpacity: other.backgroundOpacity,
      overlayColor: other.overlayColor,
      borderColor: other.borderColor,
      borderWidth: other.borderWidth,
      borderRadius: other.borderRadius,
      shape: other.shape,
      customShape: other.customShape,
      padding: other.padding,
      width: other.width,
      height: other.height,
      minWidth: other.minWidth,
      minHeight: other.minHeight,
      maxWidth: other.maxWidth,
      maxHeight: other.maxHeight,
      alignment: other.alignment,
      iconSize: other.iconSize,
      iconSpacing: other.iconSpacing,
      textStyle: textStyle?.merge(other.textStyle) ?? other.textStyle,
      textAlign: other.textAlign,
      iconPosition: other.iconPosition,
      elevation: other.elevation,
      shadowColor: other.shadowColor,
      shadows: other.shadows,
      gradient: other.gradient,
      glass: glass?.merge(other.glass) ?? other.glass,
      loadingIndicatorSize: other.loadingIndicatorSize,
      loadingIndicatorColor: other.loadingIndicatorColor,
      tapTargetSize: other.tapTargetSize,
    );
  }

  /// Linearly interpolates between two styles, for animated theme changes.
  ///
  /// Properties that are `null` on one side switch at `t = 0.5` instead of
  /// fading, so an inherited value is never blended with transparency.
  /// Enums and [customShape] also switch at `t = 0.5`.
  static TapformButtonStyle? lerp(
    TapformButtonStyle? a,
    TapformButtonStyle? b,
    double t,
  ) {
    if (identical(a, b)) return a;
    if (a == null || b == null) return t < 0.5 ? a : b;
    return TapformButtonStyle(
      backgroundColor: lerpColor(a.backgroundColor, b.backgroundColor, t),
      foregroundColor: lerpColor(a.foregroundColor, b.foregroundColor, t),
      disabledBackgroundColor: lerpColor(
        a.disabledBackgroundColor,
        b.disabledBackgroundColor,
        t,
      ),
      disabledForegroundColor: lerpColor(
        a.disabledForegroundColor,
        b.disabledForegroundColor,
        t,
      ),
      backgroundOpacity: lerpNullableDouble(
        a.backgroundOpacity,
        b.backgroundOpacity,
        t,
      ),
      overlayColor: lerpColor(a.overlayColor, b.overlayColor, t),
      borderColor: lerpColor(a.borderColor, b.borderColor, t),
      borderWidth: lerpNullableDouble(a.borderWidth, b.borderWidth, t),
      borderRadius: lerpNullableDouble(a.borderRadius, b.borderRadius, t),
      shape: lerpDiscrete(a.shape, b.shape, t),
      customShape: lerpDiscrete(a.customShape, b.customShape, t),
      padding: lerpEdgeInsets(a.padding, b.padding, t),
      width: lerpNullableDouble(a.width, b.width, t),
      height: lerpNullableDouble(a.height, b.height, t),
      minWidth: lerpNullableDouble(a.minWidth, b.minWidth, t),
      minHeight: lerpNullableDouble(a.minHeight, b.minHeight, t),
      maxWidth: lerpNullableDouble(a.maxWidth, b.maxWidth, t),
      maxHeight: lerpNullableDouble(a.maxHeight, b.maxHeight, t),
      alignment: a.alignment == null || b.alignment == null
          ? lerpDiscrete(a.alignment, b.alignment, t)
          : AlignmentGeometry.lerp(a.alignment, b.alignment, t),
      iconSize: lerpNullableDouble(a.iconSize, b.iconSize, t),
      iconSpacing: lerpNullableDouble(a.iconSpacing, b.iconSpacing, t),
      textStyle: lerpTextStyle(a.textStyle, b.textStyle, t),
      textAlign: lerpDiscrete(a.textAlign, b.textAlign, t),
      iconPosition: lerpDiscrete(a.iconPosition, b.iconPosition, t),
      elevation: lerpNullableDouble(a.elevation, b.elevation, t),
      shadowColor: lerpColor(a.shadowColor, b.shadowColor, t),
      shadows: a.shadows == null || b.shadows == null
          ? lerpDiscrete(a.shadows, b.shadows, t)
          : BoxShadow.lerpList(a.shadows, b.shadows, t),
      gradient: a.gradient == null || b.gradient == null
          ? lerpDiscrete(a.gradient, b.gradient, t)
          : Gradient.lerp(a.gradient, b.gradient, t),
      glass: TapformGlassStyle.lerp(a.glass, b.glass, t),
      loadingIndicatorSize: lerpNullableDouble(
        a.loadingIndicatorSize,
        b.loadingIndicatorSize,
        t,
      ),
      loadingIndicatorColor: lerpColor(
        a.loadingIndicatorColor,
        b.loadingIndicatorColor,
        t,
      ),
      tapTargetSize: lerpDiscrete(a.tapTargetSize, b.tapTargetSize, t),
    );
  }

  /// Encodes this style as JSON accepted by [TapformButtonStyle.fromJson].
  ///
  /// `null` properties are omitted, and so are the Dart-only [gradient],
  /// [shadows] and [customShape]. Colours are written as `#AARRGGBB` and
  /// padding as a `{left, top, right, bottom}` object. Throws
  /// [UnsupportedError] if [alignment] is not one of the three JSON
  /// alignments.
  Map<String, Object?> toJson() => buttonStyleToJson(this);

  List<Object?> get _props => [
        backgroundColor,
        foregroundColor,
        disabledBackgroundColor,
        disabledForegroundColor,
        backgroundOpacity,
        overlayColor,
        borderColor,
        borderWidth,
        borderRadius,
        shape,
        customShape,
        padding,
        width,
        height,
        minWidth,
        minHeight,
        maxWidth,
        maxHeight,
        alignment,
        iconSize,
        iconSpacing,
        textStyle,
        textAlign,
        iconPosition,
        elevation,
        shadowColor,
        gradient,
        glass,
        loadingIndicatorSize,
        loadingIndicatorColor,
        tapTargetSize,
      ];

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TapformButtonStyle &&
        listEquals(other._props, _props) &&
        listEquals(other.shadows, shadows);
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAll(_props),
        shadows == null ? null : Object.hashAll(shadows!),
      );

  @override
  String toString() {
    final dartOnly = [
      if (gradient != null) 'gradient: $gradient',
      if (shadows != null) 'shadows: $shadows',
      if (customShape != null) 'customShape: $customShape',
    ];
    return 'TapformButtonStyle(${_safeJson()}'
        '${dartOnly.isEmpty ? '' : ', ${dartOnly.join(', ')}'})';
  }

  String _safeJson() {
    try {
      return toJson().toString();
    } on UnsupportedError {
      return 'alignment: $alignment, …';
    }
  }
}

const Set<String> _buttonStyleKeys = {
  'backgroundColor',
  'foregroundColor',
  'disabledBackgroundColor',
  'disabledForegroundColor',
  'backgroundOpacity',
  'overlayColor',
  'borderColor',
  'borderWidth',
  'borderRadius',
  'shape',
  'padding',
  'width',
  'height',
  'minWidth',
  'minHeight',
  'maxWidth',
  'maxHeight',
  'alignment',
  'iconSize',
  'iconSpacing',
  'textStyle',
  'textAlign',
  'iconPosition',
  'elevation',
  'shadowColor',
  'glass',
  'loadingIndicatorSize',
  'loadingIndicatorColor',
  'tapTargetSize',
};

const Map<String, AlignmentGeometry> _alignments = {
  'start': AlignmentDirectional.centerStart,
  'center': Alignment.center,
  'end': AlignmentDirectional.centerEnd,
};

const Map<String, TextAlign> _textAligns = {
  'start': TextAlign.start,
  'center': TextAlign.center,
  'end': TextAlign.end,
};

const Map<String, MaterialTapTargetSize> _tapTargetSizes = {
  'padded': MaterialTapTargetSize.padded,
  'shrinkWrap': MaterialTapTargetSize.shrinkWrap,
};

/// Parses a [TapformButtonStyle] from [reader]. Internal.
TapformButtonStyle parseButtonStyle(JsonReader reader) {
  reader.checkKeys(_buttonStyleKeys);
  final glass = reader.object('glass');
  return TapformButtonStyle(
    backgroundColor: reader.color('backgroundColor'),
    foregroundColor: reader.color('foregroundColor'),
    disabledBackgroundColor: reader.color('disabledBackgroundColor'),
    disabledForegroundColor: reader.color('disabledForegroundColor'),
    backgroundOpacity: reader.number('backgroundOpacity', min: 0, max: 1),
    overlayColor: reader.color('overlayColor'),
    borderColor: reader.color('borderColor'),
    borderWidth: reader.number('borderWidth', min: 0, max: 100),
    borderRadius: reader.number('borderRadius', min: 0, max: 1000),
    shape: reader.choice('shape', TapformButtonShape.values.asNameMap()),
    padding: reader.edgeInsets('padding', max: 1000),
    width: reader.number('width', min: 0, max: 10000),
    height: reader.number('height', min: 0, max: 10000),
    minWidth: reader.number('minWidth', min: 0, max: 10000),
    minHeight: reader.number('minHeight', min: 0, max: 10000),
    maxWidth: reader.number('maxWidth', min: 0, max: 10000),
    maxHeight: reader.number('maxHeight', min: 0, max: 10000),
    alignment: reader.choice('alignment', _alignments),
    iconSize: reader.number('iconSize', min: 1, max: 200),
    iconSpacing: reader.number('iconSpacing', min: 0, max: 100),
    textStyle: reader.textStyle('textStyle'),
    textAlign: reader.choice('textAlign', _textAligns),
    iconPosition: reader.choice(
      'iconPosition',
      TapformIconPosition.values.asNameMap(),
    ),
    elevation: reader.number('elevation', min: 0, max: 100),
    shadowColor: reader.color('shadowColor'),
    glass: glass == null ? null : parseGlassStyle(glass),
    loadingIndicatorSize: reader.number(
      'loadingIndicatorSize',
      min: 1,
      max: 200,
    ),
    loadingIndicatorColor: reader.color('loadingIndicatorColor'),
    tapTargetSize: reader.choice('tapTargetSize', _tapTargetSizes),
  );
}

String _nameOf<T>(Map<String, T> names, T value, String property) {
  for (final entry in names.entries) {
    if (entry.value == value) return entry.key;
  }
  throw UnsupportedError(
    '$property $value cannot be encoded; JSON supports '
    '${names.keys.join(', ')}',
  );
}

/// Encodes [style] as JSON. Internal.
Map<String, Object?> buttonStyleToJson(TapformButtonStyle style) => {
      if (style.backgroundColor != null)
        'backgroundColor': colorToJson(style.backgroundColor!),
      if (style.foregroundColor != null)
        'foregroundColor': colorToJson(style.foregroundColor!),
      if (style.disabledBackgroundColor != null)
        'disabledBackgroundColor': colorToJson(style.disabledBackgroundColor!),
      if (style.disabledForegroundColor != null)
        'disabledForegroundColor': colorToJson(style.disabledForegroundColor!),
      if (style.backgroundOpacity != null)
        'backgroundOpacity': style.backgroundOpacity,
      if (style.overlayColor != null)
        'overlayColor': colorToJson(style.overlayColor!),
      if (style.borderColor != null)
        'borderColor': colorToJson(style.borderColor!),
      if (style.borderWidth != null) 'borderWidth': style.borderWidth,
      if (style.borderRadius != null) 'borderRadius': style.borderRadius,
      if (style.shape != null) 'shape': style.shape!.name,
      if (style.padding != null) 'padding': edgeInsetsToJson(style.padding!),
      if (style.width != null) 'width': style.width,
      if (style.height != null) 'height': style.height,
      if (style.minWidth != null) 'minWidth': style.minWidth,
      if (style.minHeight != null) 'minHeight': style.minHeight,
      if (style.maxWidth != null) 'maxWidth': style.maxWidth,
      if (style.maxHeight != null) 'maxHeight': style.maxHeight,
      if (style.alignment != null)
        'alignment': _nameOf(_alignments, style.alignment, 'alignment'),
      if (style.iconSize != null) 'iconSize': style.iconSize,
      if (style.iconSpacing != null) 'iconSpacing': style.iconSpacing,
      if (style.textStyle != null)
        'textStyle': textStyleToJson(style.textStyle!),
      if (style.textAlign != null)
        'textAlign': _nameOf(_textAligns, style.textAlign, 'textAlign'),
      if (style.iconPosition != null) 'iconPosition': style.iconPosition!.name,
      if (style.elevation != null) 'elevation': style.elevation,
      if (style.shadowColor != null)
        'shadowColor': colorToJson(style.shadowColor!),
      if (style.glass != null) 'glass': style.glass!.toJson(),
      if (style.loadingIndicatorSize != null)
        'loadingIndicatorSize': style.loadingIndicatorSize,
      if (style.loadingIndicatorColor != null)
        'loadingIndicatorColor': colorToJson(style.loadingIndicatorColor!),
      if (style.tapTargetSize != null)
        'tapTargetSize': style.tapTargetSize!.name,
    };
