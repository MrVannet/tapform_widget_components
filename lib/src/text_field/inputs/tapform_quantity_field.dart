import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../button/core/press_repeater.dart';
import '../../button/tapform_button.dart';
import '../../button/tapform_button_style.dart';
import '../../button/tapform_button_types.dart';
import '../core/field_style_resolver.dart';
import '../tapform_input_options.dart';
import '../tapform_text_field.dart';
import '../tapform_text_field_motion.dart';
import '../tapform_text_field_style.dart';
import '../tapform_text_field_types.dart';

/// A number field with decrement and increment buttons, for quantities.
///
/// The field is controlled: it shows [value] and reports changes through
/// [onChanged]; the caller stores the new value and rebuilds. When
/// [onChanged] is `null` the field is disabled.
///
/// Each button press changes the value by [step], clamped to [min] and
/// [max]; the decrement button is disabled at [min] and the increment
/// button at [max]. With [enableLongPress], holding a button repeats the
/// change, faster after a moment, until it is released or a limit is
/// reached. The Up and Down arrow keys step too.
///
/// The user can also type a number. Values within [min] and [max] are
/// reported as they are typed. When the user submits or the field loses
/// focus, the text is clamped to the range (not snapped to [step]) and
/// reported, and an empty or invalid text is replaced by the current
/// value.
///
/// The field is a `TapformTextField` of type number, so it takes the same
/// variants, sizes, styles and theme; the buttons are `TapformButton.icon`
/// buttons. After a button press screen readers announce the new value.
///
/// ```dart
/// TapformQuantityField(
///   label: 'Quantity',
///   value: quantity,
///   min: 1,
///   max: 99,
///   onChanged: (value) => setState(() => quantity = value),
/// )
/// ```
class TapformQuantityField extends StatefulWidget {
  /// Creates a quantity field.
  ///
  /// [step] must be positive and [min] must not exceed [max]. A [value]
  /// outside the range is shown clamped.
  const TapformQuantityField({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max,
    this.step = 1,
    this.enableLongPress = true,
    this.buttonVariant = TapformButtonVariant.text,
    this.buttonSize,
    this.buttonShape,
    this.buttonStyle,
    this.decrementIcon,
    this.incrementIcon,
    this.decrementSemanticLabel = 'Decrease',
    this.incrementSemanticLabel = 'Increase',
    this.variant,
    this.size,
    this.shape,
    this.style,
    this.motion,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.successText,
    this.warningText,
    this.labelPlacement,
    this.requiredSemanticLabel = 'required',
    this.enabled = true,
    this.readOnly = false,
    this.focusNode,
    this.autofocus = false,
    this.width,
    this.isFullWidth = true,
    this.padding,
    this.semanticLabel,
    this.validator,
    this.autovalidateMode,
    this.onSaved,
  })  : assert(step > 0, 'step must be greater than 0.'),
        assert(max == null || min <= max, 'min must not exceed max.');

  /// The current quantity.
  final int value;

  /// Called with the new quantity. When `null`, the field is disabled.
  final ValueChanged<int>? onChanged;

  /// The smallest allowed value. Negative values can be typed only when it
  /// is negative.
  final int min;

  /// The largest allowed value, or `null` for no limit.
  final int? max;

  /// The amount a button press adds or removes. Must be positive.
  final int step;

  /// Whether holding a button repeats the change.
  final bool enableLongPress;

  /// The appearance of the two buttons.
  final TapformButtonVariant buttonVariant;

  /// The size of the two buttons. Defaults to one that fits the field
  /// [size]; the buttons keep a 48 by 48 touch target either way.
  final TapformButtonSize? buttonSize;

  /// The shape of the two buttons. Defaults to a circle.
  final TapformButtonShape? buttonShape;

  /// Style overrides for the two buttons.
  final TapformButtonStyle? buttonStyle;

  /// Replaces the default remove icon.
  final Widget? decrementIcon;

  /// Replaces the default add icon.
  final Widget? incrementIcon;

  /// Screen-reader label of the decrement button.
  final String decrementSemanticLabel;

  /// Screen-reader label of the increment button.
  final String incrementSemanticLabel;

  /// The appearance of the field. Defaults to the theme's variant, then
  /// outlined.
  final TapformTextFieldVariant? variant;

  /// The size of the field. Defaults to the theme's size, then medium.
  final TapformTextFieldSize? size;

  /// The geometry of the field.
  final TapformTextFieldShape? shape;

