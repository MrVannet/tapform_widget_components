import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../button/tapform_glass_style.dart';
import 'core/field_chrome.dart';
import 'core/field_frame.dart';
import 'core/field_style_resolver.dart';
import 'formatters/phone_input_formatter.dart';
import 'formatters/url_normalizer.dart';
import 'tapform_input_options.dart';
import 'tapform_text_field_motion.dart';
import 'tapform_text_field_style.dart';
import 'tapform_text_field_types.dart';
import 'tapform_validators.dart';
import 'text_field_presets.dart';

/// A themeable text field with input presets, 12 visual styles, validation
/// (synchronous and asynchronous), formatting, a clear button, a password
/// toggle and debounced change callbacks.
///
/// It takes part in [Form] validation, saving and resetting like a
/// [TextFormField].
///
/// **Presets and styles.** [type] picks the input behaviour (email,
/// password, currency …) and [variant] the look (outlined, glass,
/// neumorphic …). Any type can be combined with any variant, [size] and
/// [shape]:
///
/// ```dart
/// TapformTextField(
///   type: TapformTextFieldType.email,
///   variant: TapformTextFieldVariant.outlined,
///   label: 'Email address',
///   hintText: 'Enter your email',
///   prefixIcon: const Icon(Icons.email_outlined),
///   isRequired: true,
///   validator: TapformValidators.email('Enter a valid email address'),
/// )
/// ```
///
/// The named constructors are shortcuts: `TapformTextField.password(...)`
/// fixes the [type] and offers the password options, and
/// `TapformTextField.glass(...)` fixes the [variant] and offers the glass
/// options.
///
/// **Ownership.** A [controller] or [focusNode] passed in belongs to the
/// caller and is never disposed by this widget. When they are omitted, the
/// widget creates its own and disposes them. They may be swapped at any
/// time; the current text and selection are kept. Provide either a
/// [controller] or an [initialValue], not both.
///
/// **Validation.** [validator] and [isRequired] run whenever the [Form]
/// validates. [asyncValidator] runs after them; to wait for it before
/// submitting, call [TapformTextField.validateForm] (for a whole form) or
/// [TapformTextFieldState.validateAsync] (for one field):
///
/// ```dart
/// if (await TapformTextField.validateForm(formKey)) {
///   formKey.currentState!.save();
/// }
/// ```
///
/// **States.** The field resolves [TapformFieldState]s (focused, hovered,
/// error, disabled …) with a fixed precedence; see `TapformTextFieldStyle`.
/// Validation states are shown with an icon and text, never by colour
/// alone.
///
/// **Sensitive input.** The widget never logs or persists text. Password,
/// card number and other sensitive values only live in the controller.
class TapformTextField extends StatefulWidget {
  /// Creates a text field of any [type] and [variant].
  const TapformTextField({
    super.key,
    this.type = TapformTextFieldType.text,
    this.variant,
    this.size,
    this.shape,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.successText,
    this.warningText,
    this.counterText,
    this.semanticLabel,
    this.prefix,
    this.suffix,
    this.prefixIcon,
    this.suffixIcon,
    this.prefixText,
    this.suffixText,
    this.showClearButton,
    this.showCounter,
    this.helperMaxLines,
    this.errorMaxLines,
    this.labelPlacement,
    this.floatingLabelBehavior,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.autofocus = false,
    this.restorationId,
    this.width,
    this.height,
    this.minimumHeight,
    this.maximumHeight,
    this.padding,
    this.contentPadding,
    this.textAlign = TextAlign.start,
    this.textAlignVertical,
    this.minLines,
    this.maxLines,
    this.expands = false,
    this.isDense = false,
    this.isFullWidth = true,
    this.backgroundColor,
    this.foregroundColor,
    this.textColor,
    this.hintColor,
    this.labelColor,
    this.helperColor,
    this.errorColor,
    this.successColor,
    this.warningColor,
    this.cursorColor,
    this.selectionColor,
    this.disabledBackgroundColor,
    this.readOnlyBackgroundColor,
    this.borderRadius,
    this.borderWidth,
    this.borderColor,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.disabledBorderColor,
    this.enabledBorder,
    this.focusedBorder,
    this.errorBorder,
    this.focusedErrorBorder,
    this.disabledBorder,
    this.borderGradient,
    this.shadows,
    this.textStyle,
    this.labelStyle,
    this.hintStyle,
    this.helperStyle,
    this.errorStyle,
    this.counterStyle,
    this.floatingLabelStyle,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.maxLength,
    this.maxLengthEnforcement,
    this.obscureText,
    this.obscuringCharacter = '•',
    this.autocorrect,
    this.enableSuggestions,
    this.autofillHints,
    this.enableInteractiveSelection,
    this.validator,
    this.asyncValidator,
    this.autovalidateMode,
    this.isRequired = false,
    this.requiredMessage = 'This field is required',
    this.validationDebounce = const Duration(milliseconds: 400),
    this.validateOnChange = false,
    this.validateOnFocusLost = false,
    this.asyncValidationFailedText = 'Could not validate. Try again.',
    this.enabled = true,
    this.readOnly = false,
    this.isLoading = false,
    this.showPasswordToggle,
    this.mouseCursor,
    this.onTapOutside,
    this.onChanged,
    this.onDebouncedChanged,
    this.debounceDuration = const Duration(milliseconds: 300),
    this.onSubmitted,
    this.onEditingComplete,
    this.onTap,
    this.onSaved,
    this.onClear,
    this.onFocusChanged,
    this.onValidationChanged,
    this.enableAnimation,
    this.animationDuration,
    this.animationCurve,
    this.enableFocusGlow,
    this.enableErrorShake,
    this.enableHapticFeedback,
    this.motion,
    this.blurSigma,
    this.glassOpacity,
    this.glassTint,
    this.glassBorderGradient,
    this.glassHighlightColor,
    this.fallbackColor,
    this.style,
    this.numberOptions = const TapformNumberOptions(),
    this.onNumberChanged,
    this.currencyOptions = TapformCurrencyOptions.usd,
    this.onAmountChanged,
    this.percentageOptions = const TapformPercentageOptions(),
    this.onPercentageChanged,
    this.phoneOptions = const TapformPhoneOptions(),
    this.onPhoneChanged,
    this.cardOptions = const TapformCardOptions(),
    this.onCardBrandChanged,
    this.normalizeUrl = false,
    this.showStrengthIndicator = false,
    this.strengthEstimator,
    this.strengthLabels,
    this.clearButtonSemanticLabel = 'Clear text',
    this.showPasswordSemanticLabel = 'Show password',
    this.hidePasswordSemanticLabel = 'Hide password',
    this.requiredSemanticLabel = 'required',
    this.loadingSemanticLabel = 'Loading',
    this.countrySelectorSemanticLabel = 'Country code',
  })  : assert(
          controller == null || initialValue == null,
          'Provide either a controller or an initialValue, not both.',
        ),
        assert(prefix == null || prefixText == null,
            'Provide either a prefix or a prefixText, not both.'),
        assert(suffix == null || suffixText == null,
            'Provide either a suffix or a suffixText, not both.'),
        assert(!expands || (minLines == null && maxLines == null),
            'expands requires minLines and maxLines to be null.'),
        assert(maxLength == null || maxLength > 0,
            'maxLength must be greater than 0.'),
        assert(obscuringCharacter.length == 1,
            'obscuringCharacter must be a single character.');

  /// Creates a single-line free-text field.
  const TapformTextField.text({
    Key? key,
    TapformTextFieldVariant? variant,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    int? minLines,
    int? maxLines,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    double? blurSigma,
    double? glassOpacity,
    Color? glassTint,
    Gradient? glassBorderGradient,
    Color? glassHighlightColor,
    Color? fallbackColor,
    TapformTextFieldStyle? style,
  }) : this(
          key: key,
          type: TapformTextFieldType.text,
          variant: variant,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          minLines: minLines,
          maxLines: maxLines,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          blurSigma: blurSigma,
          glassOpacity: glassOpacity,
          glassTint: glassTint,
          glassBorderGradient: glassBorderGradient,
          glassHighlightColor: glassHighlightColor,
          fallbackColor: fallbackColor,
          style: style,
        );

  /// Creates an email field: email keyboard and autofill, no whitespace,
  /// autocorrect or suggestions.
  const TapformTextField.email({
    Key? key,
    TapformTextFieldVariant? variant,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    double? blurSigma,
    double? glassOpacity,
    Color? glassTint,
    Gradient? glassBorderGradient,
    Color? glassHighlightColor,
    Color? fallbackColor,
    TapformTextFieldStyle? style,
  }) : this(
          key: key,
          type: TapformTextFieldType.email,
          variant: variant,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          blurSigma: blurSigma,
          glassOpacity: glassOpacity,
          glassTint: glassTint,
          glassBorderGradient: glassBorderGradient,
          glassHighlightColor: glassHighlightColor,
          fallbackColor: fallbackColor,
          style: style,
        );

  /// Creates a password field: obscured, with a show/hide toggle, password
  /// autofill and an optional strength meter.
  const TapformTextField.password({
    Key? key,
    TapformTextFieldVariant? variant,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    bool? showPasswordToggle,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    double? blurSigma,
    double? glassOpacity,
    Color? glassTint,
    Gradient? glassBorderGradient,
    Color? glassHighlightColor,
    Color? fallbackColor,
    TapformTextFieldStyle? style,
    bool showStrengthIndicator = false,
    TapformPasswordStrengthEstimator? strengthEstimator,
    Map<TapformPasswordStrength, String>? strengthLabels,
    String showPasswordSemanticLabel = 'Show password',
    String hidePasswordSemanticLabel = 'Hide password',
  }) : this(
          key: key,
          type: TapformTextFieldType.password,
          variant: variant,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          showPasswordToggle: showPasswordToggle,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          blurSigma: blurSigma,
          glassOpacity: glassOpacity,
          glassTint: glassTint,
          glassBorderGradient: glassBorderGradient,
          glassHighlightColor: glassHighlightColor,
          fallbackColor: fallbackColor,
          style: style,
          showStrengthIndicator: showStrengthIndicator,
          strengthEstimator: strengthEstimator,
          strengthLabels: strengthLabels,
          showPasswordSemanticLabel: showPasswordSemanticLabel,
          hidePasswordSemanticLabel: hidePasswordSemanticLabel,
        );

