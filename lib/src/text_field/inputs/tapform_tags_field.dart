import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/field_frame.dart';
import '../core/field_style_resolver.dart';
import '../tapform_text_field_motion.dart';
import '../tapform_text_field_style.dart';
import '../tapform_text_field_types.dart';
import 'field_menu.dart';

/// Builds a tag of a [TapformTagsField]; call `onDeleted` to remove it.
typedef TapformTagChipBuilder<T> = Widget Function(
  BuildContext context,
  T tag,
  VoidCallback onDeleted,
);

/// A field that collects tags (chips) from typed text, with optional
/// suggestions.
///
/// It takes part in [Form] validation, saving and resetting, and shares
/// the variants, sizes, shapes, states and theme of `TapformTextField`.
///
/// ```dart
/// TapformTagsField<String>(
///   label: 'Skills',
///   maxTags: 5,
///   suggestions: const ['Dart', 'Flutter', 'Firebase'],
///   onChanged: (tags) => setState(() => skills = tags),
/// )
/// ```
///
/// **Adding tags.** Typing a [separators] character (by default a comma or
/// a new line), submitting, or choosing a suggestion adds the trimmed text
/// as a tag; empty text is ignored. For tags that are not strings,
/// [tagFromText] converts the text (returning `null` rejects it). Unless
/// [allowDuplicates], a tag equal (`==`) to an existing one is ignored and
/// [onDuplicate] is called. When [maxTags] is reached the text input
/// becomes read-only and [maxTagsReachedText] is shown as a warning.
///
/// **Removing tags.** Each chip has a delete button. Backspace in the empty
/// text input (with a hardware keyboard) removes the last tag; Backspace or
/// Delete on a focused chip removes that chip.
///
/// **Suggestions.** Matching [suggestions] (by label, ignoring case) that
/// are not added yet show in a menu under the field while typing. Arrow
/// Down and Arrow Up highlight one, Enter adds the highlighted one and
/// Escape closes the menu.
///
/// **Ownership.** A [focusNode] passed in (the focus node of the text
/// input) belongs to the caller and is never disposed. Otherwise the field
/// creates its own and disposes it. The text controller is always owned by
/// the field.
class TapformTagsField<T> extends StatefulWidget {
  /// Creates a tags field.
  const TapformTagsField({
    super.key,
    this.initialValue = const [],
    this.onChanged,
    this.tagFromText,
    this.tagLabel,
    this.chipBuilder,
    this.maxTags,
    this.allowDuplicates = false,
    this.onDuplicate,
    this.separators = const [',', '\n'],
    this.commitOnFocusLost = true,
    this.suggestions = const [],
    this.maxMenuHeight = 240,
    this.removeTagSemanticLabel = 'Remove',
    this.maxTagsReachedText = 'Maximum number of tags reached',
    this.textCapitalization = TextCapitalization.none,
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
  }) : assert(maxTags == null || maxTags > 0, 'maxTags must be positive.');

  /// The initial tags, restored by [FormState.reset].
  final List<T> initialValue;

  /// Called when a tag is added or removed, and after a reset.
  final ValueChanged<List<T>>? onChanged;

  /// Converts typed text (trimmed, never empty) to a tag, or returns `null`
  /// to reject it. Required unless `T` is a supertype of [String].
  final T? Function(String text)? tagFromText;

  /// The text of a tag; defaults to `toString()`.
  final String Function(T tag)? tagLabel;

  /// Builds a tag instead of the default [InputChip].
  final TapformTagChipBuilder<T>? chipBuilder;

  /// The maximum number of tags.
  final int? maxTags;

  /// Whether equal tags can be added more than once.
  final bool allowDuplicates;

  /// Called when a tag is ignored because it is already there.
  final ValueChanged<T>? onDuplicate;

  /// Strings that end a tag while typing or pasting.
  final List<String> separators;

  /// Whether text left in the input becomes a tag when the field loses
  /// focus.
  final bool commitOnFocusLost;

