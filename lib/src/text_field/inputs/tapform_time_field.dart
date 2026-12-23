import 'package:flutter/material.dart';

import '../core/field_chrome.dart';
import '../core/field_frame.dart';
import '../tapform_text_field_motion.dart';
import '../tapform_text_field_style.dart';
import '../tapform_text_field_types.dart';
import 'field_menu.dart';

/// A time-of-day field that opens the Material time picker.
///
/// It takes part in [Form] validation, saving and resetting, and shares
/// the variants, sizes, shapes, states and theme of `TapformTextField`.
///
/// ```dart
/// TapformTimeField(
///   label: 'Pickup time',
///   use24HourFormat: true,
///   onChanged: (time) => setState(() => pickup = time),
/// )
/// ```
///
/// The value is shown with [MaterialLocalizations.formatTimeOfDay] in the
/// 12- or 24-hour format given by [use24HourFormat] (by default the
/// platform setting, [MediaQueryData.alwaysUse24HourFormat]), which the
/// picker also uses. Tapping the field, or pressing Enter or Space while
/// it has focus, opens the picker.
///
/// **Ownership.** A [focusNode] passed in belongs to the caller and is never
/// disposed. Otherwise the field creates its own and disposes it.
class TapformTimeField extends StatefulWidget {
  /// Creates a time field.
  const TapformTimeField({
    super.key,
    this.initialValue,
    this.onChanged,
    this.use24HourFormat,
    this.formatter,
    this.initialPickerTime,
    this.clearable = true,
    this.pickerEntryMode = TimePickerEntryMode.dial,
    this.pickerHelpText,
    this.pickerSemanticLabel = 'Choose time',
    this.clearSemanticLabel = 'Clear',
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
    this.prefixIcon,
    this.suffixIcon,
    this.labelPlacement,
    this.floatingLabelBehavior,
    this.isRequired = false,
    this.requiredMessage = 'This field is required',
    this.requiredSemanticLabel = 'required',
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
    this.width,
    this.isFullWidth = true,
    this.padding,
    this.semanticLabel,
    this.autovalidateMode,
    this.validator,
    this.onSaved,
  });

  /// The initial time, restored by [FormState.reset].
  final TimeOfDay? initialValue;

  /// Called when the user picks or clears a time, and after a reset.
  final ValueChanged<TimeOfDay?>? onChanged;

  /// Whether the value and the picker use the 24-hour format; `null` for
  /// the platform setting.
  final bool? use24HourFormat;

  /// Formats the value for display.
  final String Function(TimeOfDay time)? formatter;

  /// The time the picker opens on when there is no value; defaults to now.
  final TimeOfDay? initialPickerTime;

  /// Whether a clear button shows while there is a value.
  final bool clearable;

  /// The initial mode of the picker.
  final TimePickerEntryMode pickerEntryMode;

  /// The title of the picker.
  final String? pickerHelpText;

  /// Accessible name and tooltip of the clock button.
  final String pickerSemanticLabel;

  /// Accessible name and tooltip of the clear button.
  final String clearSemanticLabel;

  /// The visual style; defaults to the theme's.
  final TapformTextFieldVariant? variant;

  /// The size; defaults to the theme's.
  final TapformTextFieldSize? size;

  /// The corner shape; defaults to the variant's.
  final TapformTextFieldShape? shape;

  /// Style overrides, over the theme.
  final TapformTextFieldStyle? style;

  /// Motion overrides, over the theme.
  final TapformTextFieldMotion? motion;

  /// The label.
  final String? label;

  /// Text shown while there is no value.
  final String? hintText;

  /// Helper text under the field.
  final String? helperText;

  /// An error shown regardless of validation.
  final String? errorText;

  /// A success message under the field.
  final String? successText;

  /// A warning under the field.
  final String? warningText;

  /// An icon before the value.
  final Widget? prefixIcon;

  /// An icon after the buttons.
  final Widget? suffixIcon;

  /// Where the label goes.
  final TapformLabelPlacement? labelPlacement;

  /// Whether the label floats.
  final FloatingLabelBehavior? floatingLabelBehavior;

  /// Whether a time is required; shows a marker after the label.
  final bool isRequired;

  /// The error when [isRequired] and there is no time.
  final String requiredMessage;

  /// How screen readers announce the required marker.
  final String requiredSemanticLabel;

  /// Whether the field reacts to input.
  final bool enabled;

  /// The focus node; see the class documentation for ownership.
  final FocusNode? focusNode;

  /// Whether the field takes focus when first built.
  final bool autofocus;

  /// A fixed width.
  final double? width;

  /// Whether the field fills the available width.
  final bool isFullWidth;

  /// Padding around the field.
  final EdgeInsetsGeometry? padding;

  /// The accessible name; defaults to [label].
  final String? semanticLabel;

  /// When the field validates itself.
  final AutovalidateMode? autovalidateMode;