  /// Creates a search field: search icon and action, a clear button and,
  /// with [onDebouncedChanged], debounced queries.
  const TapformTextField.search({
    Key? key,
    TapformTextFieldVariant? variant,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    double? blurSigma,
    double? glassOpacity,
    Color? glassTint,
    Gradient? glassBorderGradient,
    Color? glassHighlightColor,
    Color? fallbackColor,
    TapformTextFieldStyle? style,
  }) : this(
          key: key,
          type: TapformTextFieldType.search,
          variant: variant,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          blurSigma: blurSigma,
          glassOpacity: glassOpacity,
          glassTint: glassTint,
          glassBorderGradient: glassBorderGradient,
          glassHighlightColor: glassHighlightColor,
          fallbackColor: fallbackColor,
          style: style,
        );

  /// Creates a phone number field with a country selector and formatting by
  /// the selected country's pattern; see [TapformPhoneOptions].
  const TapformTextField.phone({
    Key? key,
    TapformTextFieldVariant? variant,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    double? blurSigma,
    double? glassOpacity,
    Color? glassTint,
    Gradient? glassBorderGradient,
    Color? glassHighlightColor,
    Color? fallbackColor,
    TapformTextFieldStyle? style,
    TapformPhoneOptions phoneOptions = const TapformPhoneOptions(),
    ValueChanged<TapformPhoneNumber?>? onPhoneChanged,
    String countrySelectorSemanticLabel = 'Country code',
  }) : this(
          key: key,
          type: TapformTextFieldType.phone,
          variant: variant,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          blurSigma: blurSigma,
          glassOpacity: glassOpacity,
          glassTint: glassTint,
          glassBorderGradient: glassBorderGradient,
          glassHighlightColor: glassHighlightColor,
          fallbackColor: fallbackColor,
          style: style,
          phoneOptions: phoneOptions,
          onPhoneChanged: onPhoneChanged,
          countrySelectorSemanticLabel: countrySelectorSemanticLabel,
        );

  /// Creates an integer or decimal number field; see [TapformNumberOptions].
  const TapformTextField.number({
    Key? key,
    TapformTextFieldVariant? variant,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    double? blurSigma,
    double? glassOpacity,
    Color? glassTint,
    Gradient? glassBorderGradient,
    Color? glassHighlightColor,
    Color? fallbackColor,
    TapformTextFieldStyle? style,
    TapformNumberOptions numberOptions = const TapformNumberOptions(),
    ValueChanged<num?>? onNumberChanged,
  }) : this(
          key: key,
          type: TapformTextFieldType.number,
          variant: variant,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          blurSigma: blurSigma,
          glassOpacity: glassOpacity,
          glassTint: glassTint,
          glassBorderGradient: glassBorderGradient,
          glassHighlightColor: glassHighlightColor,
          fallbackColor: fallbackColor,
          style: style,
          numberOptions: numberOptions,
          onNumberChanged: onNumberChanged,
        );

  /// Creates a money field with a currency symbol and grouping; the amount is
  /// reported in integer minor units by [onAmountChanged].
  const TapformTextField.currency({
    Key? key,
    TapformTextFieldVariant? variant,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    double? blurSigma,
    double? glassOpacity,
    Color? glassTint,
    Gradient? glassBorderGradient,
    Color? glassHighlightColor,
    Color? fallbackColor,
    TapformTextFieldStyle? style,
    TapformCurrencyOptions currencyOptions = TapformCurrencyOptions.usd,
    ValueChanged<TapformMoney?>? onAmountChanged,
  }) : this(
          key: key,
          type: TapformTextFieldType.currency,
          variant: variant,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          blurSigma: blurSigma,
          glassOpacity: glassOpacity,
          glassTint: glassTint,
          glassBorderGradient: glassBorderGradient,
          glassHighlightColor: glassHighlightColor,
          fallbackColor: fallbackColor,
          style: style,
          currencyOptions: currencyOptions,
          onAmountChanged: onAmountChanged,
        );

  /// Creates a web address field; with [normalizeUrl], `https://` is added when
  /// the scheme is missing.
  const TapformTextField.url({
    Key? key,
    TapformTextFieldVariant? variant,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    double? blurSigma,
    double? glassOpacity,
    Color? glassTint,
    Gradient? glassBorderGradient,
    Color? glassHighlightColor,
    Color? fallbackColor,
    TapformTextFieldStyle? style,
    bool normalizeUrl = false,
  }) : this(
          key: key,
          type: TapformTextFieldType.url,
          variant: variant,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          blurSigma: blurSigma,
          glassOpacity: glassOpacity,
          glassTint: glassTint,
          glassBorderGradient: glassBorderGradient,
          glassHighlightColor: glassHighlightColor,
          fallbackColor: fallbackColor,
          style: style,
          normalizeUrl: normalizeUrl,
        );

  /// Creates a percentage field with a `%` suffix; see
  /// [TapformPercentageOptions] for the 0–100 or 0–1 value scale.
  const TapformTextField.percentage({
    Key? key,
    TapformTextFieldVariant? variant,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    double? blurSigma,
    double? glassOpacity,
    Color? glassTint,
    Gradient? glassBorderGradient,
    Color? glassHighlightColor,
    Color? fallbackColor,
    TapformTextFieldStyle? style,
    TapformPercentageOptions percentageOptions =
        const TapformPercentageOptions(),
    ValueChanged<double?>? onPercentageChanged,
  }) : this(
          key: key,
          type: TapformTextFieldType.percentage,
          variant: variant,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          blurSigma: blurSigma,
          glassOpacity: glassOpacity,
          glassTint: glassTint,
          glassBorderGradient: glassBorderGradient,
          glassHighlightColor: glassHighlightColor,
          fallbackColor: fallbackColor,
          style: style,
          percentageOptions: percentageOptions,
          onPercentageChanged: onPercentageChanged,
        );

  /// Creates a multi-line field that grows from three lines as the text grows.
  const TapformTextField.multiline({
    Key? key,
    TapformTextFieldVariant? variant,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    int? minLines,
    int? maxLines,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    double? blurSigma,
    double? glassOpacity,
    Color? glassTint,
    Gradient? glassBorderGradient,
    Color? glassHighlightColor,
    Color? fallbackColor,
    TapformTextFieldStyle? style,
  }) : this(
          key: key,
          type: TapformTextFieldType.multiline,
          variant: variant,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          minLines: minLines,
          maxLines: maxLines,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          blurSigma: blurSigma,
          glassOpacity: glassOpacity,
          glassTint: glassTint,
          glassBorderGradient: glassBorderGradient,
          glassHighlightColor: glassHighlightColor,
          fallbackColor: fallbackColor,
          style: style,
        );

  /// Creates a payment card number field with brand detection, grouping and
  /// optional masking. It does not process payments and is not PCI compliant
  /// on its own: never log or store card numbers.
  const TapformTextField.creditCard({
    Key? key,
    TapformTextFieldVariant? variant,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    double? blurSigma,
    double? glassOpacity,
    Color? glassTint,
    Gradient? glassBorderGradient,
    Color? glassHighlightColor,
    Color? fallbackColor,
    TapformTextFieldStyle? style,
    TapformCardOptions cardOptions = const TapformCardOptions(),
    ValueChanged<TapformCardBrand>? onCardBrandChanged,
  }) : this(
          key: key,
          type: TapformTextFieldType.creditCard,
          variant: variant,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          blurSigma: blurSigma,
          glassOpacity: glassOpacity,
          glassTint: glassTint,
          glassBorderGradient: glassBorderGradient,
          glassHighlightColor: glassHighlightColor,
          fallbackColor: fallbackColor,
          style: style,
          cardOptions: cardOptions,
          onCardBrandChanged: onCardBrandChanged,
        );

  /// Creates a field with the [TapformTextFieldVariant.outlined] style.
  const TapformTextField.outlined({
    Key? key,
    TapformTextFieldType type = TapformTextFieldType.text,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    int? minLines,
    int? maxLines,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    TapformTextFieldStyle? style,
  }) : this(
          key: key,
          variant: TapformTextFieldVariant.outlined,
          type: type,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          minLines: minLines,
          maxLines: maxLines,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          style: style,
        );

  /// Creates a field with the [TapformTextFieldVariant.filled] style.
  const TapformTextField.filled({
    Key? key,
    TapformTextFieldType type = TapformTextFieldType.text,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    int? minLines,
    int? maxLines,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    TapformTextFieldStyle? style,
  }) : this(
          key: key,
          variant: TapformTextFieldVariant.filled,
          type: type,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          minLines: minLines,
          maxLines: maxLines,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          style: style,
        );

  /// Creates a field with the [TapformTextFieldVariant.underline] style.
  const TapformTextField.underline({
    Key? key,
    TapformTextFieldType type = TapformTextFieldType.text,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    int? minLines,
    int? maxLines,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    TapformTextFieldStyle? style,
  }) : this(
          key: key,
          variant: TapformTextFieldVariant.underline,
          type: type,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          minLines: minLines,
          maxLines: maxLines,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          style: style,
        );