  /// Style overrides for the field, over the theme.
  final TapformTextFieldStyle? style;

  /// Motion overrides. With haptic feedback enabled each button step
  /// clicks.
  final TapformTextFieldMotion? motion;

  /// The label.
  final String? label;

  /// The hint shown while the text is empty.
  final String? hintText;

  /// Helper text under the field.
  final String? helperText;

  /// An error shown under the field; it wins over the validator's error.
  final String? errorText;

  /// A success message under the field.
  final String? successText;

  /// A warning under the field.
  final String? warningText;

  /// Where the label goes.
  final TapformLabelPlacement? labelPlacement;

  /// How screen readers read a required marker.
  final String requiredSemanticLabel;

  /// Whether the field can be used. It is also disabled when [onChanged]
  /// is `null`.
  final bool enabled;

  /// Whether the text cannot be typed; the buttons still work.
  final bool readOnly;

  /// The focus node of the text. Owned by the caller and never disposed by
  /// the field; when `null` the field owns one.
  final FocusNode? focusNode;

  /// Whether the field takes focus when first built.
  final bool autofocus;

  /// A fixed width.
  final double? width;

  /// Whether the field fills the available width.
  final bool isFullWidth;

  /// Padding around the whole field.
  final EdgeInsetsGeometry? padding;

  /// The screen-reader label of the text. Defaults to [label].
  final String? semanticLabel;

  /// Validates the quantity: it gets the typed value, or `null` when the
  /// text is not a number.
  final FormFieldValidator<int>? validator;

  /// When the field validates itself.
  final AutovalidateMode? autovalidateMode;

  /// Called with the quantity by `FormState.save`.
  final FormFieldSetter<int>? onSaved;

  @override
  State<TapformQuantityField> createState() => _TapformQuantityFieldState();
}

class _TapformQuantityFieldState extends State<TapformQuantityField> {
  late final TextEditingController _controller;
  FocusNode? _ownedFocusNode;
  final PressRepeater _repeater = PressRepeater();
  bool _announce = false;
  int? _lastReported;
  bool _haptics = false;

  FocusNode get _focusNode => widget.focusNode ?? _ownedFocusNode!;

  bool get _enabled => widget.enabled && widget.onChanged != null;

  int _clamp(int value) {
    final max = widget.max;
    if (value < widget.min) return widget.min;
    if (max != null && value > max) return max;
    return value;
  }

  /// The value shown: the typed one when it is a number, else [value].
  int get _current =>
      _clamp(int.tryParse(_controller.text.trim()) ?? widget.value);

  bool get _canDecrement => _enabled && _current > widget.min;

  bool get _canIncrement {
    final max = widget.max;
    return _enabled && (max == null || _current < max);
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${_clamp(widget.value)}');
    _controller.addListener(_handleTextChanged);
    if (widget.focusNode == null) _ownedFocusNode = _createFocusNode();
  }

  FocusNode _createFocusNode() => FocusNode(debugLabel: 'TapformQuantityField');

