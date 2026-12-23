import 'package:flutter/material.dart';

import '../tapform_text_field_motion.dart';
import '../tapform_text_field_style.dart';
import '../tapform_text_field_types.dart';
import 'tapform_code_field.dart';

/// A PIN input of [length] cells, hidden by default.
///
/// Works like `TapformOtpField` with different defaults: 4 cells, digits
/// hidden, paste and autofill off. Screen readers read the label, the hint
/// and how many digits are entered, never the digits themselves while they
/// are hidden.
///
/// The field never logs the PIN.
///
/// ```dart
/// TapformPinField(
///   label: 'PIN',
///   onCompleted: (pin) => unlock(pin),
/// )
/// ```
class TapformPinField extends StatelessWidget {
  /// Creates the field.
  const TapformPinField({
    super.key,
    this.length = 4,
    this.obscureText = true,
    this.obscuringCharacter = '•',
    this.obscuringWidget,
    this.allowPaste = false,
    this.allowLetters = false,
    this.autofillHints,
    this.semanticLabel,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.autofocus = false,
    this.onChanged,
    this.onCompleted,
    this.cellSize,
    this.cellSpacing = 8,
    this.cellStyle,
    this.variant,
    this.size,
    this.shape,
    this.style,
    this.motion,
    this.label,
    this.helperText,
    this.errorText,
    this.successText,
    this.warningText,
    this.isRequired = false,
    this.requiredMessage = 'This field is required',
    this.requiredSemanticLabel = 'required',
    this.enabled = true,
    this.width,
    this.isFullWidth = true,
    this.padding,
    this.semanticHint,
    this.validator,
    this.autovalidateMode,
    this.onSaved,
  })  : assert(length > 0 && length <= 12, 'length must be 1 to 12.'),
        assert(obscuringCharacter.length == 1,
            'obscuringCharacter must be a single character.'),
        assert(controller == null || initialValue == null,
            'Provide either a controller or an initialValue, not both.');

  /// The number of cells, from 1 to 12.
  final int length;

  /// Whether entered digits are hidden. Screen readers never read the digits
  /// of a hidden PIN.
  final bool obscureText;

  /// The character shown for each hidden digit.
  final String obscuringCharacter;

  /// A widget shown for each hidden digit instead of [obscuringCharacter],
  /// for example a small filled circle.
  final Widget? obscuringWidget;

  /// Whether the user can paste a PIN. Off by default; when off there is
  /// no selection toolbar.
  final bool allowPaste;

  /// Whether letters are accepted besides digits.
  final bool allowLetters;

  /// Autofill hints; none by default.
  final Iterable<String>? autofillHints;

  /// The screen-reader label. Defaults to [label], then 'PIN'.
  final String? semanticLabel;

  /// Holds the code. Owned by the caller: the field listens to it but never
  /// disposes it. When `null`, the field creates and disposes its own
  /// controller, starting with [initialValue].
  final TextEditingController? controller;

  /// The initial code when no [controller] is given. Characters the field
  /// does not accept are dropped. Restored by `FormState.reset`.
  final String? initialValue;

  /// The focus node of the field. Owned by the caller and never disposed by
  /// the field; when `null` the field owns one.
  final FocusNode? focusNode;

  /// Whether the field takes focus when first built.
  final bool autofocus;

  /// Called with the code whenever the user changes it, including by paste
  /// and autofill, and after a form reset.
  final ValueChanged<String>? onChanged;

  /// Called once each time the user fills the last cell. Emptying a cell and
  /// filling it again calls it again. Not called when the caller sets the
  /// [controller]'s text.
  final ValueChanged<String>? onCompleted;

  /// The size of each cell. Defaults to a square as high as the field
  /// [size], at least 40. When the cells do not fit the available width
  /// they get narrower; the height is kept.
  final Size? cellSize;

  /// The gap between two cells.
  final double cellSpacing;

  /// Style overrides applied to every cell over [style]. A cell takes the
  /// `focused` state style while it is the active one, and the `filled`
  /// state style once it holds a character.
  final TapformTextFieldStyle? cellStyle;

  /// The appearance of each cell. Defaults to the theme's variant, then
  /// outlined. Glass and gradient cells each get their own backdrop or
  /// stroke.
  final TapformTextFieldVariant? variant;

  /// The size, which sets the default cell height. Defaults to the theme's size, then medium.
  final TapformTextFieldSize? size;

  /// The geometry of each cell.
  final TapformTextFieldShape? shape;

  /// Style overrides, over the theme.
  final TapformTextFieldStyle? style;

  /// Motion overrides. With haptic feedback enabled the device vibrates
  /// lightly when the code is complete and on a validation error.
  final TapformTextFieldMotion? motion;

  /// A label shown above the cells.
  final String? label;

  /// Helper text under the cells.
  final String? helperText;

  /// An error shown under the cells, which colours every cell; it wins over
  /// the validator's error.
  final String? errorText;

  /// A success message under the cells, which colours every cell.
  final String? successText;

  /// A warning under the cells, which colours every cell.
  final String? warningText;

  /// Whether an empty code is invalid. Adds a required marker to [label]
  /// and fails validation with [requiredMessage].
  final bool isRequired;

  /// The error when [isRequired] and the code is empty.
  final String requiredMessage;

  /// How screen readers read the required marker.
  final String requiredSemanticLabel;

  /// Whether the field accepts input.
  final bool enabled;

  /// A fixed width of the whole field.
  final double? width;

  /// Whether the field fills the available width. The cells are aligned to
  /// the start edge either way.
  final bool isFullWidth;

  /// Padding around the whole field.
  final EdgeInsetsGeometry? padding;

  /// The screen-reader hint, for localisation. Defaults to, for example,
  /// '6 digits'.
  final String? semanticHint;

  /// Validates the code, after the required check. For a length check use
  /// `TapformValidators.otp` or `TapformValidators.pin`.
  final FormFieldValidator<String>? validator;

  /// When the field validates itself.
  final AutovalidateMode? autovalidateMode;

  /// Called with the code by `FormState.save`.
  final FormFieldSetter<String>? onSaved;

  @override
  Widget build(BuildContext context) {
    return CodeField(
      length: length,
      obscureText: obscureText,
      obscuringCharacter: obscuringCharacter,
      obscuringWidget: obscuringWidget,
      allowPaste: allowPaste,
      allowLetters: allowLetters,
      autofillHints: autofillHints,
      semanticLabel: semanticLabel,
      controller: controller,
      initialValue: initialValue,
      focusNode: focusNode,
      autofocus: autofocus,
      onChanged: onChanged,
      onCompleted: onCompleted,
      cellSize: cellSize,
      cellSpacing: cellSpacing,
      cellStyle: cellStyle,
      variant: variant,
      size: size,
      shape: shape,
      style: style,
      motion: motion,
      label: label,
      helperText: helperText,
      errorText: errorText,
      successText: successText,
      warningText: warningText,
      isRequired: isRequired,
      requiredMessage: requiredMessage,
      requiredSemanticLabel: requiredSemanticLabel,
      enabled: enabled,
      width: width,
      isFullWidth: isFullWidth,
      padding: padding,
      semanticHint: semanticHint,
      validator: validator,
      autovalidateMode: autovalidateMode,
      onSaved: onSaved,
      defaultSemanticLabel: 'PIN',
    );
  }
}
