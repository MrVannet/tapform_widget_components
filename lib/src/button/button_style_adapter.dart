import 'package:flutter/material.dart';

import 'tapform_button_style.dart';
import 'tapform_button_types.dart';

/// Width of the focus ring drawn as the border while the button has focus.
const double focusRingWidth = 2;

/// Converts a resolved [TapformButtonStyle] into a Material [ButtonStyle].
/// Internal.
///
/// Properties that are `null` in [style] stay `null`, and a state for which
/// no colour is configured resolves to `null`. Material then falls back to
/// the app's button theme and the Material 3 defaults for that property or
/// state.
///
/// * [shape] is the resolved geometry, or `null` for the Material default.
/// * [foreground] is the resolved enabled foreground colour. It colours the
///   focus ring, which is drawn as a 2-pixel border while the button has
///   focus, so focus is shown by shape as well as colour.
/// * [defaultForeground] is used when [style] sets no foreground, for
///   appearances that Material has no defaults for (gradient, glass).
/// * [customFill] makes the Material background transparent, for
///   appearances whose fill is drawn by [backgroundBuilder] (gradient,
///   glass). [backgroundBuilder] can also be set without [customFill], to
///   draw custom shadows around a normal fill.
/// * [defaultOverlay] is the hover, focus and press tint used when [style]
///   sets none; `null` keeps the Material default.
/// * [defaultBackground] is the variant's default background colour, used
///   when [TapformButtonStyle.backgroundOpacity] is set without a colour.
///
/// While [loading], the press highlight and splash are suppressed and the
/// mouse shows a progress cursor; the button itself stays enabled so it
/// keeps keyboard focus.
///
/// The interactive area defaults to `MaterialTapTargetSize.padded` and the
/// visual density to [VisualDensity.standard] on every platform, so the size
/// tokens are exact and the 48×48 target holds on desktop too.
ButtonStyle toMaterialButtonStyle(
  TapformButtonStyle style, {
  required TapformButtonVariant variant,
  required OutlinedBorder? shape,
  required ColorScheme colorScheme,
  required Color foreground,
  required Color? defaultForeground,
  Color? defaultOverlay,
  required Color? defaultBackground,
  required bool loading,
  required Duration animationDuration,
  required bool customFill,
  required ButtonLayerBuilder? backgroundBuilder,
  required MouseCursor? mouseCursor,
  required bool? enableFeedback,
}) {
  WidgetStateProperty<Color?>? stateColor(Color? enabled, Color? disabled) {
    if (enabled == null && disabled == null) return null;
    return WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.disabled) ? disabled : enabled,
    );
  }

  var background = customFill ? Colors.transparent : style.backgroundColor;
  final opacity = style.backgroundOpacity;
  if (!customFill && opacity != null) {
    final base = background ?? defaultBackground;
    if (base != null) background = base.withValues(alpha: base.a * opacity);
  }
  final disabledBackground =
      customFill ? Colors.transparent : style.disabledBackgroundColor;
  final enabledForeground = style.foregroundColor ?? defaultForeground;
  final overlay =
      style.overlayColor ?? defaultOverlay ?? (customFill ? foreground : null);
  final hasBorder = style.borderColor != null || style.borderWidth != null;
  final hasMinimumSize = style.minWidth != null || style.minHeight != null;
  final hasMaximumSize = style.maxWidth != null || style.maxHeight != null;
  final hasFixedSize = style.width != null || style.height != null;

  return ButtonStyle(
    backgroundColor: stateColor(background, disabledBackground),
    foregroundColor: stateColor(
      enabledForeground,
      style.disabledForegroundColor,
    ),
    iconColor: stateColor(enabledForeground, style.disabledForegroundColor),
    overlayColor: loading
        ? const WidgetStatePropertyAll(Colors.transparent)
        : overlay == null
            ? null
            : WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.pressed) ||
                    states.contains(WidgetState.focused)) {
                  return overlay.withValues(alpha: 0.1);
                }
                if (states.contains(WidgetState.hovered)) {
                  return overlay.withValues(alpha: 0.08);
                }
                return null;
              }),
    side: WidgetStateProperty.resolveWith((states) {
      final width = style.borderWidth ?? 1;
      final disabled = states.contains(WidgetState.disabled);
      if (!disabled && states.contains(WidgetState.focused)) {
        return BorderSide(
          color: foreground,
          width: width > focusRingWidth ? width : focusRingWidth,
        );
      }
      if (!hasBorder) return null;
      if (disabled) {
        return BorderSide(
          color: (style.disabledForegroundColor ?? colorScheme.onSurface)
              .withValues(alpha: 0.12),
          width: width,
        );
      }
      return BorderSide(
        color: style.borderColor ?? colorScheme.outline,
        width: width,
      );
    }),
    shape: shape == null ? null : WidgetStatePropertyAll(shape),
    padding:
        style.padding == null ? null : WidgetStatePropertyAll(style.padding),
    minimumSize: hasMinimumSize
        ? WidgetStatePropertyAll(
            Size(style.minWidth ?? 0, style.minHeight ?? 0),
          )
        : null,
    maximumSize: hasMaximumSize
        ? WidgetStatePropertyAll(
            Size(
              style.maxWidth ?? double.infinity,
              style.maxHeight ?? double.infinity,
            ),
          )
        : null,
    fixedSize: hasFixedSize
        ? WidgetStatePropertyAll(
            Size(
              style.width ?? double.infinity,
              style.height ?? double.infinity,
            ),
          )
        : null,
    alignment: style.alignment,
    iconSize:
        style.iconSize == null ? null : WidgetStatePropertyAll(style.iconSize),
    elevation: style.elevation == null
        ? null
        : WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.disabled) ? null : style.elevation,
          ),
    shadowColor: style.shadowColor == null
        ? null
        : WidgetStatePropertyAll(style.shadowColor),
    textStyle: style.textStyle == null
        ? null
        : WidgetStatePropertyAll(style.textStyle),
    mouseCursor: loading
        ? const WidgetStatePropertyAll(SystemMouseCursors.progress)
        : mouseCursor == null
            ? null
            : WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.disabled)
                    ? SystemMouseCursors.basic
                    : mouseCursor,
              ),
    splashFactory: loading ? NoSplash.splashFactory : null,
    enableFeedback: enableFeedback,
    tapTargetSize: style.tapTargetSize ?? MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    animationDuration: animationDuration,
    backgroundBuilder: backgroundBuilder,
  );
}
