import 'package:flutter/material.dart';

import '../../button/tapform_glass_style.dart';
import '../../theme/tapform_components_theme.dart';
import '../tapform_text_field_motion.dart';
import '../tapform_text_field_style.dart';
import '../tapform_text_field_theme.dart';
import '../tapform_text_field_types.dart';
import 'field_borders.dart';

// Style resolution for every field. Internal.

/// Default success colour (WCAG AA on white: 5.1:1).
const Color _successLight = Color(0xFF2E7D32);

/// Default success colour on dark surfaces.
const Color _successDark = Color(0xFF81C784);

/// Default warning colour (WCAG AA on white: 5.6:1).
const Color _warningLight = Color(0xFF8A5300);

/// Default warning colour on dark surfaces.
const Color _warningDark = Color(0xFFFFB74D);

/// Metrics of a [TapformTextFieldSize].
@immutable
class FieldSizeTokens {
  const FieldSizeTokens._({
    required this.height,
    required this.verticalPadding,
    required this.horizontalPadding,
    required this.iconSize,
  });

  /// Returns the metrics for [size].
  factory FieldSizeTokens.of(TapformTextFieldSize size) => switch (size) {
        TapformTextFieldSize.extraSmall => const FieldSizeTokens._(
            height: 32,
            verticalPadding: 8,
            horizontalPadding: 10,
            iconSize: 16,
          ),
        TapformTextFieldSize.small => const FieldSizeTokens._(
            height: 40,
            verticalPadding: 10,
            horizontalPadding: 12,
            iconSize: 18,
          ),
        TapformTextFieldSize.medium => const FieldSizeTokens._(
            height: 48,
            verticalPadding: 12,
            horizontalPadding: 14,
            iconSize: 20,
          ),
        TapformTextFieldSize.large => const FieldSizeTokens._(
            height: 56,
            verticalPadding: 16,
            horizontalPadding: 16,
            iconSize: 24,
          ),
        TapformTextFieldSize.extraLarge => const FieldSizeTokens._(
            height: 64,
            verticalPadding: 18,
            horizontalPadding: 20,
            iconSize: 24,
          ),
      };

  /// Minimum visual height.
  final double height;

  /// Vertical content padding.
  final double verticalPadding;

  /// Horizontal content padding.
  final double horizontalPadding;

  /// Prefix and suffix icon size.
  final double iconSize;

  /// The input text style for this size.
  static TextStyle textStyle(TextTheme textTheme, TapformTextFieldSize size) {
    return switch (size) {
          TapformTextFieldSize.extraSmall => textTheme.bodySmall,
          TapformTextFieldSize.small => textTheme.bodyMedium,
          TapformTextFieldSize.medium ||
          TapformTextFieldSize.large =>
            textTheme.bodyLarge,
          TapformTextFieldSize.extraLarge =>
            textTheme.bodyLarge?.copyWith(fontSize: 18, height: 1.5),
        } ??
        const TextStyle();
  }
}