  /// Creates a field with the [TapformTextFieldVariant.borderless] style.
  const TapformTextField.borderless({
    Key? key,
    TapformTextFieldType type = TapformTextFieldType.text,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    int? minLines,
    int? maxLines,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    TapformTextFieldStyle? style,
  }) : this(
          key: key,
          variant: TapformTextFieldVariant.borderless,
          type: type,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          minLines: minLines,
          maxLines: maxLines,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          style: style,
        );

  /// Creates a field with the [TapformTextFieldVariant.rounded] style.
  const TapformTextField.rounded({
    Key? key,
    TapformTextFieldType type = TapformTextFieldType.text,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    int? minLines,
    int? maxLines,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    TapformTextFieldStyle? style,
  }) : this(
          key: key,
          variant: TapformTextFieldVariant.rounded,
          type: type,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          minLines: minLines,
          maxLines: maxLines,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          style: style,
        );

  /// Creates a field with the [TapformTextFieldVariant.pill] style.
  const TapformTextField.pill({
    Key? key,
    TapformTextFieldType type = TapformTextFieldType.text,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    int? minLines,
    int? maxLines,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    TapformTextFieldStyle? style,
  }) : this(
          key: key,
          variant: TapformTextFieldVariant.pill,
          type: type,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          minLines: minLines,
          maxLines: maxLines,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          style: style,
        );

  /// Creates a field with the [TapformTextFieldVariant.floating] style.
  const TapformTextField.floating({
    Key? key,
    TapformTextFieldType type = TapformTextFieldType.text,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    int? minLines,
    int? maxLines,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    TapformTextFieldStyle? style,
  }) : this(
          key: key,
          variant: TapformTextFieldVariant.floating,
          type: type,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          minLines: minLines,
          maxLines: maxLines,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          style: style,
        );

  /// Creates a field with the [TapformTextFieldVariant.gradient] style.
  const TapformTextField.gradient({
    Key? key,
    TapformTextFieldType type = TapformTextFieldType.text,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    int? minLines,
    int? maxLines,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    TapformTextFieldStyle? style,
  }) : this(
          key: key,
          variant: TapformTextFieldVariant.gradient,
          type: type,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          minLines: minLines,
          maxLines: maxLines,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          style: style,
        );

  /// Creates a field with the [TapformTextFieldVariant.shadow] style.
  const TapformTextField.shadow({
    Key? key,
    TapformTextFieldType type = TapformTextFieldType.text,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    int? minLines,
    int? maxLines,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    TapformTextFieldStyle? style,
  }) : this(
          key: key,
          variant: TapformTextFieldVariant.shadow,
          type: type,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          minLines: minLines,
          maxLines: maxLines,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          style: style,
        );

  /// Creates a field with the [TapformTextFieldVariant.glass] style.
  const TapformTextField.glass({
    Key? key,
    TapformTextFieldType type = TapformTextFieldType.text,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    int? minLines,
    int? maxLines,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    double? blurSigma,
    double? glassOpacity,
    Color? glassTint,
    Gradient? glassBorderGradient,
    Color? glassHighlightColor,
    Color? fallbackColor,
    TapformTextFieldStyle? style,
  }) : this(
          key: key,
          variant: TapformTextFieldVariant.glass,
          type: type,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          minLines: minLines,
          maxLines: maxLines,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          blurSigma: blurSigma,
          glassOpacity: glassOpacity,
          glassTint: glassTint,
          glassBorderGradient: glassBorderGradient,
          glassHighlightColor: glassHighlightColor,
          fallbackColor: fallbackColor,
          style: style,
        );

  /// Creates a field with the [TapformTextFieldVariant.neumorphic] style.
  const TapformTextField.neumorphic({
    Key? key,
    TapformTextFieldType type = TapformTextFieldType.text,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    int? minLines,
    int? maxLines,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    TapformTextFieldStyle? style,
  }) : this(
          key: key,
          variant: TapformTextFieldVariant.neumorphic,
          type: type,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          minLines: minLines,
          maxLines: maxLines,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          style: style,
        );

  /// Creates a field with the [TapformTextFieldVariant.minimal] style.
  const TapformTextField.minimal({
    Key? key,
    TapformTextFieldType type = TapformTextFieldType.text,
    TapformTextFieldSize? size,
    TapformTextFieldShape? shape,
    String? label,
    String? hintText,
    String? helperText,
    String? errorText,
    String? successText,
    String? warningText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? prefixText,
    String? suffixText,
    bool? showClearButton,
    bool? showCounter,
    TapformLabelPlacement? labelPlacement,
    FloatingLabelBehavior? floatingLabelBehavior,
    TextEditingController? controller,
    String? initialValue,
    FocusNode? focusNode,
    bool autofocus = false,
    double? width,
    int? minLines,
    int? maxLines,
    bool isFullWidth = true,
    Color? backgroundColor,
    BorderRadius? borderRadius,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
    int? maxLength,
    Iterable<String>? autofillHints,
    FormFieldValidator<String>? validator,
    TapformAsyncValidator? asyncValidator,
    AutovalidateMode? autovalidateMode,
    bool isRequired = false,
    String requiredMessage = 'This field is required',
    bool validateOnChange = false,
    bool validateOnFocusLost = false,
    bool enabled = true,
    bool readOnly = false,
    bool isLoading = false,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onDebouncedChanged,
    Duration debounceDuration = const Duration(milliseconds: 300),
    ValueChanged<String>? onSubmitted,
    VoidCallback? onEditingComplete,
    FormFieldSetter<String>? onSaved,
    VoidCallback? onClear,
    ValueChanged<bool>? onFocusChanged,
    ValueChanged<String?>? onValidationChanged,
    TapformTextFieldMotion? motion,
    TapformTextFieldStyle? style,
  }) : this(
          key: key,
          variant: TapformTextFieldVariant.minimal,
          type: type,
          size: size,
          shape: shape,
          label: label,
          hintText: hintText,
          helperText: helperText,
          errorText: errorText,
          successText: successText,
          warningText: warningText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          prefixText: prefixText,
          suffixText: suffixText,
          showClearButton: showClearButton,
          showCounter: showCounter,
          labelPlacement: labelPlacement,
          floatingLabelBehavior: floatingLabelBehavior,
          controller: controller,
          initialValue: initialValue,
          focusNode: focusNode,
          autofocus: autofocus,
          width: width,
          minLines: minLines,
          maxLines: maxLines,
          isFullWidth: isFullWidth,
          backgroundColor: backgroundColor,
          borderRadius: borderRadius,
          textInputAction: textInputAction,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          autofillHints: autofillHints,
          validator: validator,
          asyncValidator: asyncValidator,
          autovalidateMode: autovalidateMode,
          isRequired: isRequired,
          requiredMessage: requiredMessage,
          validateOnChange: validateOnChange,
          validateOnFocusLost: validateOnFocusLost,
          enabled: enabled,
          readOnly: readOnly,
          isLoading: isLoading,
          onChanged: onChanged,
          onDebouncedChanged: onDebouncedChanged,
          debounceDuration: debounceDuration,
          onSubmitted: onSubmitted,
          onEditingComplete: onEditingComplete,
          onSaved: onSaved,
          onClear: onClear,
          onFocusChanged: onFocusChanged,
          onValidationChanged: onValidationChanged,
          motion: motion,
          style: style,
        );

  /// The input preset: keyboard, autofill, formatters and default icons. See
  /// [TapformTextFieldType].
  final TapformTextFieldType type;

  /// The visual style. When `null`, `TapformTextFieldThemeData.variant` or
  /// [TapformTextFieldVariant.outlined].
  final TapformTextFieldVariant? variant;

  /// The default visual height. When `null`, `TapformTextFieldThemeData.size`
  /// or [TapformTextFieldSize.medium].
  final TapformTextFieldSize? size;

  /// The geometry. When `null`, the style or the variant decides.
  final TapformTextFieldShape? shape;

  /// The label. See [labelPlacement] and [floatingLabelBehavior].
  final String? label;

  /// Placeholder shown while the field is empty.
  final String? hintText;

  /// Neutral text under the field.
  final String? helperText;

  /// An error shown regardless of [validator], for example a server-side
  /// error. When non-null it overrides the validators.
  final String? errorText;

  /// A success message. When non-null and there is no error or warning, the
  /// field is in the [TapformFieldState.success] state and shows a check.
  final String? successText;

  /// A warning message. When non-null and there is no error, the field is in
  /// the [TapformFieldState.warning] state.
  final String? warningText;

  /// Text that replaces the character count, when the counter is shown.
  final String? counterText;

  /// A screen-reader label for the field, used when [label] is not set or
  /// is not descriptive enough.
  final String? semanticLabel;

  /// A widget before the input text, inside the field. Not with [prefixText].
  final Widget? prefix;

  /// A widget after the input text, inside the field. Not with [suffixText].
  final Widget? suffix;

  /// An icon at the start of the field. Defaults to a search icon for
  /// [TapformTextFieldType.search].
  final Widget? prefixIcon;

  /// An icon at the end of the field, after the built-in actions (loading,
  /// clear, password toggle).
  final Widget? suffixIcon;

  /// Text before the input. Defaults to the currency symbol for
  /// [TapformTextFieldType.currency] when it comes first.
  final String? prefixText;

  /// Text after the input. Defaults to `%` for
  /// [TapformTextFieldType.percentage] and to a trailing currency symbol.
  final String? suffixText;

  /// Whether a clear button appears while the field is enabled, editable and
  /// not empty. When `null`, only search fields show it.
  final bool? showClearButton;

  /// Whether a character counter is shown. When `null`, it is shown when
  /// [maxLength] is set.
  final bool? showCounter;

  /// Maximum lines of helper, success and warning text (default 1, 2 for
  /// success and warning).
  final int? helperMaxLines;

  /// Maximum lines of the error message (default 2).
  final int? errorMaxLines;

