import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tapform_text_field_motion.dart';
import '../tapform_text_field_style.dart';
import '../tapform_text_field_types.dart';
import 'field_chrome.dart';
import 'field_style_resolver.dart';

// One frame of a field's visuals: resolved style, motion, active states and
// message, plus builders for the decoration and the chrome. Every field
// widget builds one of these per build. Internal.

/// The next smaller size, for `isDense`.
TapformTextFieldSize denserSize(TapformTextFieldSize size) =>
    TapformTextFieldSize.values[(size.index - 1).clamp(0, size.index)];

/// The resolved visuals of a field for one build.
class FieldFrame {
  FieldFrame._({
    required this.textScaler,
    required this.variant,
    required this.style,
    required this.motion,
    required this.states,
    required this.message,
    required this.labelPlacement,
  });

  /// Resolves the visuals of a field in [context].
  ///
  /// [instance] holds the field's own shortcut parameters and is applied
  /// over [style].
  factory FieldFrame.resolve(
    BuildContext context, {
    TapformTextFieldVariant? variant,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    TapformTextFieldStyle? style,
    TapformTextFieldStyle? instance,
    TapformTextFieldMotion? motion,
    TapformLabelPlacement? labelPlacement,
    bool isDense = false,
    required bool enabled,
    bool readOnly = false,
    bool loading = false,
    bool focused = false,
    bool hovered = false,
    bool filled = false,
    String? errorText,
    String? warningText,
    String? successText,
    String? helperText,
    int? errorMaxLines,
    int? helperMaxLines,
  }) {
    final theme = Theme.of(context);
    final (resolvedVariant, resolvedSize) =
        resolveVariantAndSize(context, variant, size);
    final effectiveSize = isDense ? denserSize(resolvedSize) : resolvedSize;
    final message = pickMessage(
      error: errorText,
      warning: warningText,
      success: successText,
      helper: helperText,
      errorMaxLines: errorMaxLines,
      helperMaxLines: helperMaxLines,
    );
    final states = <TapformFieldState>{
      TapformFieldState.idle,
      if (filled) TapformFieldState.filled,
      if (hovered && enabled) TapformFieldState.hovered,
      if (focused && enabled) TapformFieldState.focused,
      if (loading) TapformFieldState.loading,
      if (readOnly) TapformFieldState.readOnly,
      if (stateOfMessage(message) case final state?) state,
      if (!enabled) TapformFieldState.disabled,
    };
    final resolvedMotion = ResolvedFieldMotion.of(
      context,
      variant: resolvedVariant,
      instance: motion,
    );
    final layers = [
      ...themeLayers(context, resolvedVariant, effectiveSize),
      if (style != null) style,
      if (shape != null) TapformTextFieldStyle(shape: shape),
      if (instance != null) instance,
    ];
    return FieldFrame._(
      textScaler: MediaQuery.textScalerOf(context),
      variant: resolvedVariant,
      style: resolveFieldStyle(
        theme: theme,
        variant: resolvedVariant,
        size: effectiveSize,
        layers: layers,
        states: states,
        focusGlow: resolvedMotion.focusGlow,
      ),
      motion: resolvedMotion,
      states: states,
      message: message,
      labelPlacement: labelPlacement ??
          (resolvedVariant == TapformTextFieldVariant.minimal
              ? TapformLabelPlacement.above
              : TapformLabelPlacement.inside),
    );
  }

  /// The ambient text scaler, used to measure the floating label.
  final TextScaler textScaler;

  /// The variant.
  final TapformTextFieldVariant variant;

  /// The resolved style.
  final ResolvedFieldStyle style;

  /// The resolved motion.
  final ResolvedFieldMotion motion;

  /// The active states.
  final Set<TapformFieldState> states;

  /// The message under the field.
  final FieldMessage? message;

  /// Where the label goes.
  final TapformLabelPlacement labelPlacement;

  /// Whether a state is active.
  bool has(TapformFieldState state) => states.contains(state);

  /// The label widget for [text], or `null`.
  Widget? label(
    String? text, {
    required bool isRequired,
    String requiredSemanticLabel = 'required',
  }) {
    if (text == null) return null;
    return fieldLabel(
      text,
      isRequired: isRequired,
      requiredColor: style.errorColor,
      requiredSemanticLabel: requiredSemanticLabel,
    );
  }

