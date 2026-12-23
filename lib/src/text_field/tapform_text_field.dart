import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/tapform_components_theme.dart';
import 'tapform_text_field_style.dart';
import 'text_field_presets.dart';

/// Input presets for [TapformTextField].
///
/// A preset chooses the keyboard, input action, autofill hints, obscuring,
/// autocorrect, line count and default input formatters. Each choice can be
/// overridden with the matching [TapformTextField] parameter.
enum TapformTextFieldType {
  /// Single-line free text.
  standard,

  /// Email address: email keyboard and autofill, whitespace removed, no
  /// autocorrect.
  email,

  /// Password: obscured, with a show/hide toggle, password autofill and no
  /// suggestions.
  password,

  /// Search: search action, search icon, and a clear button by default.
  search,

  /// Plain number: digits only, plus an optional leading `-` and one decimal
  /// separator (see [TapformTextField.allowNegative] and
  /// [TapformTextField.allowDecimal]).
  numeric,

  /// Multi-line text: at least three lines, growing with content.
  multiline,
}

/// A themeable text field with input presets, validation, an optional clear
/// button, password visibility toggle and debounced change callbacks.
///
/// It is a [FormField] (through [TextFormField]), so it takes part in
/// [Form] validation, saving and resetting.
///
/// **Ownership.** A [controller] or [focusNode] passed in belongs to the
/// caller and is never disposed by this widget. When they are omitted, the
/// widget manages its own and disposes them. They may be swapped at any
/// time; the current text and selection are kept.
///
/// [onChanged] and [onDebouncedChanged] fire for edits made by the user,
/// the clear button and [Form] reset. Changes the caller makes directly to
/// its own [controller] do not trigger them, as with [TextFormField].
///
/// Styling is resolved per property: [TapformComponentsTheme.textField], then
/// [style]. Unset properties fall back to the app's
/// `InputDecorationTheme` and Material defaults.
///
/// ```dart
/// TapformTextField(
///   type: TapformTextFieldType.email,
///   label: 'Email',
///   validator: TapformValidators.compose([
///     TapformValidators.required('Email is required'),
///     TapformValidators.email('Enter a valid email address'),
///   ]),
/// )
/// ```
class TapformTextField extends StatefulWidget {
  /// Creates a text field.
  ///
  /// At most one of [controller] and [initialValue] may be provided.
  const TapformTextField({
    super.key,
    this.type = TapformTextFieldType.standard,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.label,
    this.hint,
    this.helperText,
    this.helperMaxLines,
    this.errorMaxLines,
    this.errorText,
    this.validator,
    this.autovalidateMode,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onSaved,
    this.onDebouncedChanged,
    this.debounceDuration = const Duration(milliseconds: 300),
    this.showClearButton,
    this.allowDecimal = false,
    this.allowNegative = false,
    this.enabled = true,
    this.readOnly = false,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLength,
    this.minLines,
    this.maxLines,
    this.textInputAction,
    this.keyboardType,
    this.autofillHints,
    this.style,
    this.clearButtonSemanticLabel = 'Clear text',
    this.showPasswordSemanticLabel = 'Show password',
    this.hidePasswordSemanticLabel = 'Hide password',
    this.autofocus = false,
  }) : assert(
          controller == null || initialValue == null,
          'Provide either a controller or an initialValue, not both.',
        );

  /// The input preset.
  final TapformTextFieldType type;

  /// An optional text controller. The caller owns it; this widget never
  /// disposes it.
  final TextEditingController? controller;

  /// An optional focus node. The caller owns it; this widget never disposes
  /// it.
  final FocusNode? focusNode;

  /// The initial text when no [controller] is provided. [Form] reset
  /// restores this value.
  final String? initialValue;

  /// The floating label.
  final String? label;

  /// Hint shown while the field is empty.
  final String? hint;

  /// Helper text shown below the field.
  final String? helperText;