  @override
  void didUpdateWidget(TapformQuantityField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      if (widget.focusNode == null) {
        _ownedFocusNode = _createFocusNode();
      } else {
        _ownedFocusNode?.dispose();
        _ownedFocusNode = null;
      }
    }
    if (!_enabled) _repeater.stop();
    if (widget.value != oldWidget.value) _lastReported = null;
    final value = _clamp(widget.value);
    if (value != _clamp(oldWidget.value) ||
        widget.min != oldWidget.min ||
        widget.max != oldWidget.max) {
      // Keep the text while the user is typing the same number.
      if (int.tryParse(_controller.text.trim()) != value) _setText(value);
    }
  }

  @override
  void dispose() {
    _repeater.dispose();
    _controller.removeListener(_handleTextChanged);
    _controller.dispose();
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  bool _canDecrementShown = false;
  bool _canIncrementShown = false;

  void _handleTextChanged() {
    if (_canDecrement != _canDecrementShown ||
        _canIncrement != _canIncrementShown) {
      setState(() {});
    }
  }

  void _setText(int value) {
    final text = '$value';
    if (_controller.text == text) return;
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  /// Reports [value] unless it is the value last reported or shown.
  void _report(int value) {
    if (value == (_lastReported ?? widget.value)) return;
    _lastReported = value;
    widget.onChanged?.call(value);
  }

  /// Changes the value by one step in [direction] (-1 or 1). Returns
  /// whether it changed.
  bool _step(int direction) {
    if (!_enabled) return false;
    final current = _current;
    final next = _clamp(current + direction * widget.step);
    if (next == current) return false;
    if (_haptics) HapticFeedback.selectionClick();
    _setText(next);
    setState(() => _announce = true);
    _report(next);
    return true;
  }

  void _handleChanged(String text) {
    if (_announce) setState(() => _announce = false);
    final value = int.tryParse(text.trim());
    if (value == null || value != _clamp(value)) return;
    _report(value);
  }

  void _normalize() {
    if (!_enabled) return;
    final typed = int.tryParse(_controller.text.trim());
    final value = typed == null ? _clamp(widget.value) : _clamp(typed);
    _setText(value);
    _report(value);
  }

  void _handleFocusChanged(bool focused) {
    if (!focused) _normalize();
  }

  Widget _button({
    required int direction,
    required bool enabled,
    required Widget icon,
    required String label,
    required TapformButtonSize size,
  }) {
    final button = TapformButton.icon(
      icon: icon,
      semanticLabel: label,
      variant: widget.buttonVariant,
      size: size,
      shape: widget.buttonShape ?? TapformButtonShape.circle,
      style: widget.buttonStyle,
      onPressed: enabled ? () => _step(direction) : null,
      onLongPress: enabled && widget.enableLongPress
          ? () => _repeater.start(() => mounted && _step(direction))
          : null,
    );
    if (!widget.enableLongPress) return button;
    return Listener(
      onPointerUp: (_) => _repeater.stop(),
      onPointerCancel: (_) => _repeater.stop(),
      child: button,
    );
  }

  @override
  Widget build(BuildContext context) {
    final (variant, size) =
        resolveVariantAndSize(context, widget.variant, widget.size);
    _haptics = ResolvedFieldMotion.of(
      context,
      variant: variant,
      instance: widget.motion,
    ).haptics;
    final buttonSize = widget.buttonSize ??
        switch (size) {
          TapformTextFieldSize.extraSmall ||
          TapformTextFieldSize.small =>
            TapformButtonSize.extraSmall,
          TapformTextFieldSize.medium => TapformButtonSize.small,
          TapformTextFieldSize.large => TapformButtonSize.medium,
          TapformTextFieldSize.extraLarge => TapformButtonSize.large,
        };
    _canDecrementShown = _canDecrement;
    _canIncrementShown = _canIncrement;
    final validator = widget.validator;
    final onSaved = widget.onSaved;

    final field = TapformTextField(
      type: TapformTextFieldType.number,
      numberOptions: TapformNumberOptions(allowNegative: widget.min < 0),
      controller: _controller,
      focusNode: _focusNode,
      autofocus: widget.autofocus,
      textAlign: TextAlign.center,
      textInputAction: TextInputAction.done,
      variant: widget.variant,
      size: widget.size,
      shape: widget.shape,
      style: widget.style,
      motion: widget.motion,
      label: widget.label,
      hintText: widget.hintText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      successText: widget.successText,
      warningText: widget.warningText,
      labelPlacement: widget.labelPlacement,
      requiredSemanticLabel: widget.requiredSemanticLabel,
      enabled: _enabled,
      readOnly: widget.readOnly,
      showClearButton: false,
      width: widget.width,
      isFullWidth: widget.isFullWidth,
      padding: widget.padding,
      semanticLabel: widget.semanticLabel,
      autovalidateMode: widget.autovalidateMode,
      validator:
          validator == null ? null : (text) => validator(int.tryParse(text!)),
      onSaved: onSaved == null
          ? null
          : (text) => onSaved(int.tryParse(text ?? '') ?? _clamp(widget.value)),
      onChanged: _handleChanged,
      onSubmitted: (_) => _normalize(),
      onFocusChanged: _handleFocusChanged,
      prefixIcon: _button(
        direction: -1,
        enabled: _canDecrement,
        icon: widget.decrementIcon ?? const Icon(Icons.remove),
        label: widget.decrementSemanticLabel,
        size: buttonSize,
      ),
      suffixIcon: _button(
        direction: 1,
        enabled: _canIncrement,
        icon: widget.incrementIcon ?? const Icon(Icons.add),
        label: widget.incrementSemanticLabel,
        size: buttonSize,
      ),
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _step(1),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _step(-1),
      },
      child: Semantics(
        container: true,
        liveRegion: _announce,
        value: _announce ? '$_current' : null,
        child: field,
      ),
    );
  }
}