  /// Where the label goes. When `null`, above the field for
  /// [TapformTextFieldVariant.minimal] and inside otherwise.
  final TapformLabelPlacement? labelPlacement;

  /// When a label placed inside floats above the text: always, never or
  /// automatically (when focused or filled; the default).
  final FloatingLabelBehavior? floatingLabelBehavior;

  /// An optional text controller. The caller owns it: this widget never
  /// disposes it. When omitted, the field creates, restores (with
  /// [restorationId]) and disposes its own. Not with [initialValue].
  final TextEditingController? controller;

  /// The initial text when no [controller] is given; [Form] reset restores
  /// it.
  final String? initialValue;

  /// An optional focus node. The caller owns it: this widget never disposes
  /// it.
  final FocusNode? focusNode;

  /// Whether the field requests focus when first built.
  final bool autofocus;

  /// Restoration ID of the field's own controller, so its text survives
  /// state restoration. Has no effect with an external [controller].
  ///
  /// Ignored for password and credit card fields and whenever [obscureText]
  /// is true: restoration data is saved by the platform, and sensitive text
  /// is never persisted.
  final String? restorationId;

  /// A fixed width. When `null`, see [isFullWidth].
  final double? width;

  /// A fixed surface height for single-line fields; the minimum height for
  /// multi-line ones. Overrides [size]'s height.
  final double? height;

  /// The minimum surface height. Overrides [size]'s height.
  final double? minimumHeight;

  /// The maximum surface height, for example to cap a growing multi-line
  /// field, which then scrolls.
  final double? maximumHeight;

  /// Space around the whole field, including its label and messages.
  final EdgeInsetsGeometry? padding;

  /// Space between the border and the text. Defaults to [size]'s padding.
  final EdgeInsetsGeometry? contentPadding;

  /// Horizontal alignment of the text.
  final TextAlign textAlign;

  /// Vertical alignment of the text within the surface (the spec's
  /// "alignment"). Defaults to centred for single-line fields.
  final TextAlignVertical? textAlignVertical;

  /// The minimum visible lines. When `null`, the preset decides.
  final int? minLines;

  /// The maximum visible lines. When `null`, the preset decides (one, or
  /// unlimited for [TapformTextFieldType.multiline]). Password fields are
  /// always one line.
  final int? maxLines;

  /// Whether the surface fills the parent's height. Requires [minLines] and
  /// [maxLines] to be `null` and a bounded height.
  final bool expands;

  /// Whether to use the metrics of the next smaller [size].
  final bool isDense;

  /// Whether the field fills the available width. When false and [width] is
  /// `null`, it is at most 320 logical pixels wide.
  final bool isFullWidth;

  /// Background (fill) colour in the idle state.
  final Color? backgroundColor;

  /// Default colour of the text and icons.
  final Color? foregroundColor;

  /// Colour of the input text.
  final Color? textColor;

  /// Colour of the hint.
  final Color? hintColor;

  /// Colour of the label.
  final Color? labelColor;

  /// Colour of the helper text.
  final Color? helperColor;

  /// Colour of the error border, label and message.
  final Color? errorColor;

  /// Colour of the success border, check and message.
  final Color? successColor;

  /// Colour of the warning border and message.
  final Color? warningColor;

  /// Colour of the cursor.
  final Color? cursorColor;

  /// Colour of the selection highlight.
  final Color? selectionColor;

  /// Background colour while disabled.
  final Color? disabledBackgroundColor;

  /// Background colour while read-only.
  final Color? readOnlyBackgroundColor;

  /// Corner radii; override the radius implied by [shape] (except pill).
  final BorderRadius? borderRadius;

  /// Border width while not focused; 0 removes the border.
  final double? borderWidth;

  /// Border colour in the idle state.
  final Color? borderColor;

  /// Border colour while focused.
  final Color? focusedBorderColor;

  /// Border colour while showing an error.
  final Color? errorBorderColor;

  /// Border colour while disabled.
  final Color? disabledBorderColor;

  /// A custom border that replaces the resolved one while enabled.
  final InputBorder? enabledBorder;

  /// A custom border while focused.
  final InputBorder? focusedBorder;

  /// A custom border while showing an error.
  final InputBorder? errorBorder;

  /// A custom border while focused and showing an error.
  final InputBorder? focusedErrorBorder;

  /// A custom border while disabled.
  final InputBorder? disabledBorder;

  /// The gradient of the gradient variant's border.
  final Gradient? borderGradient;

  /// Shadows drawn outside the field's shape.
  final List<BoxShadow>? shadows;

  /// Style of the input text.
  final TextStyle? textStyle;

  /// Style of the resting label.
  final TextStyle? labelStyle;

  /// Style of the hint.
  final TextStyle? hintStyle;

  /// Style of the helper, success and warning messages.
  final TextStyle? helperStyle;

  /// Style of the error message.
  final TextStyle? errorStyle;

  /// Style of the counter.
  final TextStyle? counterStyle;

  /// Style of the floating label.
  final TextStyle? floatingLabelStyle;

  /// The keyboard. When `null`, the preset decides.
  final TextInputType? keyboardType;

  /// The keyboard action button. When `null`, the preset decides.
  final TextInputAction? textInputAction;

  /// How the keyboard capitalises text.
  final TextCapitalization textCapitalization;

  /// Extra input formatters, applied after the preset's formatters.
  final List<TextInputFormatter>? inputFormatters;

  /// The maximum number of characters (grapheme clusters).
  final int? maxLength;

  /// How [maxLength] is enforced.
  final MaxLengthEnforcement? maxLengthEnforcement;

  /// Whether the text is hidden. When `null`, only password fields hide it.
  final bool? obscureText;

  /// The character shown for each hidden character.
  final String obscuringCharacter;

  /// Whether autocorrect is on. When `null`, the preset decides.
  final bool? autocorrect;

  /// Whether keyboard suggestions are on. When `null`, the preset decides.
  final bool? enableSuggestions;

  /// Autofill hints. When `null`, the preset decides.
  final Iterable<String>? autofillHints;

  /// Whether text can be selected, copied and pasted. Defaults to `true`
  /// except for obscured text, which cannot be copied.
  final bool? enableInteractiveSelection;

  /// Validates the text when the enclosing [Form] validates, or as set by
  /// [autovalidateMode]. See `TapformValidators`.
  final FormFieldValidator<String>? validator;

  /// Validates the text asynchronously, for example against a server, after
  /// the synchronous checks pass. It runs after [validationDebounce] when
  /// [validateOnChange] is set, when focus leaves with [validateOnFocusLost],
  /// and from [TapformTextFieldState.validateAsync] and
  /// [TapformTextField.validateForm]. Results for outdated text are ignored.
  /// If it throws, [asyncValidationFailedText] is shown.
  final TapformAsyncValidator? asyncValidator;

  /// When to run the synchronous validators automatically. Defaults to
  /// [AutovalidateMode.onUserInteraction] with [validateOnChange], otherwise
  /// to the enclosing [Form]'s mode.
  final AutovalidateMode? autovalidateMode;

  /// Whether the field must not be empty. Adds a required marker to the label
  /// and fails validation with [requiredMessage] when the text is blank.
  final bool isRequired;

  /// The error shown when a required field is blank.
  final String requiredMessage;

  /// Quiet period before [asyncValidator] runs during typing.
  final Duration validationDebounce;

  /// Whether validation runs as the user types (without shaking).
  final bool validateOnChange;

  /// Whether validation runs when focus leaves the field.
  final bool validateOnFocusLost;

  /// The error shown when [asyncValidator] throws.
  final String asyncValidationFailedText;

  /// Whether the field accepts input and focus.
  final bool enabled;

  /// Whether the text can be selected and copied but not changed.
  final bool readOnly;

  /// Whether to show a progress indicator in the field. The text stays
  /// editable and is never discarded; combine with [readOnly] to block
  /// editing while loading.
  final bool isLoading;

  /// Whether an obscured field shows a show/hide button. When `null`, password
  /// fields show it.
  final bool? showPasswordToggle;

  /// The mouse cursor over the field.
  final MouseCursor? mouseCursor;

  /// Called for taps outside the field while it has focus. When `null`, the
  /// platform default applies.
  final TapRegionCallback? onTapOutside;

  /// Called on every change made by the user, the clear button, URL
  /// normalisation or a form reset. Changes the caller makes directly to its
  /// own [controller] do not trigger it.
  final ValueChanged<String>? onChanged;

  /// Called once with the latest text after [debounceDuration] passes
  /// without further changes. A pending call is cancelled when the widget is
  /// disposed or [debounceDuration], [onDebouncedChanged] or [controller]
  /// changes.
  final ValueChanged<String>? onDebouncedChanged;

  /// Quiet period before [onDebouncedChanged] fires.
  final Duration debounceDuration;

  /// Called when the user submits with the keyboard action (a search, for
  /// search fields).
  final ValueChanged<String>? onSubmitted;

  /// Called when the user finishes editing, before [onSubmitted].
  final VoidCallback? onEditingComplete;

  /// Called when the field is tapped.
  final GestureTapCallback? onTap;

  /// Called with the text when the enclosing [Form] is saved.
  final FormFieldSetter<String>? onSaved;

  /// Called after the clear button empties the field.
  final VoidCallback? onClear;

  /// Called when the field gains or loses focus.
  final ValueChanged<bool>? onFocusChanged;

  /// Called after the displayed error changes, with the new error or `null`.
  final ValueChanged<String?>? onValidationChanged;

  /// Whether the package animates the field. Overrides [motion].
  final bool? enableAnimation;

  /// Duration of the package's transitions. Overrides [motion].
  final Duration? animationDuration;

  /// Curve of the package's transitions. Overrides [motion].
  final Curve? animationCurve;