  /// Tags suggested while typing.
  final List<T> suggestions;

  /// The maximum height of the suggestions menu.
  final double maxMenuHeight;

  /// The tooltip and accessible name prefix of a chip's delete button,
  /// followed by the tag's label.
  final String removeTagSemanticLabel;

  /// The warning shown when [maxTags] is reached (unless [warningText] is
  /// set).
  final String maxTagsReachedText;

  /// The capitalization of the text input.
  final TextCapitalization textCapitalization;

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

  /// Text shown while there are no tags and no text.
  final String? hintText;

  /// Helper text under the field.
  final String? helperText;

  /// An error shown regardless of validation.
  final String? errorText;

  /// A success message under the field.
  final String? successText;

  /// A warning under the field.
  final String? warningText;

  /// An icon before the tags.
  final Widget? prefixIcon;

  /// An icon after the tags.
  final Widget? suffixIcon;

  /// Where the label goes.
  final TapformLabelPlacement? labelPlacement;

  /// Whether the label floats.
  final FloatingLabelBehavior? floatingLabelBehavior;

  /// Whether at least one tag is required; shows a marker after the label.
  final bool isRequired;

  /// The error when [isRequired] and there are no tags.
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

  /// Validates the tags (after [isRequired]).
  final FormFieldValidator<List<T>>? validator;

  /// Called by [FormState.save] with the tags.
  final FormFieldSetter<List<T>>? onSaved;

  @override
  State<TapformTagsField<T>> createState() => _TapformTagsFieldState<T>();
}

