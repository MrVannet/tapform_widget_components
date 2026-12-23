import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/field_borders.dart' show solidGradient;
import '../core/field_chrome.dart';
import '../core/field_frame.dart';
import '../core/field_style_resolver.dart';
import '../tapform_text_field_motion.dart';
import '../tapform_text_field_style.dart';
import '../tapform_text_field_types.dart';

// The implementation shared by `TapformOtpField` and `TapformPinField`:
// one real, invisible text field receives every input (typing, IME,
// paste, autofill, backspace) and a row of cells shows its characters.
// Internal; not exported.

/// Keeps only the characters a code accepts, upper-cased letters when they
/// are allowed, and at most [length] of them. Internal.
class CodeInputFormatter extends TextInputFormatter {
  /// Creates the formatter.
  const CodeInputFormatter({required this.length, required this.allowLetters});

  /// The number of characters of the code.
  final int length;

  /// Whether letters (A–Z, a–z) are accepted besides digits.
  final bool allowLetters;

  /// Filters [text] to the accepted characters, at most [length] of them.
  String filter(String text) {
    final buffer = StringBuffer();
    var count = 0;
    for (final unit in text.codeUnits) {
      if (count == length) break;
      if (unit >= 0x30 && unit <= 0x39) {
        buffer.writeCharCode(unit);
        count++;
      } else if (allowLetters && unit >= 0x41 && unit <= 0x5A) {
        buffer.writeCharCode(unit);
        count++;
      } else if (allowLetters && unit >= 0x61 && unit <= 0x7A) {
        buffer.writeCharCode(unit - 0x20);
        count++;
      }
    }
    return buffer.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = filter(newValue.text);
    if (text == newValue.text) return newValue;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// A row of code cells over one invisible text field. Internal: the public
/// widgets are `TapformOtpField` and `TapformPinField`, which document every
/// parameter.
class CodeField extends StatefulWidget {
  /// Creates a code field.
  const CodeField({
    super.key,
    required this.length,
    required this.obscureText,
    required this.obscuringCharacter,
    required this.allowPaste,
    required this.allowLetters,
    required this.autofillHints,
    required this.defaultSemanticLabel,
    this.obscuringWidget,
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
    this.semanticLabel,
    this.semanticHint,
    this.validator,
    this.autovalidateMode,
    this.onSaved,
  });

  /// See `TapformOtpField.length`.
  final int length;

  /// See `TapformOtpField.obscureText`.
  final bool obscureText;

  /// See `TapformOtpField.obscuringCharacter`.
  final String obscuringCharacter;

  /// See `TapformPinField.obscuringWidget`.
  final Widget? obscuringWidget;

  /// See `TapformOtpField.allowPaste`.
  final bool allowPaste;

  /// See `TapformOtpField.allowLetters`.
  final bool allowLetters;

  /// See `TapformOtpField.autofillHints`.
  final Iterable<String>? autofillHints;

  /// The label read by screen readers when neither [semanticLabel] nor
  /// [label] is set.
  final String defaultSemanticLabel;

  /// See `TapformOtpField.controller`.
  final TextEditingController? controller;

  /// See `TapformOtpField.initialValue`.
  final String? initialValue;

  /// See `TapformOtpField.focusNode`.
  final FocusNode? focusNode;

  /// See `TapformOtpField.autofocus`.
  final bool autofocus;

  /// See `TapformOtpField.onChanged`.
  final ValueChanged<String>? onChanged;

  /// See `TapformOtpField.onCompleted`.
  final ValueChanged<String>? onCompleted;

  /// See `TapformOtpField.cellSize`.
  final Size? cellSize;

  /// See `TapformOtpField.cellSpacing`.
  final double cellSpacing;

  /// See `TapformOtpField.cellStyle`.
  final TapformTextFieldStyle? cellStyle;

  /// See `TapformOtpField.variant`.
  final TapformTextFieldVariant? variant;

  /// See `TapformOtpField.size`.
  final TapformTextFieldSize? size;

  /// See `TapformOtpField.shape`.
  final TapformTextFieldShape? shape;

  /// See `TapformOtpField.style`.
  final TapformTextFieldStyle? style;

  /// See `TapformOtpField.motion`.
  final TapformTextFieldMotion? motion;

  /// See `TapformOtpField.label`.
  final String? label;

  /// See `TapformOtpField.helperText`.
  final String? helperText;

  /// See `TapformOtpField.errorText`.
  final String? errorText;

  /// See `TapformOtpField.successText`.
  final String? successText;

  /// See `TapformOtpField.warningText`.
  final String? warningText;

  /// See `TapformOtpField.isRequired`.
  final bool isRequired;

  /// See `TapformOtpField.requiredMessage`.
  final String requiredMessage;

  /// See `TapformOtpField.requiredSemanticLabel`.
  final String requiredSemanticLabel;

  /// See `TapformOtpField.enabled`.
  final bool enabled;

  /// See `TapformOtpField.width`.
  final double? width;

  /// See `TapformOtpField.isFullWidth`.
  final bool isFullWidth;

  /// See `TapformOtpField.padding`.
  final EdgeInsetsGeometry? padding;

  /// See `TapformOtpField.semanticLabel`.
  final String? semanticLabel;

  /// See `TapformOtpField.semanticHint`.
  final String? semanticHint;

  /// See `TapformOtpField.validator`.
  final FormFieldValidator<String>? validator;

  /// See `TapformOtpField.autovalidateMode`.
  final AutovalidateMode? autovalidateMode;

  /// See `TapformOtpField.onSaved`.
  final FormFieldSetter<String>? onSaved;

  @override
  State<CodeField> createState() => _CodeFieldState();
}

class _CodeFormField extends FormField<String> {
  const _CodeFormField({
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
  FormFieldState<String> createState() => _CodeFormFieldState();
}

class _CodeFormFieldState extends FormFieldState<String> {
  _CodeFormField get _field => widget as _CodeFormField;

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

class _CodeFieldState extends State<CodeField> {
  final GlobalKey<_CodeFormFieldState> _fieldKey = GlobalKey();
  final GlobalKey<FieldShakerState> _shakerKey = GlobalKey();
  TextEditingController? _ownedController;
  FocusNode? _ownedFocusNode;
  bool _focused = false;
  bool _hovered = false;
  bool _wasComplete = false;
  ResolvedFieldMotion? _motion;

  TextEditingController get _controller =>
      widget.controller ?? _ownedController!;

  FocusNode get _focusNode => widget.focusNode ?? _ownedFocusNode!;

  CodeInputFormatter get _formatter => CodeInputFormatter(
        length: widget.length,
        allowLetters: widget.allowLetters,
      );

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      final text = _formatter.filter(widget.initialValue ?? '');
      _ownedController = TextEditingController(text: text);
    }
    _controller.addListener(_handleControllerChanged);
    if (widget.focusNode == null) _ownedFocusNode = _createFocusNode();
    _focusNode.addListener(_handleFocusChanged);
    _focused = _focusNode.hasFocus;
    _wasComplete = _controller.text.length >= widget.length;
  }

  FocusNode _createFocusNode() => FocusNode(debugLabel: 'TapformCodeField');

  @override
  void didUpdateWidget(CodeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      final old = oldWidget.controller ?? _ownedController!;
      old.removeListener(_handleControllerChanged);
      if (widget.controller == null) {
        _ownedController = TextEditingController.fromValue(old.value);
      } else {
        _ownedController?.dispose();
        _ownedController = null;
      }
      _controller.addListener(_handleControllerChanged);
      _fieldKey.currentState?.syncValue(_controller.text);
      _wasComplete = _controller.text.length >= widget.length;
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
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChanged);
    _focusNode.removeListener(_handleFocusChanged);
    _ownedController?.dispose();
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  void _handleControllerChanged() {
    final value = _controller.value;
    // A code that became incomplete, for example because the caller
    // cleared the controller after a wrong code, can complete again. The
    // flag is only lowered here: user edits raise it in _handleChanged,
    // which runs after this listener, so onCompleted still fires for them.
    if (value.text.length < widget.length) _wasComplete = false;
    // The caret always stays after the last character, so that typing
    // fills the next cell and backspace empties the last one, wherever the
    // user taps. A selection made to paste over is left alone.
    final end = value.text.length;
    if (value.selection.isCollapsed &&
        value.selection.baseOffset != end &&
        !value.composing.isValid) {
      _controller.selection = TextSelection.collapsed(offset: end);
      return;
    }
    final field = _fieldKey.currentState;
    if (field != null && field.value != value.text) {
      field.didChange(value.text);
    }
    setState(() {});
  }

  void _handleFocusChanged() {
    final focused = _focusNode.hasFocus;
    if (focused != _focused) setState(() => _focused = focused);
  }

  void _handleChanged(String text) {
    _fieldKey.currentState?.didChange(text);
    widget.onChanged?.call(text);
    final complete = text.length >= widget.length;
    if (complete && !_wasComplete) {
      if (_motion?.haptics ?? false) HapticFeedback.lightImpact();
      widget.onCompleted?.call(text);
    }
    _wasComplete = complete;
  }

  void _handleReset() {
    _controller.value = TextEditingValue(
      text: _formatter.filter(widget.initialValue ?? ''),
    );
  }

  void _handleAfterReset() {
    final text = _controller.text;
    _fieldKey.currentState?.syncValue(text);
    _wasComplete = text.length >= widget.length;
    widget.onChanged?.call(text);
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
    if (widget.isRequired && text.isEmpty) return widget.requiredMessage;
    return widget.validator?.call(text);
  }

  @override
  Widget build(BuildContext context) {
    return _CodeFormField(
      key: _fieldKey,
      initialValue: _controller.text,
      validator: _combinedValidator,
      onSaved: widget.onSaved,
      enabled: widget.enabled,
      autovalidateMode: widget.autovalidateMode,
      forceErrorText: widget.errorText,
      onResetting: _handleReset,
      onAfterReset: _handleAfterReset,
      onValidated: _handleValidated,
      builder: (field) => _buildField(context, field),
    );
  }

  FieldFrame _resolve(
    BuildContext context,
    String? error, {
    required bool focused,
    required bool filled,
  }) {
    final base = widget.style;
    final cell = widget.cellStyle;
    return FieldFrame.resolve(
      context,
      variant: widget.variant,
      size: widget.size,
      shape: widget.shape,
      style: base == null ? cell : (cell == null ? base : base.merge(cell)),
      motion: widget.motion,
      labelPlacement: TapformLabelPlacement.above,
      enabled: widget.enabled,
      focused: focused,
      hovered: _hovered,
      filled: filled,
      errorText: error,
      warningText: widget.warningText,
      successText: widget.successText,
      helperText: widget.helperText,
    );
  }

  Widget _buildField(BuildContext context, FormFieldState<String> field) {
    final error = field.errorText;
    final text = _controller.text;
    final frame = _resolve(
      context,
      error,
      focused: _focused,
      filled: text.isNotEmpty,
    );
    _motion = frame.motion;
    final frames = <(bool, bool), FieldFrame>{};
    FieldFrame cellFrame({required bool active, required bool filled}) =>
        frames[(active, filled)] ??=
            _resolve(context, error, focused: active, filled: filled);

    final focused = _focused && widget.enabled;
    final activeIndex = math.min(text.length, widget.length - 1);
    final defaultSize = Size.square(math.max(frame.style.minHeight, 40));
    final requested = widget.cellSize ?? defaultSize;

    Widget cells = LayoutBuilder(
      builder: (context, constraints) {
        var cellWidth = requested.width;
        final spacing = widget.cellSpacing;
        final needed =
            cellWidth * widget.length + spacing * (widget.length - 1);
        if (constraints.maxWidth.isFinite && needed > constraints.maxWidth) {
          cellWidth = math.max(
            0,
            (constraints.maxWidth - spacing * (widget.length - 1)) /
                widget.length,
          );
        }
        final size = Size(cellWidth, requested.height);
        final characters = text.characters.toList();
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < widget.length; i++) ...[
              if (i > 0) SizedBox(width: spacing),
              _CodeCell(
                frame: cellFrame(
                  active: focused && i == activeIndex,
                  filled: i < characters.length,
                ),
                size: size,
                character: i < characters.length ? characters[i] : null,
                active: focused && i == activeIndex,
                obscureText: widget.obscureText,
                obscuringCharacter: widget.obscuringCharacter,
                obscuringWidget: widget.obscuringWidget,
              ),
            ],
          ],
        );
      },
    );
    cells = IgnorePointer(child: ExcludeSemantics(child: cells));

    final hint = widget.semanticHint ??
        '${widget.length} ${widget.allowLetters ? 'characters' : 'digits'}';
    Widget input = TextField(
      controller: _controller,
      focusNode: _focusNode,
      autofocus: widget.autofocus,
      enabled: widget.enabled,
      keyboardType: widget.allowLetters
          ? TextInputType.visiblePassword
          : TextInputType.number,
      textCapitalization: widget.allowLetters
          ? TextCapitalization.characters
          : TextCapitalization.none,
      textInputAction: TextInputAction.done,
      autocorrect: false,
      enableSuggestions: false,
      autofillHints: widget.enabled ? widget.autofillHints : null,
      obscureText: widget.obscureText,
      obscuringCharacter: widget.obscuringCharacter,
      enableInteractiveSelection: widget.allowPaste,
      showCursor: false,
      maxLength: widget.length,
      maxLengthEnforcement: MaxLengthEnforcement.enforced,
      buildCounter: _noCounter,
      inputFormatters: [_formatter],
      onChanged: _handleChanged,
      style: const TextStyle(color: Color(0x00000000)),
      cursorColor: const Color(0x00000000),
      magnifierConfiguration: TextMagnifierConfiguration.disabled,
      decoration: null,
    );
    input = TextSelectionTheme(
      data: TextSelectionTheme.of(context).copyWith(
        selectionColor: const Color(0x00000000),
        selectionHandleColor: const Color(0x00000000),
      ),
      child: input,
    );
    input = Semantics(
      label:
          widget.semanticLabel ?? widget.label ?? widget.defaultSemanticLabel,
      hint: hint,
      child: input,
    );

    final surface = Align(
      alignment: AlignmentDirectional.centerStart,
      child: Stack(
        children: [
          Positioned.fill(child: input),
          cells,
        ],
      ),
    );

    return frame.chrome(
      input: surface,
      label: widget.label,
      isRequired: widget.isRequired,
      requiredSemanticLabel: widget.requiredSemanticLabel,
      shakerKey: _shakerKey,
      decorateSurface: false,
      onHoverChanged: widget.enabled
          ? (hovered) {
              if (hovered != _hovered) setState(() => _hovered = hovered);
            }
          : null,
      width: widget.width,
      isFullWidth: widget.isFullWidth,
      padding: widget.padding,
    );
  }