  /// Whether the focused field glows. Overrides [motion].
  final bool? enableFocusGlow;

  /// Whether the field shakes when validation fails. Overrides [motion].
  final bool? enableErrorShake;

  /// Whether validation errors trigger a haptic. Overrides [motion].
  final bool? enableHapticFeedback;

  /// Motion settings, over `TapformTextFieldThemeData.motion`.
  final TapformTextFieldMotion? motion;

  /// Blur strength of the glass variant. Overrides `style.glass`.
  final double? blurSigma;

  /// Opacity of the glass tint, from 0 to 1. Overrides `style.glass`.
  final double? glassOpacity;

  /// Tint of the glass surface. Overrides `style.glass`.
  final Color? glassTint;

  /// The specular border of the glass surface. Overrides `style.glass`.
  final Gradient? glassBorderGradient;

  /// The sheen colour of the glass surface. Overrides `style.glass`.
  final Color? glassHighlightColor;

  /// The opaque colour used instead of glass for high contrast. Overrides
  /// `style.glass`.
  final Color? fallbackColor;

  /// Per-property style overrides, over the theme. The field's own
  /// parameters win over it.
  final TapformTextFieldStyle? style;

  /// Options of [TapformTextFieldType.number].
  final TapformNumberOptions numberOptions;

  /// For [TapformTextFieldType.number]: called with the parsed value (an
  /// [int] without a fraction, otherwise a [double]) or `null` when empty.
  final ValueChanged<num?>? onNumberChanged;

  /// Options of [TapformTextFieldType.currency].
  final TapformCurrencyOptions currencyOptions;

  /// For [TapformTextFieldType.currency]: called with the amount in integer
  /// minor units, or `null` when empty.
  final ValueChanged<TapformMoney?>? onAmountChanged;

  /// Options of [TapformTextFieldType.percentage].
  final TapformPercentageOptions percentageOptions;

  /// For [TapformTextFieldType.percentage]: called with the value in the
  /// scale of `TapformPercentageOptions.scale` (0–100 by default), or `null`.
  final ValueChanged<double?>? onPercentageChanged;

  /// Options of [TapformTextFieldType.phone].
  final TapformPhoneOptions phoneOptions;

  /// For [TapformTextFieldType.phone]: called with the number and the
  /// selected country, or `null` when empty.
  final ValueChanged<TapformPhoneNumber?>? onPhoneChanged;

  /// Options of [TapformTextFieldType.creditCard].
  final TapformCardOptions cardOptions;

  /// For [TapformTextFieldType.creditCard]: called when the detected brand
  /// changes.
  final ValueChanged<TapformCardBrand>? onCardBrandChanged;

  /// For [TapformTextFieldType.url]: whether `https://` is added to an address
  /// without a scheme when focus leaves or the user submits.
  final bool normalizeUrl;

  /// For [TapformTextFieldType.password]: whether a strength meter is shown
  /// under the field.
  final bool showStrengthIndicator;

  /// Rates the password for the strength meter. Defaults to
  /// [TapformPasswordStrength.estimate].
  final TapformPasswordStrengthEstimator? strengthEstimator;

  /// Labels of the strength meter, for localisation. Defaults to English.
  final Map<TapformPasswordStrength, String>? strengthLabels;

  /// Screen-reader label and tooltip of the clear button.
  final String clearButtonSemanticLabel;

  /// Screen-reader label and tooltip of the password toggle while hidden.
  final String showPasswordSemanticLabel;

  /// Screen-reader label and tooltip of the password toggle while visible.
  final String hidePasswordSemanticLabel;

  /// Screen-reader text of the required marker.
  final String requiredSemanticLabel;

  /// Screen-reader text of the progress indicator.
  final String loadingSemanticLabel;

  /// Screen-reader label and tooltip of the country selector.
  final String countrySelectorSemanticLabel;

  /// Validates every field of the [Form] behind [formKey], including the
  /// asynchronous validators of the [TapformTextField]s in it, and completes
  /// with whether all of them are valid.
  ///
  /// Call it instead of `FormState.validate` when any field has an
  /// [asyncValidator], and submit only when it completes with `true`:
  ///
  /// ```dart
  /// Future<void> submit() async {
  ///   if (!await TapformTextField.validateForm(formKey)) return;
  ///   formKey.currentState!.save();
  /// }
  /// ```
  static Future<bool> validateForm(GlobalKey<FormState> formKey) async {
    final form = formKey.currentState;
    final context = formKey.currentContext;
    if (form == null || context == null) return false;
    final syncValid = form.validate();
    final fields = <TapformTextFieldState>[];
    void visit(Element element) {
      if (element is StatefulElement &&
          element.state is TapformTextFieldState) {
        fields.add(element.state as TapformTextFieldState);
      }
      element.visitChildren(visit);
    }

    context.visitChildElements(visit);
    final results = await Future.wait([
      for (final field in fields) field._completeAsync(),
    ]);
    return syncValid && results.every((valid) => valid);
  }

  @override
  State<TapformTextField> createState() => TapformTextFieldState();
}

/// Masks digits of the text for display without changing it. Internal.
class _FieldTextController extends TextEditingController {
  _FieldTextController.fromValue(super.value) : super.fromValue();

  /// When set, every digit except the last [_visibleDigits] is drawn as
  /// this character.
  String? maskCharacter;
  int _visibleDigits = 4;

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final mask = maskCharacter;
    if (mask == null || text.isEmpty) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    var digits = 0;
    for (final unit in text.codeUnits) {
      if (unit >= 0x30 && unit <= 0x39) digits++;
    }
    var seen = 0;
    final buffer = StringBuffer();
    for (final char in text.split('')) {
      final unit = char.codeUnitAt(0);
      if (unit >= 0x30 && unit <= 0x39) {
        buffer.write(seen < digits - _visibleDigits ? mask : char);
        seen++;
      } else {
        buffer.write(char);
      }
    }
    return TextSpan(style: style, text: buffer.toString());
  }
}

class _RestorableFieldController
    extends RestorableChangeNotifier<_FieldTextController> {
  _RestorableFieldController(this._initial);

  final TextEditingValue _initial;

  @override
  _FieldTextController createDefaultValue() =>
      _FieldTextController.fromValue(_initial);

  @override
  _FieldTextController fromPrimitives(Object? data) =>
      _FieldTextController.fromValue(TextEditingValue(text: data! as String));

  @override
  Object toPrimitives() => value.text;
}

/// The form field inside [TapformTextField]. Internal.
class _TapformFormField extends FormField<String> {
  const _TapformFormField({
    super.key,
    required super.builder,
    super.validator,
    super.onSaved,
    super.initialValue,
    super.enabled,
    super.autovalidateMode,
    super.forceErrorText,
    required this.onResetting,
    required this.onAfterReset,
    required this.onValidated,
  });

  final VoidCallback onResetting;
  final VoidCallback onAfterReset;
  final ValueChanged<bool> onValidated;

  @override
  FormFieldState<String> createState() => _TapformFormFieldState();
}

class _TapformFormFieldState extends FormFieldState<String> {
  _TapformFormField get _field => widget as _TapformFormField;

  /// Sets the value without marking the field as changed by the user.
  void syncValue(String text) => setValue(text);

  @override
  void reset() {
    _field.onResetting();
    super.reset();
    _field.onAfterReset();
  }

  @override
  bool validate() {
    final valid = super.validate();
    _field.onValidated(valid);
    return valid;
  }
}