  /// Wraps [icon] so that it takes the resolved icon size.
  Widget? sizedIcon(Widget? icon) => icon == null
      ? null
      : IconTheme.merge(
          data: IconThemeData(size: style.iconSize),
          child: icon,
        );

  /// The decoration for the input, with the label inside when it is placed
  /// inside.
  InputDecoration decoration({
    String? label,
    bool isRequired = false,
    String requiredSemanticLabel = 'required',
    String? hintText,
    int? hintMaxLines,
    FloatingLabelBehavior? floatingLabelBehavior,
    Widget? prefix,
    Widget? suffix,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool alignLabelWithHint = false,
    FieldCustomBorders? customBorders,
  }) {
    final inside = labelPlacement == TapformLabelPlacement.inside;
    return buildFieldDecoration(
      style,
      states: states,
      contentPadding: inside && label != null ? _labelPadding() : null,
      label: inside
          ? this.label(
              label,
              isRequired: isRequired,
              requiredSemanticLabel: requiredSemanticLabel,
            )
          : null,
      hintText: hintText,
      hintMaxLines: hintMaxLines,
      floatingLabelBehavior: floatingLabelBehavior ??
          (variant == TapformTextFieldVariant.floating
              ? FloatingLabelBehavior.auto
              : null),
      prefix: prefix,
      suffix: suffix,
      prefixIcon: sizedIcon(prefixIcon),
      suffixIcon: suffixIcon,
      prefixText: prefixText,
      suffixText: suffixText,
      alignLabelWithHint: alignLabelWithHint,
      customBorders: customBorders,
    );
  }

  /// The smallest vertical padding left when a floating label takes room.
  static const double _minLabelPadding = 4;

  /// The content padding of a field whose label floats inside a
  /// non-outlined border, or `null` to keep the style's padding.
  ///
  /// InputDecorator reserves room above the text for such a label (the
  /// label's height at its floating scale plus a 4 dp gap), which would make
  /// the field taller than its size. The default padding gives that room up
  /// instead, down to 4 dp each side, so a field keeps its size height when
  /// it can; with large text it still grows.
  EdgeInsetsGeometry? _labelPadding() {
    if (style.notched || !style.contentPaddingIsDefault) return null;
    final painter = TextPainter(
      text: TextSpan(text: 'Hg', style: style.labelStyle),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    final reserved = painter.height * 0.75 + 4;
    painter.dispose();
    final padding = style.contentPadding.resolve(TextDirection.ltr);
    final top = math.max(
      math.min(padding.top, _minLabelPadding),
      padding.top - reserved / 2,
    );
    final bottom = math.max(
      math.min(padding.bottom, _minLabelPadding),
      padding.bottom - reserved / 2,
    );
    return style.contentPadding
        .subtract(EdgeInsets.only(top: padding.top, bottom: padding.bottom))
        .add(EdgeInsets.only(top: top, bottom: bottom));
  }

  /// The chrome around [input].
  Widget chrome({
    required Widget input,
    String? label,
    bool isRequired = false,
    String requiredSemanticLabel = 'required',
    Widget? counter,
    Widget? below,
    GlobalKey<FieldShakerState>? shakerKey,
    ValueChanged<bool>? onHoverChanged,
    bool animateSize = false,
    bool expands = false,
    bool decorateSurface = true,
    double? width,
    bool isFullWidth = true,
    EdgeInsetsGeometry? padding,
  }) {
    final above = labelPlacement == TapformLabelPlacement.above;
    return FieldChrome(
      style: style,
      motion: motion,
      states: states,
      input: input,
      labelAbove: above
          ? this.label(
              label,
              isRequired: isRequired,
              requiredSemanticLabel: requiredSemanticLabel,
            )
          : null,
      message: message,
      counter: counter,
      below: below,
      shakerKey: shakerKey,
      onHoverChanged: onHoverChanged,
      animateSize: animateSize,
      expands: expands,
      decorateSurface: decorateSurface,
      width: width,
      isFullWidth: isFullWidth,
      padding: padding,
    );
  }
}