  static Widget? _noCounter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) =>
      null;
}

class _CodeCell extends StatelessWidget {
  const _CodeCell({
    required this.frame,
    required this.size,
    required this.character,
    required this.active,
    required this.obscureText,
    required this.obscuringCharacter,
    required this.obscuringWidget,
  });

  final FieldFrame frame;
  final Size size;
  final String? character;
  final bool active;
  final bool obscureText;
  final String obscuringCharacter;
  final Widget? obscuringWidget;

  @override
  Widget build(BuildContext context) {
    final style = frame.style;
    final motion = frame.motion;
    final textStyle = style.textStyle.copyWith(
      color: style.textColor,
      fontWeight: FontWeight.w600,
      fontSize: math.max(14, size.height * 0.4),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final char = character;
    Widget? content;
    if (char != null) {
      content = obscureText
          ? (obscuringWidget ?? Text(obscuringCharacter, style: textStyle))
          : Text(char, style: textStyle);
      content = FittedBox(fit: BoxFit.scaleDown, child: content);
    } else if (active) {
      content = Container(
        width: 2,
        height: (textStyle.fontSize ?? 16) * 1.2,
        color: style.cursorColor,
      );
    }
    final decoration =
        buildFieldDecoration(style, states: frame.states).copyWith(
      contentPadding: EdgeInsets.zero,
      constraints: BoxConstraints.tight(size),
    );
    Widget cell = SizedBox.fromSize(
      size: size,
      child: InputDecorator(
        decoration: decoration,
        isFocused: active,
        isEmpty: char == null,
        expands: true,
        textAlignVertical: TextAlignVertical.center,
        child: Center(
          child: AnimatedSwitcher(
            duration: motion.duration,
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: KeyedSubtree(
              key: ValueKey(char == null ? (active ? '|' : '') : 'c$char'),
              child: content ?? const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
    final disabled = frame.has(TapformFieldState.disabled);
    if (style.variant == TapformTextFieldVariant.glass) {
      cell = Stack(
        children: [
          Positioned.fill(
            child: FieldGlassBackdrop(
              style: style,
              focused: active,
              disabled: disabled,
              duration: motion.duration,
            ),
          ),
          cell,
        ],
      );
    }
    if (style.variant == TapformTextFieldVariant.gradient) {
      final solid = disabled ||
          frame.has(TapformFieldState.error) ||
          frame.has(TapformFieldState.warning) ||
          frame.has(TapformFieldState.success) ||
          style.borderGradient == null;
      cell = FieldGradientStroke(
        shape: style.shape,
        gradient:
            solid ? solidGradient(style.borderColor) : style.borderGradient!,
        width: style.borderWidth,
        rotate: motion.animateGradient && !solid && active,
        cycle: motion.gradientCycle,
        duration: motion.duration,
        child: cell,
      );
    }
    return cell;
  }
}