  /// The maximum number of lines for [helperText] before it is truncated
  /// with an ellipsis. When `null`, the Material default (one line) applies.
  final int? helperMaxLines;

  /// The maximum number of lines for the error message (from [validator] or
  /// [errorText]) before it is truncated with an ellipsis. When `null`, the
  /// Material default (one line) applies.
  final int? errorMaxLines;

  /// An error message that is shown regardless of [validator], for example
  /// a server-side error. When non-null it overrides the validator's
  /// message.
  final String? errorText;

  /// Validates the text when the enclosing [Form] validates, or as
  /// configured by [autovalidateMode]. See `TapformValidators`.
  final FormFieldValidator<String>? validator;

  /// When to validate automatically.
  final AutovalidateMode? autovalidateMode;

  /// Extra input formatters, applied after the preset's formatters.
  final List<TextInputFormatter>? inputFormatters;

  /// Called on every change made by the user, the clear button or a form
  /// reset.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits with the keyboard action.
  final ValueChanged<String>? onSubmitted;

  /// Called when the enclosing [Form] is saved.
  final FormFieldSetter<String>? onSaved;

  /// Called once with the latest value after [debounceDuration] passes
  /// without further changes.
  ///
  /// A pending call is cancelled when the widget is disposed or when
  /// [debounceDuration], [onDebouncedChanged] or [controller] changes.
  final ValueChanged<String>? onDebouncedChanged;

  /// Quiet period before [onDebouncedChanged] fires.
  final Duration debounceDuration;

  /// Whether a clear button appears while the field is enabled, editable
  /// and non-empty. When `null`, it appears for [TapformTextFieldType.search]
  /// only.
  final bool? showClearButton;

  /// For [TapformTextFieldType.numeric]: whether one decimal separator is
  /// allowed.
  ///
  /// Both `.` and `,` are accepted, since many locales show `,` on the
  /// decimal keypad, and the text always holds `.`. When pasted text mixes
  /// both, the last one is the decimal separator and the others are
  /// removed as thousands separators, so `1.234,56` becomes `1234.56`.
  final bool allowDecimal;

  /// For [TapformTextFieldType.numeric]: whether a leading `-` is allowed.
  final bool allowNegative;

  /// Whether the field accepts input and focus.
  final bool enabled;

  /// Whether the text can be selected and copied but not changed.
  final bool readOnly;

  /// A widget before the input. Defaults to a search icon for
  /// [TapformTextFieldType.search].
  final Widget? prefixIcon;

  /// A widget after the input, placed after the clear button and password
  /// toggle.
  final Widget? suffixIcon;

  /// The maximum number of characters, shown as a counter.
  final int? maxLength;

  /// The minimum visible lines. When `null`, the preset decides. Password
  /// fields are always one line.
  final int? minLines;

  /// The maximum visible lines. When `null`, the preset decides (one line,
  /// or unlimited for [TapformTextFieldType.multiline]).
  final int? maxLines;

  /// The keyboard action button. When `null`, the preset decides.
  final TextInputAction? textInputAction;

  /// The keyboard type. When `null`, the preset decides.
  final TextInputType? keyboardType;

  /// Autofill hints. When `null`, the preset decides.
  final Iterable<String>? autofillHints;

  /// Per-property overrides that win over [TapformComponentsTheme.textField].
  final TapformTextFieldStyle? style;

  /// Screen-reader label and tooltip of the clear button.
  final String clearButtonSemanticLabel;

  /// Screen-reader label and tooltip of the password toggle while hidden.
  final String showPasswordSemanticLabel;

  /// Screen-reader label and tooltip of the password toggle while visible.
  final String hidePasswordSemanticLabel;

  /// Whether the field requests focus when first built.
  final bool autofocus;

  @override
  State<TapformTextField> createState() => _TapformTextFieldState();
}

class _TapformTextFieldState extends State<TapformTextField> {
  final GlobalKey<FormFieldState<String>> _fieldKey = GlobalKey();
  FocusNode? _ownedFocusNode;
  Timer? _debounce;
  bool _obscured = true;
  bool _hasText = false;

