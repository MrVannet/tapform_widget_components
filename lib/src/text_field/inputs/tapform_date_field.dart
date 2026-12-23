import 'package:flutter/material.dart';

import '../core/field_chrome.dart';
import '../core/field_frame.dart';
import '../tapform_text_field_motion.dart';
import '../tapform_text_field_style.dart';
import '../tapform_text_field_types.dart';
import 'field_menu.dart';

/// A date field that opens the Material date picker, with optional typed
/// input.
///
/// It takes part in [Form] validation, saving and resetting, and shares
/// the variants, sizes, shapes, states and theme of `TapformTextField`.
///
/// ```dart
/// TapformDateField(
///   label: 'Date of birth',
///   lastDate: DateTime.now(),
///   isRequired: true,
///   onChanged: (date) => setState(() => birthday = date),
/// )
/// ```
///
/// The value is a date without a time of day ([DateUtils.dateOnly]). By
/// default the field is read-only and shows the value with
/// [MaterialLocalizations.formatShortDate] (such as "Mar 15, 2024");
/// tapping it, or pressing Enter
/// or Space while it has focus, opens the picker. With [allowManualInput]
/// the surface is a text field: the text is parsed with [parser] (by
/// default [MaterialLocalizations.parseCompactDate]) when it is submitted
/// or loses focus, and shown with [formatter] (by default
/// [MaterialLocalizations.formatCompactDate]) so that it can be parsed
/// back.
///
/// **Ownership.** A [focusNode] passed in belongs to the caller and is never
/// disposed. Otherwise the field creates its own and disposes it.
class TapformDateField extends StatefulWidget {
  /// Creates a date field.
  const TapformDateField({
    super.key,
    this.initialValue,
    this.onChanged,
    this.firstDate,
    this.lastDate,
    this.initialPickerDate,
    this.formatter,
    this.parser,
    this.allowManualInput = false,
    this.clearable = true,
    this.selectableDayPredicate,
    this.pickerEntryMode = DatePickerEntryMode.calendar,
    this.pickerHelpText,
    this.pickerSemanticLabel = 'Choose date',
    this.clearSemanticLabel = 'Clear',
    this.invalidDateMessage = 'Enter a valid date',
    this.outOfRangeMessage = 'Date is out of range',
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

  /// The initial date, restored by [FormState.reset].
  final DateTime? initialValue;

  /// Called when the user picks, types or clears a date, and after a reset.
  final ValueChanged<DateTime?>? onChanged;

  /// The earliest selectable date; defaults to 1 January 1900.
  final DateTime? firstDate;

  /// The latest selectable date; defaults to 31 December 2100.
  final DateTime? lastDate;

  /// The date the picker opens on when there is no value; defaults to
  /// today, clamped to [firstDate] and [lastDate].
  final DateTime? initialPickerDate;

  /// Formats the value for display.
  ///
  /// With [allowManualInput], also give a [parser] that reads the same
  /// format, so that users can edit the shown text. The field's own
  /// formatted text is never parsed again.
  final String Function(DateTime date)? formatter;

  /// Parses typed text when [allowManualInput] is true; returns `null` for
  /// text that is not a date.
  final DateTime? Function(String text)? parser;

  /// Whether the date can also be typed.
  final bool allowManualInput;

  /// Whether a clear button shows while there is a value.
  final bool clearable;

  /// Which days can be picked.
  final SelectableDayPredicate? selectableDayPredicate;

  /// The initial mode of the picker.
  final DatePickerEntryMode pickerEntryMode;

  /// The title of the picker.
  final String? pickerHelpText;

  /// Accessible name and tooltip of the calendar button.
  final String pickerSemanticLabel;

  /// Accessible name and tooltip of the clear button.
  final String clearSemanticLabel;

  /// Shown when typed text is not a date.
  final String invalidDateMessage;

  /// Shown when the date is before [firstDate] or after [lastDate].
  final String outOfRangeMessage;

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

  /// Whether a date is required; shows a marker after the label.
  final bool isRequired;

  /// The error when [isRequired] and there is no date.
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

  /// Validates the date (after [isRequired] and the range check).
  final FormFieldValidator<DateTime>? validator;

  /// Called by [FormState.save].
  final FormFieldSetter<DateTime>? onSaved;

  @override
  State<TapformDateField> createState() => _TapformDateFieldState();
}

class _TapformDateFieldState extends State<TapformDateField>
    with FieldFocusMixin<TapformDateField> {
  final GlobalKey<InputFormFieldState<DateTime>> _fieldKey = GlobalKey();
  TextEditingController? _text;
  String? _manualError;
  bool _pickerOpen = false;

  @override
  FocusNode? focusNodeOf(TapformDateField widget) => widget.focusNode;

  @override
  String get focusDebugLabel => 'TapformDateField';

  DateTime get _first => widget.firstDate ?? DateTime(1900);

  DateTime get _last => widget.lastDate ?? DateTime(2100, 12, 31);

  DateTime? get _value => _fieldKey.currentState?.value ?? widget.initialValue;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTextController();
  }

  @override
  void didUpdateWidget(TapformDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTextController();
  }

  void _syncTextController() {
    if (widget.allowManualInput) {
      _text ??= TextEditingController(text: _display(_value));
    } else if (_text != null) {
      _text!.dispose();
      _text = null;
      _manualError = null;
    }
  }

  @override
  void dispose() {
    _text?.dispose();
    super.dispose();
  }

  bool _outOfRange(DateTime date) {
    final day = DateUtils.dateOnly(date);
    return day.isBefore(DateUtils.dateOnly(_first)) ||
        day.isAfter(DateUtils.dateOnly(_last));
  }

  String _display(DateTime? date) {
    if (date == null) return '';
    final custom = widget.formatter;
    if (custom != null) return custom(date);
    final localizations = MaterialLocalizations.of(context);
    return widget.allowManualInput
        ? localizations.formatCompactDate(date)
        : localizations.formatShortDate(date);
  }

  String? _validate(DateTime? value) {
    if (_manualError != null) return _manualError;
    if (value == null && widget.isRequired) return widget.requiredMessage;
    if (value != null && _outOfRange(value)) return widget.outOfRangeMessage;
    return widget.validator?.call(value);
  }

  void _setValue(DateTime? value) {
    final field = _fieldKey.currentState;
    if (field == null || field.value == value) return;
    field.didChange(value);
    widget.onChanged?.call(value);
  }

  @override
  void handleFocusChanged(bool focused) {
    if (!focused && widget.allowManualInput && !_pickerOpen) _commitText();
  }

  void _commitText() {
    final controller = _text;
    if (controller == null) return;
    final text = controller.text.trim();
    // Text the field wrote itself for the current date is not parsed again:
    // a custom formatter's output may not be readable by the parser.
    final current = _value;
    if (current != null && text == _display(current).trim()) {
      if (_manualError != null) setState(() => _manualError = null);
      return;
    }
    String? error;
    DateTime? date;
    if (text.isNotEmpty) {
      final parser = widget.parser;
      final parsed = parser != null
          ? parser(text)
          : MaterialLocalizations.of(context).parseCompactDate(text);
      if (parsed == null) {
        error = widget.invalidDateMessage;
      } else if (_outOfRange(parsed)) {
        error = widget.outOfRangeMessage;
      } else {
        date = DateUtils.dateOnly(parsed);
      }
    }
    if (error != _manualError) setState(() => _manualError = error);
    _setValue(date);
    if (date != null) {
      final display = _display(date);
      if (controller.text != display) controller.text = display;
    }
  }

  Future<void> _openPicker() async {
    if (_pickerOpen || !widget.enabled) return;
    if (widget.allowManualInput) _commitText();
    var initial = _fieldKey.currentState?.value ??
        widget.initialPickerDate ??
        DateUtils.dateOnly(DateTime.now());
    if (initial.isBefore(_first)) initial = _first;
    if (initial.isAfter(_last)) initial = _last;
    final predicate = widget.selectableDayPredicate;
    _pickerOpen = true;
    final DateTime? result;
    try {
      result = await showDatePicker(
        context: context,
        initialDate: predicate == null || predicate(initial) ? initial : null,
        firstDate: _first,
        lastDate: _last,
        selectableDayPredicate: predicate,
        initialEntryMode: widget.pickerEntryMode,
        helpText: widget.pickerHelpText,
      );
    } finally {
      _pickerOpen = false;
    }
    if (!mounted) return;
    focusNode.requestFocus();
    if (result == null) return;
    final date = DateUtils.dateOnly(result);
    if (_manualError != null) setState(() => _manualError = null);
    _setValue(date);
    _text?.text = _display(date);
  }

  void _clear() {
    if (_manualError != null) setState(() => _manualError = null);
    _text?.clear();
    _setValue(null);
  }

  void _handleAfterReset(DateTime? value) {
    setState(() => _manualError = null);
    _text?.text = _display(value);
    widget.onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    return InputFormField<DateTime>(
      key: _fieldKey,
      initialValue: widget.initialValue,
      validator: _validate,
      onSaved: widget.onSaved,
      enabled: widget.enabled,
      autovalidateMode: widget.autovalidateMode,
      forceErrorText: widget.errorText,
      onValidated: shakeIfInvalid,
      onAfterReset: _handleAfterReset,
      builder: _buildField,
    );
  }

  Widget _buildField(FormFieldState<DateTime> field) {
    final value = field.value;
    final manual = widget.allowManualInput;
    final controller = _text;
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
      filled: value != null || (controller?.text.isNotEmpty ?? false),
      errorText: _manualError ?? field.errorText,
      warningText: widget.warningText,
      successText: widget.successText,
      helperText: widget.helperText,
    );
    motion = frame.motion;
    final style = frame.style;
    final hasContent = value != null || (controller?.text.isNotEmpty ?? false);
    final suffix = <Widget>[
      if (widget.clearable && hasContent && widget.enabled)
        fieldIconButton(
          style: style,
          icon: const Icon(Icons.clear),
          tooltip: widget.clearSemanticLabel,
          onPressed: _clear,
        ),
      fieldIconButton(
        style: style,
        icon: const Icon(Icons.calendar_today_outlined),
        tooltip: widget.pickerSemanticLabel,
        onPressed: widget.enabled ? _openPicker : null,
      ),
      if (widget.suffixIcon != null) frame.sizedIcon(widget.suffixIcon)!,
    ];
    final decoration = frame.decoration(
      label: widget.label,
      isRequired: widget.isRequired,
      requiredSemanticLabel: widget.requiredSemanticLabel,
      hintText: widget.hintText ??
          (manual ? MaterialLocalizations.of(context).dateHelpText : null),
      floatingLabelBehavior: widget.floatingLabelBehavior,
      prefixIcon: widget.prefixIcon,
      suffixIcon: fieldAffixRow(suffix),
    );

    Widget input;
    if (manual && controller != null) {
      input = TextField(
        controller: controller,
        focusNode: focusNode,
        decoration: decoration,
        style: style.textStyle,
        cursorColor: style.cursorColor,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        keyboardType: TextInputType.datetime,
        textInputAction: TextInputAction.done,
        textAlignVertical: TextAlignVertical.center,
        onChanged: (_) => setState(() => _manualError = null),
        onSubmitted: (_) => _commitText(),
      );
      if (widget.semanticLabel != null) {
        input = Semantics(label: widget.semanticLabel, child: input);
      }
    } else {
      input = FieldButtonSurface(
        focusNode: focusNode,
        autofocus: widget.autofocus,
        decoration: decoration,
        style: style,
        enabled: widget.enabled,
        isEmpty: value == null,
        focused: focused,
        hovered: hovered,
        text: _display(value),
        semanticLabel: widget.semanticLabel ?? widget.label,
        onActivate: _openPicker,
      );
    }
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