/// State of a [TapformTextField].
///
/// Reach it with a `GlobalKey<TapformTextFieldState>` to validate
/// asynchronously, clear the field or read its validation status.
class TapformTextFieldState extends State<TapformTextField>
    with RestorationMixin {
  final GlobalKey<_TapformFormFieldState> _fieldKey = GlobalKey();
  final GlobalKey<FieldShakerState> _shakerKey = GlobalKey();
  _RestorableFieldController? _ownedController;
  FocusNode? _ownedFocusNode;
  Timer? _debounce;
  Timer? _validationTimer;
  bool _obscured = true;
  bool _hasText = false;
  bool _focused = false;
  bool _hovered = false;
  TapformCountry? _country;
  TapformCardBrand _brand = TapformCardBrand.unknown;
  ResolvedFieldMotion? _motion;

  int _asyncGeneration = 0;
  String? _asyncValue;
  String? _asyncError;
  Future<String?>? _inFlight;
  String? _inFlightValue;
  bool _validating = false;
  String? _reportedError;

  TextEditingController get _controller =>
      widget.controller ?? _ownedController!.value;

  FocusNode get _focusNode => widget.focusNode ?? _ownedFocusNode!;

  /// The current text.
  String get text => _controller.text;

  /// Whether the asynchronous validator is running.
  bool get isValidating => _validating;

  /// The error currently shown, or `null`.
  String? get errorText => _fieldKey.currentState?.errorText;

  /// Whether the field currently shows an error.
  bool get hasError => _fieldKey.currentState?.hasError ?? false;

  /// The selected country of a phone field, or `null`.
  TapformCountry? get country => _country;

  @override
  String? get restorationId => _isSensitive ? null : widget.restorationId;

  /// Whether the text must never leave memory (for example in restoration
  /// data).
  bool get _isSensitive =>
      widget.type == TapformTextFieldType.password ||
      widget.type == TapformTextFieldType.creditCard ||
      widget.obscureText == true;

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    if (_ownedController != null) _registerOwnedController();
    final text = _controller.text;
    final field = _fieldKey.currentState;
    if (field != null) {
      field.syncValue(text);
    } else {
      // On a cold start this runs before the first build, when the form
      // field does not exist yet. It starts from the initial value (which a
      // form reset returns to), so give it the restored text once built.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fieldKey.currentState?.syncValue(_controller.text);
      });
    }
    _hasText = text.isNotEmpty;
    _brand = _detectBrand(text);
  }

  void _registerOwnedController() =>
      registerForRestoration(_ownedController!, 'controller');

  void _createOwnedController(TextEditingValue value) {
    _ownedController = _RestorableFieldController(value);
    if (!restorePending) _registerOwnedController();
  }

  @override
  void initState() {
    super.initState();
    final controller = widget.controller;
    _country = _initialCountry();
    // The owned controller cannot be read before restoration registers it.
    final text = controller?.text ?? _initialText();
    if (controller == null) {
      _createOwnedController(TextEditingValue(text: text));
    } else {
      controller.addListener(_handleControllerChanged);
    }
    if (widget.focusNode == null) _ownedFocusNode = _createFocusNode();
    _focusNode.addListener(_handleFocusChanged);
    _focused = _focusNode.hasFocus;
    _hasText = text.isNotEmpty;
    _brand = _detectBrand(text);
    _updateMirror();
  }

  /// A display copy of a caller's controller for card fields, so that the
  /// number can be masked whatever controller the caller passes. Kept in
  /// sync both ways; the caller's controller stays the source of truth.
  _FieldTextController? _mirror;
  TextEditingController? _mirrorSource;

  /// The controller the inner TextField renders.
  TextEditingController get _displayController => _mirror ?? _controller;

  void _updateMirror() {
    final source = widget.type == TapformTextFieldType.creditCard
        ? widget.controller
        : null;
    if (source == _mirrorSource) return;
    _disposeMirror();
    if (source == null) return;
    _mirrorSource = source;
    _mirror = _FieldTextController.fromValue(source.value)
      ..addListener(_syncSourceFromMirror);
    source.addListener(_syncMirrorFromSource);
  }

  void _disposeMirror() {
    _mirrorSource?.removeListener(_syncMirrorFromSource);
    _mirror?.dispose();
    _mirror = null;
    _mirrorSource = null;
  }

  void _syncMirrorFromSource() {
    final mirror = _mirror;
    final source = _mirrorSource;
    if (mirror == null || source == null) return;
    if (mirror.value != source.value) mirror.value = source.value;
  }

  void _syncSourceFromMirror() {
    final mirror = _mirror;
    final source = _mirrorSource;
    if (mirror == null || source == null) return;
    if (source.value != mirror.value) source.value = mirror.value;
  }

  TapformCountry? _initialCountry() {
    final options = widget.phoneOptions;
    if (widget.type != TapformTextFieldType.phone) return null;
    return options.initialCountry ??
        (options.showCountrySelector && options.countries.isNotEmpty
            ? options.countries.first
            : null);
  }

  TapformCardBrand _detectBrand(String text) =>
      widget.type == TapformTextFieldType.creditCard &&
              widget.cardOptions.detectBrand
          ? TapformCardBrand.detect(digitsOf(text))
          : TapformCardBrand.unknown;

  FocusNode _createFocusNode() => FocusNode(debugLabel: 'TapformTextField');

  @override
  void didUpdateWidget(TapformTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChanged);
      widget.controller?.addListener(_handleControllerChanged);
      if (oldWidget.controller != null && widget.controller == null) {
        _createOwnedController(oldWidget.controller!.value);
      }
      if (widget.controller != null) {
        _fieldKey.currentState?.syncValue(widget.controller!.text);
        if (oldWidget.controller == null) {
          unregisterFromRestoration(_ownedController!);
          _ownedController!.dispose();
          _ownedController = null;
        }
      }
      _hasText = _controller.text.isNotEmpty;
      _cancelDebounce();
      _resetAsync();
    }
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocusNode)
          ?.removeListener(_handleFocusChanged);
      if (widget.focusNode == null) {
        _ownedFocusNode = _createFocusNode();
      } else {
        _ownedFocusNode?.dispose();
        _ownedFocusNode = null;
      }
      _focusNode.addListener(_handleFocusChanged);
      _focused = _focusNode.hasFocus;
    }
    if (widget.debounceDuration != oldWidget.debounceDuration ||
        widget.onDebouncedChanged != oldWidget.onDebouncedChanged) {
      _cancelDebounce();
    }
    if (widget.asyncValidator != oldWidget.asyncValidator ||
        widget.validationDebounce != oldWidget.validationDebounce) {
      _resetAsync();
    }
    if (widget.type != oldWidget.type ||
        widget.phoneOptions != oldWidget.phoneOptions) {
      final country = _country;
      if (country == null || !widget.phoneOptions.countries.contains(country)) {
        _country = _initialCountry();
      }
    }
    if (widget.type != oldWidget.type ||
        widget.cardOptions != oldWidget.cardOptions) {
      _brand = _detectBrand(_controller.text);
    }
    _updateMirror();
  }

  @override
  void dispose() {
    _cancelDebounce();
    _validationTimer?.cancel();
    _asyncGeneration++;
    widget.controller?.removeListener(_handleControllerChanged);
    _disposeMirror();
    _focusNode.removeListener(_handleFocusChanged);
    _ownedFocusNode?.dispose();
    _ownedController?.dispose();
    super.dispose();
  }

  void _cancelDebounce() {
    _debounce?.cancel();
    _debounce = null;
  }

  void _resetAsync() {
    _validationTimer?.cancel();
    _validationTimer = null;
    _asyncGeneration++;
    _asyncValue = null;
    _asyncError = null;
    _inFlight = null;
    _inFlightValue = null;
    _validating = false;
  }

  void _setHasText(bool value) {
    if (value != _hasText) setState(() => _hasText = value);
  }

  void _handleControllerChanged() {
    final text = widget.controller!.text;
    final field = _fieldKey.currentState;
    if (field != null && field.value != text) field.didChange(text);
    _setHasText(text.isNotEmpty);
    _updateBrand(text);
  }

  void _handleFocusChanged() {
    final focused = _focusNode.hasFocus;
    if (focused == _focused) return;
    setState(() => _focused = focused);
    widget.onFocusChanged?.call(focused);
    if (!focused) {
      _normalizeUrlIfNeeded();
      if (widget.validateOnFocusLost) {
        _fieldKey.currentState?.validate();
        _scheduleAsync(immediate: true);
      }
    }
  }

  void _handleChanged(String value) {
    _fieldKey.currentState?.didChange(value);
    _afterTextChanged(value, notify: true);
  }

  void _handleSubmitted(String value) {
    if (_normalizeUrlIfNeeded()) value = _controller.text;
    widget.onSubmitted?.call(value);
  }

  void _afterTextChanged(String value, {required bool notify}) {
    _setHasText(value.isNotEmpty);
    if (notify) widget.onChanged?.call(value);
    if (widget.onDebouncedChanged != null) {
      _debounce?.cancel();
      _debounce = Timer(widget.debounceDuration, () {
        _debounce = null;
        widget.onDebouncedChanged?.call(value);
      });
    }
    _notifyTypedValue(value);
    if (widget.validateOnChange) _scheduleAsync();
  }

  /// Replaces the text as if the user had typed it.
  void _setText(String text) {
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _fieldKey.currentState?.didChange(text);
    _afterTextChanged(text, notify: true);
  }

  bool _normalizeUrlIfNeeded() {
    if (widget.type != TapformTextFieldType.url || !widget.normalizeUrl) {
      return false;
    }
    final text = _controller.text;
    final normalized = normalizeUrl(text);
    if (normalized == text) return false;
    _setText(normalized);
    return true;
  }

  void _notifyTypedValue(String text) {
    switch (widget.type) {
      case TapformTextFieldType.number:
        widget.onNumberChanged?.call(widget.numberOptions.parse(text));
      case TapformTextFieldType.currency:
        widget.onAmountChanged?.call(widget.currencyOptions.parse(text));
      case TapformTextFieldType.percentage:
        widget.onPercentageChanged?.call(
          widget.percentageOptions.parse(text),
        );
      case TapformTextFieldType.phone:
        widget.onPhoneChanged?.call(
          _phoneNumberOf(text),
        );
      case TapformTextFieldType.creditCard:
        _updateBrand(text);
      default:
    }
  }

  void _updateBrand(String text) {
    final brand = _detectBrand(text);
    if (brand == _brand) return;
    setState(() => _brand = brand);
    widget.onCardBrandChanged?.call(brand);
  }

  void _selectCountry(TapformCountry country) {
    if (country == _country) return;
    setState(() => _country = country);
    _setText(
      formatPhoneText(
        digitsOf(_controller.text),
        country: country,
        formatAsYouType: widget.phoneOptions.formatAsYouType,
      ),
    );
  }

  /// Empties the field, as the clear button does.
  void clear() {
    _setText('');
    _resetAsync();
    widget.onClear?.call();
  }

  void _clearFromButton() {
    clear();
    _focusNode.requestFocus();
  }

  void _toggleObscured() => setState(() => _obscured = !_obscured);

  void _handleReset() {
    _cancelDebounce();
    _resetAsync();
    // Like TextFormField: an external controller returns to its text at the
    // last build, an owned one to the (formatted) initial value.
    _controller.text = _fieldKey.currentState?.widget.initialValue ?? '';
  }

  void _handleAfterReset() {
    final text = _controller.text;
    _setHasText(text.isNotEmpty);
    widget.onChanged?.call(text);
    _notifyTypedValue(text);
  }

  void _handleValidated(bool valid) {
    if (valid) return;
    final motion = _motion;
    _shakerKey.currentState?.shake(
      enabled: motion?.errorShake ?? false,
      haptic: motion?.haptics ?? false,
    );
  }

  String? _combinedValidator(String? value) {
    final text = value ?? '';
    if (widget.isRequired && text.trim().isEmpty) return widget.requiredMessage;
    final error = widget.validator?.call(text);
    if (error != null) return error;
    return _asyncValue == text ? _asyncError : null;
  }

  bool get _syncValid {
    final text = _controller.text;
    if (widget.isRequired && text.trim().isEmpty) return false;
    return widget.validator?.call(text) == null;
  }

  void _scheduleAsync({bool immediate = false}) {
    _validationTimer?.cancel();
    _validationTimer = null;
    if (widget.asyncValidator == null) return;
    final text = _controller.text;
    if (!_syncValid || _asyncValue == text) return;
    if (immediate) {
      _runAsync(text);
      return;
    }
    _validationTimer = Timer(widget.validationDebounce, () {
      _validationTimer = null;
      if (mounted) _runAsync(text);
    });
  }

  Future<String?> _runAsync(String text) {
    final inFlight = _inFlight;
    if (inFlight != null && _inFlightValue == text) return inFlight;
    final generation = ++_asyncGeneration;
    setState(() => _validating = true);
    final validator = widget.asyncValidator!;
    final failedText = widget.asyncValidationFailedText;
    final future = () async {
      try {
        return await validator(text);
      } catch (_) {
        // The error itself is not reported: it may contain the value.
        return failedText;
      }
    }();
    _inFlight = future;
    _inFlightValue = text;
    future.then((error) {
      if (!mounted || generation != _asyncGeneration) return;
      _inFlight = null;
      _inFlightValue = null;
      setState(() => _validating = false);
      if (_controller.text != text) return;
      _asyncValue = text;
      _asyncError = error;
      _fieldKey.currentState?.validate();
    });
    return future;
  }

  /// Validates the field, including [TapformTextField.asyncValidator], and
  /// shows the result. Completes with whether the text is valid.
  ///
  /// The synchronous validators run first; the asynchronous one runs only
  /// when they pass. A result for text that changed in the meantime is
  /// ignored and the future completes with `false`.
  Future<bool> validateAsync() async {
    _validationTimer?.cancel();
    _validationTimer = null;
    final field = _fieldKey.currentState;
    if (field == null || !field.validate()) return false;
    return _completeAsync();
  }

  Future<bool> _completeAsync() async {
    final field = _fieldKey.currentState;
    if (field == null) return false;
    if (widget.asyncValidator == null) return !field.hasError;
    if (!_syncValid) return false;
    final text = _controller.text;
    if (_asyncValue == text) return _asyncError == null;
    final error = await _runAsync(text);
    if (!mounted) return false;
    return _controller.text == text && error == null;
  }

  void _reportError(String? error) {
    if (error == _reportedError) return;
    _reportedError = error;
    final callback = widget.onValidationChanged;
    if (callback == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) callback(error);
    });
  }

  TapformTextFieldStyle _instanceStyle(bool singleLine) {
    final w = widget;
    final hasGlass = w.blurSigma != null ||
        w.glassOpacity != null ||
        w.glassTint != null ||
        w.glassBorderGradient != null ||
        w.glassHighlightColor != null ||
        w.fallbackColor != null;
    return TapformTextFieldStyle(
      backgroundColor: w.backgroundColor,
      foregroundColor: w.foregroundColor,
      textColor: w.textColor,
      hintColor: w.hintColor,
      labelColor: w.labelColor,
      helperColor: w.helperColor,
      errorColor: w.errorColor,
      successColor: w.successColor,
      warningColor: w.warningColor,
      cursorColor: w.cursorColor,
      selectionColor: w.selectionColor,
      disabledBackgroundColor: w.disabledBackgroundColor,
      readOnlyBackgroundColor: w.readOnlyBackgroundColor,
      borderRadius: w.borderRadius,
      borderWidth: w.borderWidth,
      borderColor: w.borderColor,
      focusedBorderColor: w.focusedBorderColor,
      errorBorderColor: w.errorBorderColor,
      disabledBorderColor: w.disabledBorderColor,
      borderGradient: w.borderGradient,
      shadows: w.shadows,
      textStyle: w.textStyle,
      labelStyle: w.labelStyle,
      hintStyle: w.hintStyle,
      helperStyle: w.helperStyle,
      errorStyle: w.errorStyle,
      counterStyle: w.counterStyle,
      floatingLabelStyle: w.floatingLabelStyle,
      contentPadding: w.contentPadding,
      minHeight: w.height ?? w.minimumHeight,
      maxHeight: w.height != null && singleLine ? w.height : w.maximumHeight,
      glass: hasGlass
          ? TapformGlassStyle(
              blurSigma: w.blurSigma,
              opacity: w.glassOpacity,
              tint: w.glassTint,
              borderGradient: w.glassBorderGradient,
              highlightColor: w.glassHighlightColor,
              fallbackColor: w.fallbackColor,
            )
          : null,
    );
  }

  TapformTextFieldMotion _instanceMotion() =>
      (widget.motion ?? const TapformTextFieldMotion()).merge(
        TapformTextFieldMotion(
          enableAnimation: widget.enableAnimation,
          duration: widget.animationDuration,
          curve: widget.animationCurve,
          enableFocusGlow: widget.enableFocusGlow,
          enableErrorShake: widget.enableErrorShake,
          enableHapticFeedback: widget.enableHapticFeedback,
        ),
      );

  static Widget? _noCounter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) =>
      null;

  /// The phone number in [text]: for the selected country, or in full
  /// international form when no country is selected.
  TapformPhoneNumber? _phoneNumberOf(String text) {
    if (text.trim().isEmpty) return null;
    final country = _country;
    if (country != null) {
      return widget.phoneOptions.parse(text, country: country);
    }
    final digits = digitsOf(text);
    return digits.isEmpty
        ? null
        : TapformPhoneNumber(country: null, nationalNumber: digits);
  }

  TextFieldPreset _preset() => TextFieldPreset.of(
        widget.type,
        numberOptions: widget.numberOptions,
        currencyOptions: widget.currencyOptions,
        percentageOptions: widget.percentageOptions,
        cardOptions: widget.cardOptions,
        country: widget.type == TapformTextFieldType.phone ? _country : null,
        formatPhoneAsYouType: widget.phoneOptions.formatAsYouType,
      );

  /// [TapformTextField.initialValue] passed through the type's formatters
  /// and [TapformTextField.inputFormatters], as if it had been typed.
  String _initialText([TextFieldPreset? preset]) {
    final text = widget.initialValue ?? '';
    if (text.isEmpty) return text;
    final formatters = [
      ...(preset ?? _preset()).formatters,
      ...?widget.inputFormatters,
    ];
    var value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    for (final formatter in formatters) {
      value = formatter.formatEditUpdate(TextEditingValue.empty, value);
    }
    return value.text;
  }

  @override
  Widget build(BuildContext context) {
    final preset = _preset();
    return _TapformFormField(
      key: _fieldKey,
      initialValue: widget.controller?.text ?? _initialText(preset),
      validator: _combinedValidator,
      onSaved: widget.onSaved,
      enabled: widget.enabled,
      autovalidateMode: widget.autovalidateMode ??
          (widget.validateOnChange ? AutovalidateMode.onUserInteraction : null),
      forceErrorText: widget.errorText,
      onResetting: _handleReset,
      onAfterReset: _handleAfterReset,
      onValidated: _handleValidated,
      builder: (field) => _buildField(context, field, preset),
    );
  }

  Widget _buildField(
    BuildContext context,
    FormFieldState<String> field,
    TextFieldPreset preset,
  ) {
    final error = field.errorText;
    _reportError(error);

    final obscure = widget.obscureText ?? preset.obscureText;
    final showToggle = obscure &&
        (widget.showPasswordToggle ??
            widget.type == TapformTextFieldType.password);
    final obscured = obscure && (!showToggle || _obscured);

    var maxLines = obscure ? 1 : (widget.maxLines ?? preset.maxLines);
    int? minLines = obscure ? null : (widget.minLines ?? preset.minLines);
    if (widget.expands) {
      maxLines = null;
      minLines = null;
    }
    if (minLines != null && maxLines != null && minLines > maxLines) {
      minLines = maxLines;
    }
    final singleLine = maxLines == 1;

    final loading = widget.isLoading || _validating;
    final frame = FieldFrame.resolve(
      context,
      variant: widget.variant,
      size: widget.size,
      shape: widget.shape,
      style: widget.style,
      instance: _instanceStyle(singleLine),
      motion: _instanceMotion(),
      labelPlacement: widget.labelPlacement,
      isDense: widget.isDense,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      loading: loading,
      focused: _focused,
      hovered: _hovered,
      filled: _hasText,
      errorText: error,
      warningText: widget.warningText,
      successText: widget.successText,
      helperText: widget.helperText,
      errorMaxLines: widget.errorMaxLines,
      helperMaxLines: widget.helperMaxLines,
    );
    _motion = frame.motion;
    final style = frame.style;
    final duration = frame.motion.duration;

    final controller = _displayController;
    if (controller is _FieldTextController) {
      final mask = widget.type == TapformTextFieldType.creditCard &&
          widget.cardOptions.maskWhenUnfocused &&
          !_focused;
      controller
        ..maskCharacter = mask ? widget.cardOptions.maskCharacter : null
        .._visibleDigits = widget.cardOptions.visibleDigits;
    }

    final showClear = (widget.showClearButton ?? preset.showClearButton) &&
        widget.enabled &&
        !widget.readOnly &&
        _hasText;
    final suffixChildren = <Widget>[
      if (loading)
        Semantics(
          label: widget.loadingSemanticLabel,
          child: fieldProgress(style, animate: frame.motion.animate),
        ),
      if (frame.has(TapformFieldState.success) && !loading)
        SizedBox.square(
          dimension: iconBoxOf(style),
          child: Center(
            child: FieldSuccessCheck(
              color: style.helperStyle.color ?? style.successColor,
              size: style.iconSize,
              duration: duration,
            ),
          ),
        ),
      if (showClear)
        TweenAnimationBuilder<double>(
          key: const ValueKey('clear'),
          tween: Tween(begin: frame.motion.animate ? 0 : 1, end: 1),
          duration: duration,
          curve: Curves.easeOutBack,
          builder: (context, t, child) => Opacity(
            opacity: t.clamp(0.0, 1.0),
            child: Transform.scale(scale: 0.6 + 0.4 * t, child: child),
          ),
          child: fieldIconButton(
            style: style,
            icon: const Icon(Icons.clear),
            tooltip: widget.clearButtonSemanticLabel,
            onPressed: _clearFromButton,
          ),
        ),
      if (showToggle)
        fieldIconButton(
          style: style,
          tooltip: _obscured
              ? widget.showPasswordSemanticLabel
              : widget.hidePasswordSemanticLabel,
          onPressed: widget.enabled ? _toggleObscured : null,
          icon: AnimatedSwitcher(
            duration: duration,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: RotationTransition(
                turns: Tween(begin: 0.85, end: 1.0).animate(animation),
                child: child,
              ),
            ),
            child: Icon(
              _obscured ? Icons.visibility : Icons.visibility_off,
              key: ValueKey(_obscured),
            ),
          ),
        ),
      if (widget.type == TapformTextFieldType.creditCard &&
          widget.cardOptions.showBrandIcon &&
          _brand != TapformCardBrand.unknown)
        _BrandBadge(brand: _brand, style: style),
      if (widget.suffixIcon != null) frame.sizedIcon(widget.suffixIcon)!,
    ];

    Widget? prefixIcon = widget.prefixIcon ??
        (preset.showSearchIcon ? const Icon(Icons.search) : null);
    final phone = widget.phoneOptions;
    final country = _country;
    if (widget.type == TapformTextFieldType.phone &&
        phone.showCountrySelector &&
        phone.countries.isNotEmpty &&
        country != null) {
      final selector = _CountrySelector(
        countries: phone.countries,
        selected: country,
        style: style,
        enabled: widget.enabled && !widget.readOnly,
        tooltip: widget.countrySelectorSemanticLabel,
        onSelected: _selectCountry,
      );
      final icon = frame.sizedIcon(prefixIcon);
      prefixIcon = icon == null
          ? selector
          : Row(mainAxisSize: MainAxisSize.min, children: [icon, selector]);
    }

    final decoration = frame.decoration(
      label: widget.label,
      isRequired: widget.isRequired,
      requiredSemanticLabel: widget.requiredSemanticLabel,
      hintText: widget.hintText,
      floatingLabelBehavior: widget.floatingLabelBehavior,
      prefix: widget.prefix,
      suffix: widget.suffix,
      prefixIcon: prefixIcon,
      suffixIcon: fieldAffixRow(suffixChildren),
      prefixText:
          widget.prefix == null ? widget.prefixText ?? preset.prefixText : null,
      suffixText:
          widget.suffix == null ? widget.suffixText ?? preset.suffixText : null,
      alignLabelWithHint: !singleLine,
      customBorders: FieldCustomBorders(
        enabled: widget.enabledBorder,
        focused: widget.focusedBorder,
        error: widget.errorBorder,
        focusedError: widget.focusedErrorBorder,
        disabled: widget.disabledBorder,
      ),
    );

    Widget input = TextField(
      controller: controller,
      focusNode: _focusNode,
      decoration: decoration,
      keyboardType: widget.keyboardType ?? preset.keyboardType,
      textInputAction: widget.textInputAction ?? preset.textInputAction,
      textCapitalization: widget.textCapitalization,
      style: style.textStyle,
      textAlign: widget.textAlign,
      textAlignVertical: widget.textAlignVertical ??
          (singleLine ? TextAlignVertical.center : null),
      autofocus: widget.autofocus,
      obscureText: obscured,
      obscuringCharacter: widget.obscuringCharacter,
      autocorrect: widget.autocorrect ?? preset.autocorrect,
      enableSuggestions: widget.enableSuggestions ?? preset.enableSuggestions,
      maxLines: maxLines,
      minLines: minLines,
      expands: widget.expands,
      maxLength: widget.maxLength,
      maxLengthEnforcement: widget.maxLengthEnforcement,
      onChanged: _handleChanged,
      onEditingComplete: widget.onEditingComplete,
      onSubmitted: _handleSubmitted,
      onTap: widget.onTap,
      onTapOutside: widget.onTapOutside,
      inputFormatters: [...preset.formatters, ...?widget.inputFormatters],
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      cursorColor: style.cursorColor,
      autofillHints:
          widget.enabled ? widget.autofillHints ?? preset.autofillHints : null,
      mouseCursor: widget.mouseCursor,
      enableInteractiveSelection: widget.enableInteractiveSelection,
      buildCounter: _noCounter,
    );
    final selectionColor = style.selectionColor;
    if (selectionColor != null) {
      input = TextSelectionTheme(
        data: TextSelectionTheme.of(context)
            .copyWith(selectionColor: selectionColor),
        child: input,
      );
    }
    // A label inside the decoration names the input already; a label drawn
    // above it does not, so it becomes the input's semantic label.
    final semanticLabel = widget.semanticLabel ??
        (frame.labelPlacement == TapformLabelPlacement.inside
            ? null
            : widget.label);
    if (semanticLabel != null) {
      input = Semantics(label: semanticLabel, child: input);
    }

    final showCounter = widget.showCounter ?? widget.maxLength != null;
    return frame.chrome(
      input: input,
      label: widget.label,
      isRequired: widget.isRequired,
      requiredSemanticLabel: widget.requiredSemanticLabel,
      counter: showCounter
          ? FieldCounter(
              controller: controller,
              style: style,
              maxLength: widget.maxLength,
              duration: duration,
              counterText: widget.counterText,
            )
          : null,
      below: widget.type == TapformTextFieldType.password &&
              widget.showStrengthIndicator
          ? _StrengthMeter(
              controller: controller,
              style: style,
              estimator:
                  widget.strengthEstimator ?? TapformPasswordStrength.estimate,
              labels: widget.strengthLabels ?? _defaultStrengthLabels,
              duration: duration,
            )
          : null,
      shakerKey: _shakerKey,
      onHoverChanged: widget.enabled
          ? (hovered) {
              if (hovered != _hovered) setState(() => _hovered = hovered);
            }
          : null,
      animateSize: !singleLine && !widget.expands,
      expands: widget.expands,
      width: widget.width,
      isFullWidth: widget.isFullWidth,
      padding: widget.padding,
    );
  }
}