/// The package defaults for [variant], derived from [theme].
TapformTextFieldStyle variantDefaults(
  TapformTextFieldVariant variant,
  ThemeData theme,
) {
  final cs = theme.colorScheme;
  final dark = theme.brightness == Brightness.dark;
  final disabledContent = cs.onSurface.withValues(alpha: 0.38);
  final hoverOverlay = cs.onSurface.withValues(alpha: 0.06);
  Color over(Color base) => Color.alphaBlend(hoverOverlay, base);

  final common = TapformTextFieldStyle(
    textColor: cs.onSurface,
    hintColor: cs.onSurfaceVariant,
    labelColor: cs.onSurfaceVariant,
    helperColor: cs.onSurfaceVariant,
    iconColor: cs.onSurfaceVariant,
    cursorColor: cs.primary,
    backgroundColor: const Color(0x00000000),
    borderColor: cs.outline,
    borderWidth: 1,
    focusedBorderColor: cs.primary,
    focusedBorderWidth: 2,
    hoverBorderColor: cs.onSurface,
    errorColor: cs.error,
    successColor: dark ? _successDark : _successLight,
    warningColor: dark ? _warningDark : _warningLight,
    disabledBorderColor: cs.onSurface.withValues(alpha: 0.12),
    disabledBackgroundColor: const Color(0x00000000),
    states: {
      TapformFieldState.focused:
          TapformTextFieldStateStyle(labelColor: cs.primary),
      TapformFieldState.disabled: TapformTextFieldStateStyle(
        textColor: disabledContent,
        labelColor: disabledContent,
        iconColor: disabledContent,
        helperColor: disabledContent,
      ),
    },
  );

  // Variants with no idle border still show one for errors, so the state
  // is visible in the border as well as in the message and its icon.
  const errorBorder = {
    TapformFieldState.error: TapformTextFieldStateStyle(borderWidth: 1.5),
    TapformFieldState.warning: TapformTextFieldStateStyle(borderWidth: 1.5),
    TapformFieldState.success: TapformTextFieldStateStyle(borderWidth: 1.5),
  };

  final specific = switch (variant) {
    TapformTextFieldVariant.outlined => const TapformTextFieldStyle(
        shape: TapformTextFieldShape.smallRounded,
      ),
    TapformTextFieldVariant.floating => const TapformTextFieldStyle(
        shape: TapformTextFieldShape.mediumRounded,
        floatingLabelStyle: TextStyle(fontWeight: FontWeight.w600),
      ),
    TapformTextFieldVariant.filled => TapformTextFieldStyle(
        shape: TapformTextFieldShape.mediumRounded,
        backgroundColor: cs.surfaceContainerHighest,
        borderWidth: 0,
        disabledBackgroundColor: cs.onSurface.withValues(alpha: 0.04),
        states: {
          ...errorBorder,
          TapformFieldState.hovered: TapformTextFieldStateStyle(
            backgroundColor: over(cs.surfaceContainerHighest),
          ),
        },
      ),
    TapformTextFieldVariant.underline => const TapformTextFieldStyle(
        shape: TapformTextFieldShape.square,
      ),
    TapformTextFieldVariant.borderless => TapformTextFieldStyle(
        shape: TapformTextFieldShape.mediumRounded,
        borderWidth: 0,
        states: {
          ...errorBorder,
          TapformFieldState.hovered:
              TapformTextFieldStateStyle(backgroundColor: hoverOverlay),
        },
      ),
    TapformTextFieldVariant.rounded => TapformTextFieldStyle(
        shape: TapformTextFieldShape.largeRounded,
        backgroundColor: cs.surfaceContainerLow,
        borderColor: cs.outlineVariant,
        hoverBorderColor: cs.onSurfaceVariant,
        disabledBackgroundColor: cs.onSurface.withValues(alpha: 0.04),
      ),
    TapformTextFieldVariant.pill => TapformTextFieldStyle(
        shape: TapformTextFieldShape.pill,
        backgroundColor: cs.surfaceContainerHigh,
        borderWidth: 0,
        disabledBackgroundColor: cs.onSurface.withValues(alpha: 0.04),
        states: {
          ...errorBorder,
          TapformFieldState.hovered: TapformTextFieldStateStyle(
            backgroundColor: over(cs.surfaceContainerHigh),
          ),
        },
      ),
    TapformTextFieldVariant.gradient => TapformTextFieldStyle(
        shape: TapformTextFieldShape.mediumRounded,
        borderWidth: 1.5,
        focusedBorderWidth: 2.5,
        borderGradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [cs.primary, cs.tertiary],
        ),
      ),
    TapformTextFieldVariant.shadow => TapformTextFieldStyle(
        shape: TapformTextFieldShape.largeRounded,
        backgroundColor:
            dark ? cs.surfaceContainerHigh : cs.surfaceContainerLowest,
        borderColor: cs.outlineVariant,
        borderWidth: dark ? 1 : 0,
        hoverBorderColor: cs.outlineVariant,
        disabledBackgroundColor: cs.onSurface.withValues(alpha: 0.04),
        shadows: dark
            ? const [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ]
            : const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 3,
                  offset: Offset(0, 1),
                ),
              ],
        states: {
          ...errorBorder,
          TapformFieldState.focused: TapformTextFieldStateStyle(
            shadows: dark
                ? const [
                    BoxShadow(
                      color: Color(0x80000000),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                  ]
                : const [
                    BoxShadow(
                      color: Color(0x1F000000),
                      blurRadius: 20,
                      offset: Offset(0, 8),
                    ),
                    BoxShadow(
                      color: Color(0x0F000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
          ),
          TapformFieldState.disabled:
              const TapformTextFieldStateStyle(shadows: []),
        },
      ),
    TapformTextFieldVariant.glass => const TapformTextFieldStyle(
        shape: TapformTextFieldShape.largeRounded,
        borderWidth: 0,
        focusedBorderWidth: 1.5,
        states: errorBorder,
      ),
    TapformTextFieldVariant.neumorphic => _neumorphicDefaults(cs, dark),
    TapformTextFieldVariant.minimal => TapformTextFieldStyle(
        shape: TapformTextFieldShape.smallRounded,
        backgroundColor: cs.onSurface.withValues(alpha: 0.05),
        borderWidth: 0,
        focusedBorderWidth: 1.5,
        disabledBackgroundColor: cs.onSurface.withValues(alpha: 0.03),
        states: errorBorder,
      ),
  };
  return common.merge(specific);
}

TapformTextFieldStyle _neumorphicDefaults(ColorScheme cs, bool dark) {
  return TapformTextFieldStyle(
    shape: TapformTextFieldShape.largeRounded,
    backgroundColor: cs.surface,
    borderColor: cs.outlineVariant,
    hoverBorderColor: cs.outline,
    neumorphicDepth: 4,
    neumorphicInset: false,
    lightShadowColor: dark ? const Color(0x14FFFFFF) : const Color(0xE6FFFFFF),
    darkShadowColor: dark ? const Color(0x99000000) : const Color(0x26000000),
    disabledBackgroundColor: cs.surface,
  );
}

/// The light and dark shadows of a neumorphic surface.
List<BoxShadow> neumorphicShadows({
  required double depth,
  required Color light,
  required Color dark,
}) {
  if (depth <= 0) return const [];
  return [
    BoxShadow(
        color: light, offset: Offset(-depth, -depth), blurRadius: depth * 2),
    BoxShadow(color: dark, offset: Offset(depth, depth), blurRadius: depth * 2),
  ];
}

/// The style layer derived from the app's `InputDecorationTheme`.
TapformTextFieldStyle inputDecorationThemeLayer(ThemeData theme) {
  final idt = theme.inputDecorationTheme;
  final border = idt.border;
  return TapformTextFieldStyle(
    contentPadding: idt.contentPadding,
    backgroundColor: idt.filled == true ? idt.fillColor : null,
    borderRadius: border is OutlineInputBorder ? border.borderRadius : null,
    iconColor: idt.iconColor,
    labelStyle: idt.labelStyle,
    floatingLabelStyle: idt.floatingLabelStyle,
    hintStyle: idt.hintStyle,
    helperStyle: idt.helperStyle,
    errorStyle: idt.errorStyle,
    counterStyle: idt.counterStyle,
  );
}

/// Fully resolved, concrete visual values for one frame of a field.
@immutable
class ResolvedFieldStyle {
  /// Creates resolved values.
  const ResolvedFieldStyle({
    required this.variant,
    required this.size,
    required this.shapeKind,
    required this.shape,
    required this.notchRadius,
    required this.backgroundColor,
    required this.borderColor,
    required this.borderWidth,
    required this.borderGradient,
    required this.textColor,
    required this.iconColor,
    required this.cursorColor,
    required this.selectionColor,
    required this.errorColor,
    required this.successColor,
    required this.warningColor,
    required this.shadows,
    required this.innerShadows,
    required this.contentPadding,
    required this.contentPaddingIsDefault,
    required this.minHeight,
    required this.maxHeight,
    required this.iconSize,
    required this.tapTargetSize,
    required this.textStyle,
    required this.labelStyle,
    required this.floatingLabelStyle,
    required this.hintStyle,
    required this.helperStyle,
    required this.errorStyle,
    required this.counterStyle,
    required this.glass,
  });

  /// The variant.
  final TapformTextFieldVariant variant;

  /// The size.
  final TapformTextFieldSize size;

  /// The shape setting.
  final TapformTextFieldShape shapeKind;

  /// The geometry.
  final OutlinedBorder shape;

  /// The corner radii when the shape can be drawn by a notched outline.
  final BorderRadius? notchRadius;

  /// Fill colour (possibly transparent).
  final Color backgroundColor;

  /// Border colour.
  final Color borderColor;

  /// Border width; 0 for none.
  final double borderWidth;

  /// The gradient border, for the gradient variant.
  final Gradient? borderGradient;

  /// Input text colour.
  final Color textColor;

  /// Icon colour.
  final Color iconColor;

  /// Cursor colour.
  final Color cursorColor;

  /// Selection highlight colour, or `null` for the theme's.
  final Color? selectionColor;

  /// Error colour.
  final Color errorColor;

  /// Success colour.
  final Color successColor;

  /// Warning colour.
  final Color warningColor;

  /// Outer shadows, including any focus glow.
  final List<BoxShadow> shadows;

  /// Inner shadows (inset neumorphic surfaces).
  final List<BoxShadow> innerShadows;

  /// Padding around the input text.
  final EdgeInsetsGeometry contentPadding;

  /// Whether [contentPadding] comes from the size tokens rather than a
  /// style. Only default padding gives up room for a floating label.
  final bool contentPaddingIsDefault;

  /// Minimum surface height.
  final double minHeight;

  /// Maximum surface height.
  final double? maxHeight;

  /// Icon size.
  final double iconSize;

  /// Tap target policy.
  final MaterialTapTargetSize tapTargetSize;

  /// Input text style, with its colour.
  final TextStyle textStyle;

  /// Resting label style, with its colour.
  final TextStyle labelStyle;

  /// Floating label style, with its colour.
  final TextStyle floatingLabelStyle;

  /// Hint style, with its colour.
  final TextStyle hintStyle;

  /// Helper, success and warning message style, with its colour.
  final TextStyle helperStyle;

  /// Error message style, with its colour.
  final TextStyle errorStyle;

  /// Counter style, with its colour.
  final TextStyle counterStyle;

  /// Glass settings (unresolved; see `GlassLayers`).
  final TapformGlassStyle glass;

  /// Whether the border is drawn by a notched Material outline.
  bool get notched =>
      notchRadius != null &&
      (variant == TapformTextFieldVariant.outlined ||
          variant == TapformTextFieldVariant.floating);
}

/// Resolves a field's style from every layer for the active [states].
///
/// [layers] are ordered from lowest to highest precedence and must start
/// with the package defaults (which set every colour).
ResolvedFieldStyle resolveFieldStyle({
  required ThemeData theme,
  required TapformTextFieldVariant variant,
  required TapformTextFieldSize size,
  required List<TapformTextFieldStyle> layers,
  required Set<TapformFieldState> states,
  required bool focusGlow,
}) {
  final active = [
    for (final state in TapformFieldState.values)
      if (state != TapformFieldState.idle && states.contains(state)) state,
  ];

  T? pick<T>(
    T? Function(TapformTextFieldStyle style) base, [
    T? Function(TapformTextFieldStyle style, TapformFieldState state)? state,
  ]) {
    T? result;
    for (final layer in layers) {
      result = base(layer) ?? result;
    }
    if (state != null) {
      for (final s in active) {
        for (final layer in layers) {
          result = state(layer, s) ?? result;
        }
      }
    }
    return result;
  }

  TextStyle mergeText(
      TextStyle base, TextStyle? Function(TapformTextFieldStyle) of) {
    var result = base;
    for (final layer in layers) {
      result = result.merge(of(layer));
    }
    return result;
  }

  // Shape and radius resolve together: a layer that sets a shape also
  // replaces the radius of lower layers (with its own radius, if any), so a
  // field's `shape` beats a theme radius. A layer that sets only a radius
  // keeps the shape below it and changes its corners.
  var shapeKind = TapformTextFieldShape.mediumRounded;
  BorderRadius? radius;
  for (final layer in layers) {
    final layerShape = layer.shape;
    if (layerShape != null) {
      shapeKind = layerShape;
      radius = layer.borderRadius;
    } else if (layer.borderRadius != null) {
      radius = layer.borderRadius;
    }
  }
  final tokens = FieldSizeTokens.of(size);

  final background = pick(
        (s) => s.backgroundColor,
        (s, st) =>
            s.states[st]?.backgroundColor ??
            switch (st) {
              TapformFieldState.readOnly => s.readOnlyBackgroundColor,
              TapformFieldState.disabled => s.disabledBackgroundColor,
              _ => null,
            },
      ) ??
      const Color(0x00000000);
  final opacity = pick((s) => s.backgroundOpacity) ?? 1;

  final borderColor = pick(
        (s) => s.borderColor,
        (s, st) =>
            s.states[st]?.borderColor ??
            switch (st) {
              TapformFieldState.hovered => s.hoverBorderColor,
              TapformFieldState.focused => s.focusedBorderColor,
              TapformFieldState.success => s.successColor,
              TapformFieldState.warning => s.warningColor,
              TapformFieldState.error => s.errorBorderColor ?? s.errorColor,
              TapformFieldState.disabled => s.disabledBorderColor,
              _ => null,
            },
      ) ??
      theme.colorScheme.outline;
  final borderWidth = pick(
        (s) => s.borderWidth,
        (s, st) =>
            s.states[st]?.borderWidth ??
            (st == TapformFieldState.focused ? s.focusedBorderWidth : null),
      ) ??
      1;

  Color color(
    Color? Function(TapformTextFieldStyle) base,
    Color? Function(TapformTextFieldStateStyle) state, {
    Color? Function(TapformTextFieldStyle, TapformFieldState)? shortcut,
    required Color fallback,
  }) {
    return pick(
          base,
          (s, st) => s.states[st] == null
              ? shortcut?.call(s, st)
              : state(s.states[st]!) ?? shortcut?.call(s, st),
        ) ??
        fallback;
  }

  final cs = theme.colorScheme;
  final textColor = color(
    (s) => s.textColor ?? s.foregroundColor ?? s.textStyle?.color,
    (s) => s.textColor,
    fallback: cs.onSurface,
  );
  final iconColor = color(
    (s) => s.iconColor ?? s.foregroundColor,
    (s) => s.iconColor,
    fallback: cs.onSurfaceVariant,
  );
  final labelColor = color(
    (s) => s.labelColor ?? s.labelStyle?.color,
    (s) => s.labelColor,
    shortcut: (s, st) => st == TapformFieldState.error ? s.errorColor : null,
    fallback: cs.onSurfaceVariant,
  );
  final hintColor =
      pick((s) => s.hintColor ?? s.hintStyle?.color) ?? cs.onSurfaceVariant;
  final helperColor = color(
    (s) => s.helperColor ?? s.helperStyle?.color,
    (s) => s.helperColor,
    shortcut: (s, st) => switch (st) {
      TapformFieldState.success => s.successColor,
      TapformFieldState.warning => s.warningColor,
      TapformFieldState.error => s.errorColor,
      _ => null,
    },
    fallback: cs.onSurfaceVariant,
  );
  final errorColor = pick((s) => s.errorColor) ?? cs.error;

  var shadows = pick(
        (s) => s.shadows,
        (s, st) => s.states[st]?.shadows,
      ) ??
      const <BoxShadow>[];
  var innerShadows = const <BoxShadow>[];
  if (variant == TapformTextFieldVariant.neumorphic) {
    final depth = pick((s) => s.neumorphicDepth) ?? 4;
    final focusedOrDisabled = states.contains(TapformFieldState.focused) ||
        states.contains(TapformFieldState.disabled);
    final neumorphic = neumorphicShadows(
      depth: focusedOrDisabled ? depth * 0.5 : depth,
      light: pick((s) => s.lightShadowColor) ?? const Color(0xE6FFFFFF),
      dark: pick((s) => s.darkShadowColor) ?? const Color(0x26000000),
    );
    if (pick((s) => s.neumorphicInset) ?? false) {
      innerShadows = neumorphic;
    } else {
      shadows = [...neumorphic, ...shadows];
    }
  }
  if (focusGlow &&
      states.contains(TapformFieldState.focused) &&
      !states.contains(TapformFieldState.disabled)) {
    final glow = pick((s) => s.focusGlowColor) ??
        borderColor.withValues(alpha: borderColor.a * 0.3);
    shadows = [
      ...shadows,
      BoxShadow(color: glow, blurRadius: 10, spreadRadius: 1),
    ];
  }

  final baseText = FieldSizeTokens.textStyle(theme.textTheme, size);
  final small = theme.textTheme.bodySmall ?? const TextStyle(fontSize: 12);
  final textStyle =
      mergeText(baseText, (s) => s.textStyle).copyWith(color: textColor);
  final labelStyle =
      mergeText(baseText, (s) => s.labelStyle).copyWith(color: labelColor);
  final floatingLabelStyle = labelStyle
      .merge(mergeText(const TextStyle(), (s) => s.floatingLabelStyle))
      .copyWith(color: labelColor);
  final hintStyle =
      mergeText(baseText, (s) => s.hintStyle).copyWith(color: hintColor);
  final helperStyle =
      mergeText(small, (s) => s.helperStyle).copyWith(color: helperColor);
  final errorStyle =
      mergeText(small, (s) => s.errorStyle).copyWith(color: helperColor);
  final counterStyle = mergeText(small, (s) => s.counterStyle).copyWith(
    color: pick((s) => s.counterStyle?.color) ?? cs.onSurfaceVariant,
  );

  final pillExtra = shapeKind == TapformTextFieldShape.pill ? 6.0 : 0.0;
  final horizontal = switch (variant) {
    TapformTextFieldVariant.underline => 4.0,
    TapformTextFieldVariant.minimal => tokens.horizontalPadding - 2,
    _ => tokens.horizontalPadding + pillExtra,
  };
  final vertical = tokens.verticalPadding;

  final glass = layers.fold<TapformGlassStyle>(
    const TapformGlassStyle(),
    (value, layer) => value.merge(layer.glass),
  );

  return ResolvedFieldStyle(
    variant: variant,
    size: size,
    shapeKind: shapeKind,
    shape: fieldShape(shapeKind, radius),
    notchRadius: notchableRadius(shapeKind, radius),
    backgroundColor: opacity >= 1
        ? background
        : background.withValues(alpha: background.a * opacity),
    borderColor: borderColor,
    borderWidth: borderWidth,
    borderGradient: pick((s) => s.borderGradient),
    textColor: textColor,
    iconColor: iconColor,
    cursorColor: pick(
          (s) => s.cursorColor,
          (s, st) => st == TapformFieldState.error ? s.errorColor : null,
        ) ??
        cs.primary,
    selectionColor: pick((s) => s.selectionColor),
    errorColor: errorColor,
    successColor: pick((s) => s.successColor) ?? _successLight,
    warningColor: pick((s) => s.warningColor) ?? _warningLight,
    shadows: shadows,
    innerShadows: innerShadows,
    contentPadding: pick((s) => s.contentPadding) ??
        EdgeInsetsDirectional.symmetric(
          horizontal: horizontal,
          vertical: vertical,
        ),
    contentPaddingIsDefault: pick((s) => s.contentPadding) == null,
    minHeight: pick((s) => s.minHeight) ?? tokens.height,
    maxHeight: pick((s) => s.maxHeight),
    iconSize: pick((s) => s.iconSize) ?? tokens.iconSize,
    tapTargetSize: pick((s) => s.tapTargetSize) ?? MaterialTapTargetSize.padded,
    textStyle: textStyle,
    labelStyle: labelStyle,
    floatingLabelStyle: floatingLabelStyle,
    hintStyle: hintStyle,
    helperStyle: helperStyle,
    errorStyle: errorStyle,
    counterStyle: counterStyle,
    glass: glass,
  );
}

/// Motion settings resolved to concrete values.
@immutable
class ResolvedFieldMotion {
  /// Creates resolved motion.
  const ResolvedFieldMotion({
    required this.animate,
    required this.duration,
    required this.curve,
    required this.focusGlow,
    required this.errorShake,
    required this.haptics,
    required this.animateGradient,
    required this.gradientCycle,
  });

  /// Whether package animations run.
  final bool animate;

  /// Transition duration; [Duration.zero] when not animating.
  final Duration duration;

  /// Transition curve.
  final Curve curve;

  /// Whether the focus glow is drawn.
  final bool focusGlow;

  /// Whether validation errors shake the field.
  final bool errorShake;

  /// Whether haptics are enabled.
  final bool haptics;

  /// Whether the gradient border rotates while focused.
  final bool animateGradient;

  /// Time of one gradient rotation.
  final Duration gradientCycle;

  /// Resolves [instance] over the theme's motion in [context].
  static ResolvedFieldMotion of(
    BuildContext context, {
    required TapformTextFieldVariant variant,
    TapformTextFieldMotion? instance,
  }) {
    final components = TapformComponentsTheme.of(context);
    final motion = const TapformTextFieldMotion()
        .merge(components.textField?.motion)
        .merge(instance);
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final animate = (motion.enableAnimation ?? true) && !reduce;
    final glowDefault = switch (variant) {
      TapformTextFieldVariant.gradient ||
      TapformTextFieldVariant.shadow ||
      TapformTextFieldVariant.glass =>
        true,
      _ => false,
    };
    return ResolvedFieldMotion(
      animate: animate,
      duration: animate
          ? motion.duration ??
              components.animationDuration ??
              TapformComponentsTheme.defaultAnimationDuration
          : Duration.zero,
      curve: motion.curve ?? components.effectiveAnimationCurve,
      focusGlow: motion.enableFocusGlow ?? glowDefault,
      errorShake: animate && (motion.enableErrorShake ?? true),
      haptics: motion.enableHapticFeedback ?? false,
      animateGradient: animate && (motion.animateGradient ?? false),
      gradientCycle: motion.gradientCycleDuration ?? const Duration(seconds: 3),
    );
  }
}

/// Resolves the variant and size of a field from its arguments and the
/// theme.
(TapformTextFieldVariant, TapformTextFieldSize) resolveVariantAndSize(
  BuildContext context,
  TapformTextFieldVariant? variant,
  TapformTextFieldSize? size,
) {
  final theme = TapformComponentsTheme.of(context).textField;
  return (
    variant ?? theme?.variant ?? TapformTextFieldVariant.outlined,
    size ?? theme?.size ?? TapformTextFieldSize.medium,
  );
}

/// The theme layers for [variant] and [size], lowest precedence first,
/// starting with the package defaults.
List<TapformTextFieldStyle> themeLayers(
  BuildContext context,
  TapformTextFieldVariant variant,
  TapformTextFieldSize size,
) {
  final theme = Theme.of(context);
  final TapformTextFieldThemeData? data =
      TapformComponentsTheme.of(context).textField;
  return [
    variantDefaults(variant, theme),
    inputDecorationThemeLayer(theme),
    if (data?.style != null) data!.style!,
    if (data?.sizes[size] != null) data!.sizes[size]!,
    if (data?.variants[variant] != null) data!.variants[variant]!,
  ];
}