  /// Validates the time (after [isRequired]).
  final FormFieldValidator<TimeOfDay>? validator;

  /// Called by [FormState.save].
  final FormFieldSetter<TimeOfDay>? onSaved;

  @override
  State<TapformTimeField> createState() => _TapformTimeFieldState();
}

class _TapformTimeFieldState extends State<TapformTimeField>
    with FieldFocusMixin<TapformTimeField> {
  final GlobalKey<InputFormFieldState<TimeOfDay>> _fieldKey = GlobalKey();
  bool _pickerOpen = false;

  @override
  FocusNode? focusNodeOf(TapformTimeField widget) => widget.focusNode;

  @override
  String get focusDebugLabel => 'TapformTimeField';

  bool get _use24 =>
      widget.use24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);

  String _display(TimeOfDay? time) {
    if (time == null) return '';
    final custom = widget.formatter;
    if (custom != null) return custom(time);
    return MaterialLocalizations.of(context)
        .formatTimeOfDay(time, alwaysUse24HourFormat: _use24);
  }

  String? _validate(TimeOfDay? value) {
    if (value == null && widget.isRequired) return widget.requiredMessage;
    return widget.validator?.call(value);
  }

  void _setValue(TimeOfDay? value) {
    final field = _fieldKey.currentState;
    if (field == null || field.value == value) return;
    field.didChange(value);
    widget.onChanged?.call(value);
  }

  Future<void> _openPicker() async {
    if (_pickerOpen || !widget.enabled) return;
    final use24 = _use24;
    _pickerOpen = true;
    final TimeOfDay? result;
    try {
      result = await showTimePicker(
        context: context,
        initialTime: _fieldKey.currentState?.value ??
            widget.initialPickerTime ??
            TimeOfDay.now(),
        initialEntryMode: widget.pickerEntryMode,
        helpText: widget.pickerHelpText,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: use24),
          child: child!,
        ),
      );
    } finally {
      _pickerOpen = false;
    }
    if (!mounted) return;
    focusNode.requestFocus();
    if (result != null) _setValue(result);
  }

  @override
  Widget build(BuildContext context) {
    return InputFormField<TimeOfDay>(
      key: _fieldKey,
      initialValue: widget.initialValue,
      validator: _validate,
      onSaved: widget.onSaved,
      enabled: widget.enabled,
      autovalidateMode: widget.autovalidateMode,
      forceErrorText: widget.errorText,
      onValidated: shakeIfInvalid,
      onAfterReset: (value) => widget.onChanged?.call(value),
      builder: _buildField,
    );
  }

  Widget _buildField(FormFieldState<TimeOfDay> field) {
    final value = field.value;
    final frame = FieldFrame.resolve(
      context,
      variant: widget.variant,
      size: widget.size,
      shape: widget.shape,
      style: widget.style,
      motion: widget.motion,
      labelPlacement: widget.labelPlacement,
      enabled: widget.enabled,
      focused: focused,
      hovered: hovered,
      filled: value != null,
      errorText: field.errorText,
      warningText: widget.warningText,
      successText: widget.successText,
      helperText: widget.helperText,
    );
    motion = frame.motion;
    final style = frame.style;
    final suffix = <Widget>[
      if (widget.clearable && value != null && widget.enabled)
        fieldIconButton(
          style: style,
          icon: const Icon(Icons.clear),
          tooltip: widget.clearSemanticLabel,
          onPressed: () => _setValue(null),
        ),
      fieldIconButton(
        style: style,
        icon: const Icon(Icons.schedule),
        tooltip: widget.pickerSemanticLabel,
        onPressed: widget.enabled ? _openPicker : null,
      ),
      if (widget.suffixIcon != null) frame.sizedIcon(widget.suffixIcon)!,
    ];
    final input = FieldButtonSurface(
      focusNode: focusNode,
      autofocus: widget.autofocus,
      decoration: frame.decoration(
        label: widget.label,
        isRequired: widget.isRequired,
        requiredSemanticLabel: widget.requiredSemanticLabel,
        hintText: widget.hintText,
        floatingLabelBehavior: widget.floatingLabelBehavior,
        prefixIcon: widget.prefixIcon,
        suffixIcon: fieldAffixRow(suffix),
      ),
      style: style,
      enabled: widget.enabled,
      isEmpty: value == null,
      focused: focused,
      hovered: hovered,
      text: _display(value),
      semanticLabel: widget.semanticLabel ?? widget.label,
      onActivate: _openPicker,
    );
    return frame.chrome(
      input: input,
      label: widget.label,
      isRequired: widget.isRequired,
      requiredSemanticLabel: widget.requiredSemanticLabel,
      shakerKey: shakerKey,
      onHoverChanged: widget.enabled ? setHovered : null,
      width: widget.width,
      isFullWidth: widget.isFullWidth,
      padding: widget.padding,
    );
  }
}