  FocusNode get _focusNode => widget.focusNode ?? _ownedFocusNode!;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) _ownedFocusNode = _createFocusNode();
    widget.controller?.addListener(_handleControllerChanged);
    _hasText =
        (widget.controller?.text ?? widget.initialValue ?? '').isNotEmpty;
  }

  @override
  void didUpdateWidget(TapformTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      if (widget.focusNode == null) {
        _ownedFocusNode = _createFocusNode();
      } else {
        _ownedFocusNode?.dispose();
        _ownedFocusNode = null;
      }
    }
    if (widget.controller != oldWidget.controller) {
      oldWidget.controller?.removeListener(_handleControllerChanged);
      widget.controller?.addListener(_handleControllerChanged);
      final controller = widget.controller;
      if (controller != null) _hasText = controller.text.isNotEmpty;
      _cancelDebounce();
    }
    if (widget.debounceDuration != oldWidget.debounceDuration ||
        widget.onDebouncedChanged != oldWidget.onDebouncedChanged) {
      _cancelDebounce();
    }
  }

  @override
  void dispose() {
    _cancelDebounce();
    widget.controller?.removeListener(_handleControllerChanged);
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  FocusNode _createFocusNode() => FocusNode(debugLabel: 'TapformTextField');

  void _cancelDebounce() {
    _debounce?.cancel();
    _debounce = null;
  }

  void _setHasText(bool value) {
    if (value != _hasText) setState(() => _hasText = value);
  }

  void _handleControllerChanged() =>
      _setHasText(widget.controller!.text.isNotEmpty);

  void _handleChanged(String value) {
    _setHasText(value.isNotEmpty);
    widget.onChanged?.call(value);
    if (widget.onDebouncedChanged != null) {
      _debounce?.cancel();
      _debounce = Timer(widget.debounceDuration, () {
        _debounce = null;
        widget.onDebouncedChanged?.call(value);
      });
    }
  }

  void _clear() {
    _fieldKey.currentState?.didChange('');
    _handleChanged('');
    _focusNode.requestFocus();
  }

  void _toggleObscured() => setState(() => _obscured = !_obscured);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final components = TapformComponentsTheme.of(context);
    final style = (components.textField ?? const TapformTextFieldStyle()).merge(
      widget.style,
    );
    final preset = TextFieldPreset.of(
      widget.type,
      allowDecimal: widget.allowDecimal,
      allowNegative: widget.allowNegative,
    );

    final showClear = (widget.showClearButton ?? preset.showClearButton) &&
        widget.enabled &&
        !widget.readOnly &&
        _hasText;
    final suffixChildren = <Widget>[
      if (showClear)
        IconButton(
          tooltip: widget.clearButtonSemanticLabel,
          icon: const Icon(Icons.clear),
          onPressed: _clear,
        ),
      if (preset.obscureText)
        IconButton(
          tooltip: _obscured
              ? widget.showPasswordSemanticLabel
              : widget.hidePasswordSemanticLabel,
          onPressed: widget.enabled ? _toggleObscured : null,
          icon: AnimatedSwitcher(
            duration: components.effectiveAnimationDuration(context),
            child: Icon(
              _obscured ? Icons.visibility : Icons.visibility_off,
              key: ValueKey(_obscured),
            ),
          ),
        ),
      if (widget.suffixIcon != null) widget.suffixIcon!,
    ];
    final Widget? suffix = switch (suffixChildren.length) {
      0 => null,
      1 => suffixChildren.single,
      _ => Row(mainAxisSize: MainAxisSize.min, children: suffixChildren),
    };
    final prefix = widget.prefixIcon ??
        (preset.showSearchIcon ? const Icon(Icons.search) : null);

    final maxLines =
        preset.obscureText ? 1 : (widget.maxLines ?? preset.maxLines);
    var minLines =
        preset.obscureText ? null : (widget.minLines ?? preset.minLines);
    if (minLines != null && maxLines != null && minLines > maxLines) {
      minLines = maxLines;
    }

    return TextFormField(
      key: _fieldKey,
      controller: widget.controller,
      initialValue: widget.controller == null ? widget.initialValue : null,
      focusNode: _focusNode,
      decoration: _decoration(style, theme.colorScheme, prefix, suffix),
      keyboardType: widget.keyboardType ?? preset.keyboardType,
      textInputAction: widget.textInputAction ?? preset.textInputAction,
      autofillHints: widget.autofillHints ?? preset.autofillHints,
      obscureText: preset.obscureText && _obscured,
      autocorrect: preset.autocorrect,
      enableSuggestions: preset.enableSuggestions,
      minLines: minLines,
      maxLines: maxLines,
      maxLength: widget.maxLength,
      inputFormatters: [...preset.formatters, ...?widget.inputFormatters],
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      forceErrorText: widget.errorText,
      onChanged: _handleChanged,
      onFieldSubmitted: widget.onSubmitted,
      onSaved: widget.onSaved,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      style: style.textStyle,
      cursorColor: style.cursorColor,
      autofocus: widget.autofocus,
    );
  }

  InputDecoration _decoration(
    TapformTextFieldStyle style,
    ColorScheme scheme,
    Widget? prefix,
    Widget? suffix,
  ) {
    InputBorder? enabledBorder;
    InputBorder? focusedBorder;
    InputBorder? errorBorder;
    InputBorder? focusedErrorBorder;
    InputBorder? disabledBorder;
    if (style.hasBorderConfiguration) {
      final type = style.borderType ?? TapformInputBorderType.outline;
      InputBorder border(Color color, double width) {
        final side = BorderSide(color: color, width: width);
        return switch (type) {
          TapformInputBorderType.outline => OutlineInputBorder(
              borderRadius: BorderRadius.circular(style.borderRadius ?? 4),
              borderSide: side,
            ),
          TapformInputBorderType.underline => UnderlineInputBorder(
              borderSide: side,
            ),
          TapformInputBorderType.none => InputBorder.none,
        };
      }

      final width = style.borderWidth ?? 1;
      final focusedWidth = style.focusedBorderWidth ?? 2;
      final errorColor = style.errorColor ?? scheme.error;
      enabledBorder = border(style.borderColor ?? scheme.outline, width);
      focusedBorder = border(
        style.focusedBorderColor ?? scheme.primary,
        focusedWidth,
      );
      errorBorder = border(errorColor, width);
      focusedErrorBorder = border(errorColor, focusedWidth);
      disabledBorder = border(
        style.disabledBorderColor ?? scheme.onSurface.withValues(alpha: 0.12),
        width,
      );
    }
    final filled = style.fillColor != null || style.disabledFillColor != null;
    return InputDecoration(
      labelText: widget.label,
      hintText: widget.hint,
      helperText: widget.helperText,
      helperMaxLines: widget.helperMaxLines,
      errorMaxLines: widget.errorMaxLines,
      prefixIcon: prefix,
      suffixIcon: suffix,
      border: enabledBorder,
      enabledBorder: enabledBorder,
      focusedBorder: focusedBorder,
      errorBorder: errorBorder,
      focusedErrorBorder: focusedErrorBorder,
      disabledBorder: disabledBorder,
      errorStyle:
          style.errorColor == null ? null : TextStyle(color: style.errorColor),
      filled: filled ? true : null,
      fillColor: widget.enabled
          ? style.fillColor
          : (style.disabledFillColor ?? style.fillColor),
      contentPadding: style.contentPadding,
      labelStyle: style.labelStyle,
      hintStyle: style.hintStyle,
      helperStyle: style.helperStyle,
      prefixIconColor: style.iconColor,
      suffixIconColor: style.iconColor,
    );
  }
}