class _TapformTagsFieldState<T> extends State<TapformTagsField<T>>
    with FieldFocusMixin<TapformTagsField<T>> {
  final GlobalKey<InputFormFieldState<List<T>>> _fieldKey = GlobalKey();
  final OverlayPortalController _menu = OverlayPortalController();

  // Keeps the menu's overlay portal (which the controller is attached to)
  // when the chrome around the surface changes, such as between variants.
  final GlobalKey _anchorKey = GlobalKey();
  final TextEditingController _text = TextEditingController();
  int _highlight = -1;
  bool _dismissed = false;

  @override
  FocusNode? focusNodeOf(TapformTagsField<T> widget) => widget.focusNode;

  @override
  String get focusDebugLabel => 'TapformTagsField';

  @override
  void initState() {
    super.initState();
    assert(
      widget.tagFromText != null || '' is T,
      'TapformTagsField<$T> needs tagFromText to convert text to tags.',
    );
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  List<T> get _tags => _fieldKey.currentState?.value ?? widget.initialValue;

  bool _isFull(List<T> tags) =>
      widget.maxTags != null && tags.length >= widget.maxTags!;

  String _label(T tag) => widget.tagLabel?.call(tag) ?? tag.toString();

  List<T> _matches(List<T> tags) {
    final query = _text.text.trim().toLowerCase();
    if (query.isEmpty || widget.suggestions.isEmpty) return const [];
    return [
      for (final suggestion in widget.suggestions)
        if (!tags.contains(suggestion) &&
            _label(suggestion).toLowerCase().contains(query))
          suggestion,
    ];
  }

  bool get _menuVisible {
    final tags = _tags;
    return focused &&
        !_dismissed &&
        widget.enabled &&
        !_isFull(tags) &&
        _matches(tags).isNotEmpty;
  }

  @override
  void handleFocusChanged(bool focused) {
    if (focused) {
      _menu.show();
      return;
    }
    _menu.hide();
    _dismissed = false;
    _highlight = -1;
    if (widget.commitOnFocusLost && _text.text.trim().isNotEmpty) {
      if (_addText(_text.text)) _text.clear();
    }
  }

  /// Adds [tag]; returns whether the input was consumed (added, or ignored
  /// as a duplicate).
  bool _addTag(T tag) {
    final field = _fieldKey.currentState;
    if (field == null) return false;
    final tags = field.value ?? const [];
    if (_isFull(tags)) return false;
    if (!widget.allowDuplicates && tags.contains(tag)) {
      widget.onDuplicate?.call(tag);
      return true;
    }
    final next = List<T>.unmodifiable([...tags, tag]);
    field.didChange(next);
    widget.onChanged?.call(next);
    return true;
  }

  bool _addText(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return false;
    final convert = widget.tagFromText;
    final T? tag = convert != null ? convert(text) : text as T;
    if (tag == null) return false;
    return _addTag(tag);
  }

  void _remove(int index) {
    final field = _fieldKey.currentState;
    if (field == null || !widget.enabled) return;
    final tags = field.value ?? const [];
    if (index < 0 || index >= tags.length) return;
    final next = List<T>.unmodifiable(List<T>.of(tags)..removeAt(index));
    field.didChange(next);
    widget.onChanged?.call(next);
  }

  void _handleText(String text) {
    final separators = [
      for (final separator in widget.separators)
        if (separator.isNotEmpty) RegExp.escape(separator),
    ];
    if (separators.isNotEmpty) {
      final pattern = RegExp(separators.join('|'));
      if (pattern.hasMatch(text)) {
        final parts = text.split(pattern);
        final rest = parts.removeLast();
        for (final part in parts) {
          _addText(part);
        }
        _text.value = TextEditingValue(
          text: rest,
          selection: TextSelection.collapsed(offset: rest.length),
        );
      }
    }
    setState(() {
      _dismissed = false;
      _highlight = -1;
    });
  }

  void _commit() {
    final matches = _matches(_tags);
    final consumed =
        _menuVisible && _highlight >= 0 && _highlight < matches.length
            ? _addTag(matches[_highlight])
            : _addText(_text.text);
    if (consumed) _text.clear();
    setState(() => _highlight = -1);
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (!widget.enabled) return KeyEventResult.ignored;
    final tags = _tags;
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _text.text.isEmpty &&
        tags.isNotEmpty) {
      _remove(tags.length - 1);
      return KeyEventResult.handled;
    }
    if (!_menuVisible) return KeyEventResult.ignored;
    final key = menuKeyOf(event, homeEnd: false);
    final matches = _matches(tags);
    switch (key) {
      case null:
        return KeyEventResult.ignored;
      case MenuKey.close:
        setState(() => _dismissed = true);
      case MenuKey.select:
        if (_highlight < 0) return KeyEventResult.ignored;
        _commit();
      default:
        setState(() {
          _highlight =
              moveHighlight(_highlight, key, matches.length, (_) => true);
        });
    }
    return KeyEventResult.handled;
  }

  KeyEventResult _handleChipKey(int index, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key != LogicalKeyboardKey.backspace &&
        key != LogicalKeyboardKey.delete) {
      return KeyEventResult.ignored;
    }
    _remove(index);
    focusNode.requestFocus();
    return KeyEventResult.handled;
  }

  String? _validate(List<T>? value) {
    final tags = value ?? const [];
    if (widget.isRequired && tags.isEmpty) return widget.requiredMessage;
    return widget.validator?.call(tags);
  }

  void _handleAfterReset(List<T>? value) {
    _text.clear();
    setState(() => _highlight = -1);
    widget.onChanged?.call(value ?? const []);
  }

  @override
  Widget build(BuildContext context) {
    return InputFormField<List<T>>(
      key: _fieldKey,
      initialValue: List<T>.unmodifiable(widget.initialValue),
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

  Widget _buildField(FormFieldState<List<T>> field) {
    final tags = field.value ?? const [];
    final full = _isFull(tags);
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
      filled: tags.isNotEmpty || _text.text.isNotEmpty,
      errorText: field.errorText,
      warningText: widget.warningText ??
          (full && widget.maxTags != null ? widget.maxTagsReachedText : null),
      successText: widget.successText,
      helperText: widget.helperText,
    );
    motion = frame.motion;
    final style = frame.style;
    final chipLabelStyle = style.textStyle.copyWith(
      fontSize: (style.textStyle.fontSize ?? 14) * 0.9,
    );

    final chips = <Widget>[
      for (var i = 0; i < tags.length; i++)
        widget.chipBuilder?.call(context, tags[i], () => _remove(i)) ??
            Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onKeyEvent: (node, event) => _handleChipKey(i, event),
              child: InputChip(
                label: Text(_label(tags[i])),
                labelStyle: chipLabelStyle,
                isEnabled: widget.enabled,
                onPressed: widget.enabled ? focusNode.requestFocus : null,
                onDeleted: widget.enabled ? () => _remove(i) : null,
                deleteButtonTooltipMessage:
                    '${widget.removeTagSemanticLabel} ${_label(tags[i])}',
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
            ),
    ];

    final inline = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 64),
      child: IntrinsicWidth(
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _handleKey,
          child: TextField(
            controller: _text,
            focusNode: focusNode,
            decoration: const InputDecoration.collapsed(hintText: null),
            style: style.textStyle,
            cursorColor: style.cursorColor,
            enabled: widget.enabled,
            readOnly: full,
            autofocus: widget.autofocus,
            maxLines: null,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.done,
            textCapitalization: widget.textCapitalization,
            onChanged: _handleText,
            onSubmitted: (_) => _commit(),
            onEditingComplete: () {},
          ),
        ),
      ),
    );

    Widget surface = InputDecorator(
      decoration: frame.decoration(
        label: widget.label,
        isRequired: widget.isRequired,
        requiredSemanticLabel: widget.requiredSemanticLabel,
        hintText: widget.hintText,
        floatingLabelBehavior: widget.floatingLabelBehavior,
        prefixIcon: widget.prefixIcon,
        suffixIcon: frame.sizedIcon(widget.suffixIcon),
      ),
      isEmpty: tags.isEmpty && _text.text.isEmpty,
      isFocused: focused,
      isHovering: hovered,
      textAlignVertical: TextAlignVertical.center,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: tags.isEmpty ? 0 : 2),
        child: Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [...chips, inline],
        ),
      ),
    );
    surface = GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: widget.enabled ? focusNode.requestFocus : null,
      child: MouseRegion(
        cursor: widget.enabled ? SystemMouseCursors.text : MouseCursor.defer,
        child: surface,
      ),
    );
    // The inline text field has a collapsed decoration, so it is named
    // here, from the label unless a semantic label is given.
    final semanticLabel = widget.semanticLabel ?? widget.label;
    if (semanticLabel != null) {
      surface = Semantics(
        container: true,
        label: semanticLabel,
        child: surface,
      );
    }
    final input = FieldMenuAnchor(
      key: _anchorKey,
      controller: _menu,
      groupId: EditableText,
      maxHeight: widget.maxMenuHeight,
      onTapOutside: () {
        if (_menuVisible) setState(() => _dismissed = true);
      },
      menuBuilder: (context, maxHeight) =>
          _buildMenu(context, maxHeight, style, tags),
      child: surface,
    );
    return frame.chrome(
      input: input,
      label: widget.label,
      isRequired: widget.isRequired,
      requiredSemanticLabel: widget.requiredSemanticLabel,
      shakerKey: shakerKey,
      onHoverChanged: widget.enabled ? setHovered : null,
      animateSize: true,
      width: widget.width,
      isFullWidth: widget.isFullWidth,
      padding: widget.padding,
    );
  }

  Widget _buildMenu(
    BuildContext context,
    double maxHeight,
    ResolvedFieldStyle style,
    List<T> tags,
  ) {
    if (!_menuVisible) return const SizedBox.shrink();
    final matches = _matches(tags);
    return FieldMenuPanel(
      style: style,
      maxHeight: maxHeight,
      children: [
        for (var i = 0; i < matches.length; i++)
          FieldMenuTile(
            style: style,
            title: _label(matches[i]),
            highlighted: i == _highlight,
            onTap: () {
              if (_addTag(matches[i])) _text.clear();
              setState(() => _highlight = -1);
              focusNode.requestFocus();
            },
          ),
      ],
    );
  }
}