const Map<TapformPasswordStrength, String> _defaultStrengthLabels = {
  TapformPasswordStrength.weak: 'Weak',
  TapformPasswordStrength.fair: 'Fair',
  TapformPasswordStrength.good: 'Good',
  TapformPasswordStrength.strong: 'Strong',
};

class _StrengthMeter extends StatelessWidget {
  const _StrengthMeter({
    required this.controller,
    required this.style,
    required this.estimator,
    required this.labels,
    required this.duration,
  });

  final TextEditingController controller;
  final ResolvedFieldStyle style;
  final TapformPasswordStrengthEstimator estimator;
  final Map<TapformPasswordStrength, String> labels;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        if (value.text.isEmpty) return const SizedBox.shrink();
        final strength = estimator(value.text);
        final level = strength.index + 1;
        final color = switch (strength) {
          TapformPasswordStrength.weak => style.errorColor,
          TapformPasswordStrength.fair => style.warningColor,
          TapformPasswordStrength.good => scheme.primary,
          TapformPasswordStrength.strong => style.successColor,
        };
        final label = labels[strength] ?? strength.name;
        final padding =
            style.contentPadding.resolve(Directionality.of(context));
        return Padding(
          padding: EdgeInsets.fromLTRB(padding.left, 6, padding.right, 0),
          child: Semantics(
            liveRegion: true,
            label: label,
            child: ExcludeSemantics(
              child: Row(
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    if (i > 0) const SizedBox(width: 4),
                    Expanded(
                      child: AnimatedContainer(
                        duration: duration,
                        height: 4,
                        decoration: BoxDecoration(
                          color: i < level
                              ? color
                              : scheme.onSurface.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 8),
                  Text(label, style: style.helperStyle.copyWith(color: color)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BrandBadge extends StatelessWidget {
  const _BrandBadge({required this.brand, required this.style});

  final TapformCardBrand brand;
  final ResolvedFieldStyle style;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8, start: 4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          brand.displayName,
          style: style.helperStyle.copyWith(
            color: scheme.onSecondaryContainer,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _CountrySelector extends StatelessWidget {
  const _CountrySelector({
    required this.countries,
    required this.selected,
    required this.style,
    required this.enabled,
    required this.tooltip,
    required this.onSelected,
  });

  final List<TapformCountry> countries;
  final TapformCountry selected;
  final ResolvedFieldStyle style;
  final bool enabled;
  final String tooltip;
  final ValueChanged<TapformCountry> onSelected;

  @override
  Widget build(BuildContext context) {
    final text = style.textStyle.copyWith(color: style.textColor);
    return PopupMenuButton<TapformCountry>(
      tooltip: tooltip,
      enabled: enabled,
      initialValue: selected,
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final country in countries)
          PopupMenuItem(
            value: country,
            child: Text(
              '${country.flag ?? ''} ${country.name} (${country.dialCode})'
                  .trim(),
            ),
          ),
      ],
      child: Semantics(
        button: true,
        label: '$tooltip ${selected.name} ${selected.dialCode}',
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected.flag != null) ...[
                  Text(selected.flag!, style: text),
                  const SizedBox(width: 4),
                ],
                Text(selected.dialCode, style: text),
                Icon(
                  Icons.arrow_drop_down,
                  size: style.iconSize,
                  color: style.iconColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
