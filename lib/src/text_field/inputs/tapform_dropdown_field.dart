import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/field_chrome.dart';
import '../core/field_frame.dart';
import '../core/field_style_resolver.dart';
import '../tapform_text_field_motion.dart';
import '../tapform_text_field_style.dart';
import '../tapform_text_field_types.dart';
import 'field_menu.dart';

/// An option of a [TapformDropdownField].
@immutable
class TapformDropdownItem<T> {
  /// Creates an option.
  const TapformDropdownItem({
    required this.value,
    required this.label,
    this.enabled = true,
    this.leading,
    this.subtitle,
  });

  /// The value selected by this option. Options are matched by `==`.
  final T value;

  /// The text of the option, shown in the menu and in the field, and used
  /// by the search.
  final String label;

  /// Whether the option can be selected. Disabled options are shown dimmed
  /// and announced as disabled.
  final bool enabled;

  /// A widget before the label in the menu, such as an icon.
  final Widget? leading;

  /// Text under the label in the menu.
  final String? subtitle;

  @override
  bool operator ==(Object other) =>
      other is TapformDropdownItem<T> &&
      other.value == value &&
      other.label == label &&
      other.enabled == enabled &&
      other.leading == leading &&
      other.subtitle == subtitle;

  @override
  int get hashCode => Object.hash(value, label, enabled, leading, subtitle);
}

/// Builds an option of a [TapformDropdownField] menu.
typedef TapformDropdownItemBuilder<T> = Widget Function(
  BuildContext context,
  TapformDropdownItem<T> item,
  bool selected,
);

/// A dropdown field with a single or multiple selection, an optional search
/// box, and loading and empty states.
///
/// It takes part in [Form] validation, saving and resetting, and shares
/// the variants, sizes, shapes, states and theme of `TapformTextField`.
///
/// ```dart
/// TapformDropdownField<String>(
///   label: 'Province',
///   searchable: true,
///   items: const [
///     TapformDropdownItem(value: 'pp', label: 'Phnom Penh'),
///     TapformDropdownItem(value: 'sr', label: 'Siem Reap'),
///   ],
///   onChanged: (value) => setState(() => province = value),
/// )
/// ```
///
/// [TapformDropdownField.multiple] selects several values; the menu stays
/// open while options are toggled.
///
/// **Keyboard.** Tap the field, or press Enter, Space or Arrow Down while it
/// has focus, to open the menu. Arrow Up and Arrow Down move the highlight
/// (skipping disabled options), Home and End jump to the first and last
/// option (except while typing in the search box), Enter selects and Escape
/// closes. A tap outside the field and the menu closes it.
///
/// **Ownership.** A [focusNode] passed in belongs to the caller and is never
/// disposed. Otherwise the field creates its own and disposes it. The
/// search box's controller and focus node are always owned by the field.
class TapformDropdownField<T> extends StatefulWidget {
  /// Creates a single-selection dropdown.
  const TapformDropdownField({
    super.key,
    required this.items,
    this.initialValue,
    this.onChanged,
    this.validator,
    this.onSaved,
    this.itemBuilder,
    this.selectionTextBuilder,
    this.searchable = false,
    this.searchHintText = 'Search',
    this.isLoading = false,
    this.loadingText = 'Loading…',
    this.emptyText = 'No options',
    this.emptyBuilder,
    this.clearable = false,
    this.clearSemanticLabel = 'Clear',
    this.maxMenuHeight = 320,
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
  })  : multiSelect = false,
        initialValues = const [],
        onSelectionChanged = null,
        multiValidator = null,
        onSelectionSaved = null;

  /// Creates a dropdown that selects several values.
  const TapformDropdownField.multiple({
    super.key,
    required this.items,
    this.initialValues = const [],
    this.onSelectionChanged,
    this.multiValidator,
    this.onSelectionSaved,
    this.itemBuilder,
    this.selectionTextBuilder,
    this.searchable = false,
    this.searchHintText = 'Search',
    this.isLoading = false,
    this.loadingText = 'Loading…',
    this.emptyText = 'No options',
    this.emptyBuilder,
    this.clearable = false,
    this.clearSemanticLabel = 'Clear',
    this.maxMenuHeight = 320,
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
  })  : multiSelect = true,
        initialValue = null,
        onChanged = null,
        validator = null,
        onSaved = null;

  /// The options.
  final List<TapformDropdownItem<T>> items;

  /// Whether several values can be selected.
  final bool multiSelect;

  /// The initially selected value (single selection), restored by
  /// [FormState.reset].
  final T? initialValue;

  /// Called when the selection changes (single selection), and after a
  /// reset.
  final ValueChanged<T?>? onChanged;

  /// Validates the selected value (single selection), after [isRequired].
  final FormFieldValidator<T>? validator;

  /// Called by [FormState.save] (single selection).
  final FormFieldSetter<T>? onSaved;

  /// The initially selected values (multiple selection), restored by
  /// [FormState.reset].
  final List<T> initialValues;

  /// Called when the selection changes (multiple selection), and after a
  /// reset.
  final ValueChanged<List<T>>? onSelectionChanged;

  /// Validates the selected values (multiple selection), after
  /// [isRequired].
  final FormFieldValidator<List<T>>? multiValidator;

  /// Called by [FormState.save] (multiple selection).
  final FormFieldSetter<List<T>>? onSelectionSaved;

  /// Builds the content of an option in the menu; by default its leading
  /// widget, label and subtitle.
  final TapformDropdownItemBuilder<T>? itemBuilder;

  /// Builds the text shown in the field for the selected options; by
  /// default their labels joined with ", ".
  final String Function(List<TapformDropdownItem<T>> selected)?
      selectionTextBuilder;

  /// Whether the menu has a search box that filters the options by label.
  final bool searchable;

  /// The hint of the search box.
  final String searchHintText;

  /// Whether the options are loading: the menu shows progress and the field
  /// a progress indicator.
  final bool isLoading;

  /// The message shown while [isLoading].
  final String loadingText;

  /// The message shown when there are no options (or none match the
  /// search).
  final String emptyText;

  /// Builds the content shown when there are no options, instead of
  /// [emptyText].
  final WidgetBuilder? emptyBuilder;

  /// Whether a clear button shows while something is selected.
  final bool clearable;

  /// Accessible name and tooltip of the clear button.
  final String clearSemanticLabel;

  /// The maximum height of the menu.
  final double maxMenuHeight;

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

  /// Text shown while nothing is selected.
  final String? hintText;

  /// Helper text under the field.
  final String? helperText;

  /// An error shown regardless of validation.
  final String? errorText;

  /// A success message under the field.
  final String? successText;

  /// A warning under the field.
  final String? warningText;

  /// An icon before the selection.
  final Widget? prefixIcon;

  /// An icon after the arrow.
  final Widget? suffixIcon;

  /// Where the label goes.
  final TapformLabelPlacement? labelPlacement;

  /// Whether the label floats.
  final FloatingLabelBehavior? floatingLabelBehavior;

  /// Whether a selection is required; shows a marker after the label.
  final bool isRequired;

  /// The error when [isRequired] and nothing is selected.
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

  @override
  State<TapformDropdownField<T>> createState() =>
      _TapformDropdownFieldState<T>();
}

class _TapformDropdownFieldState<T> extends State<TapformDropdownField<T>>
    with FieldFocusMixin<TapformDropdownField<T>> {
  final GlobalKey<InputFormFieldState<List<T>>> _fieldKey = GlobalKey();
  final OverlayPortalController _menu = OverlayPortalController();

  // Keeps the menu's overlay portal (which the controller is attached to)
  // when the chrome around the surface changes, such as between variants.
  final GlobalKey _anchorKey = GlobalKey();
  final Object _groupId = Object();
  TextEditingController? _search;
  FocusNode? _searchFocus;
  int _highlight = -1;
  bool _open = false;

  @override
  FocusNode? focusNodeOf(TapformDropdownField<T> widget) => widget.focusNode;

  @override
  String get focusDebugLabel => 'TapformDropdownField';

  List<T> get _initial => widget.multiSelect
      ? List<T>.unmodifiable(widget.initialValues)
      : List<T>.unmodifiable([
          if (widget.initialValue case final T value) value,
        ]);

  List<T> get _selected => _fieldKey.currentState?.value ?? _initial;

  List<TapformDropdownItem<T>> get _visibleItems {
    final query = _search?.text.trim().toLowerCase() ?? '';
    if (!widget.searchable || query.isEmpty) return widget.items;
    return [
      for (final item in widget.items)
        if (item.label.toLowerCase().contains(query)) item,
    ];
  }

  @override
  void didUpdateWidget(TapformDropdownField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_open && !widget.enabled) _close(refocus: false);
    final count = _visibleItems.length;
    if (_highlight >= count) _highlight = count - 1;
  }

  @override
  void dispose() {
    _search?.dispose();
    _searchFocus
      ?..removeListener(_handleSearchFocus)
      ..dispose();
    super.dispose();
  }

  @override
  void handleFocusChanged(bool focused) {
    if (!focused && !(_searchFocus?.hasFocus ?? false)) _close(refocus: false);
  }

  void _handleSearchFocus() {
    if (!(_searchFocus?.hasFocus ?? false) && !focusNode.hasFocus) {
      _close(refocus: false);
    }
  }

  int _firstHighlight() {
    final items = _visibleItems;
    final selected = _selected;
    for (var i = 0; i < items.length; i++) {
      if (items[i].enabled && selected.contains(items[i].value)) return i;
    }
    return moveHighlight(
        -1, MenuKey.home, items.length, (i) => items[i].enabled);
  }

  void _openMenu() {
    if (_open || !widget.enabled) return;
    if (widget.searchable) {
      _search ??= TextEditingController();
      _searchFocus ??= FocusNode(debugLabel: 'TapformDropdownField search')
        ..addListener(_handleSearchFocus);
      _search!.clear();
    }
    setState(() {
      _open = true;
      _highlight = _firstHighlight();
    });
    _menu.show();
  }

  void _close({bool refocus = true}) {
    if (!_open) return;
    final searchHadFocus = _searchFocus?.hasFocus ?? false;
    if (refocus || searchHadFocus) focusNode.requestFocus();
    _menu.hide();
    if (mounted) setState(() => _open = false);
  }

  void _toggleMenu() => _open ? _close() : _openMenu();

  void _setSelection(List<T> next) {
    final field = _fieldKey.currentState;
    if (field == null) return;
    field.didChange(List<T>.unmodifiable(next));
    _notify(field.value!);
  }

  void _notify(List<T> values) {
    if (widget.multiSelect) {
      widget.onSelectionChanged?.call(values);
    } else {
      widget.onChanged?.call(values.isEmpty ? null : values.first);
    }
  }

  void _choose(TapformDropdownItem<T> item) {
    if (!item.enabled) return;
    if (widget.multiSelect) {
      final next = List<T>.of(_selected);
      if (!next.remove(item.value)) next.add(item.value);
      _setSelection(next);
    } else {
      if (!_selected.contains(item.value) || _selected.length != 1) {
        _setSelection([item.value]);
      }
      _close();
    }
  }

  void _clear() {
    _setSelection(const []);
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (!widget.enabled) return KeyEventResult.ignored;
    if (!_open) {
      if (event is KeyDownEvent &&
          event.logicalKey == LogicalKeyboardKey.arrowDown) {
        _openMenu();
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    final key = menuKeyOf(event, homeEnd: !widget.searchable);
    if (key == null) {
      // Space would otherwise activate (and close) the field while typing
      // in the search box.
      return KeyEventResult.ignored;
    }
    final items = _visibleItems;
    switch (key) {
      case MenuKey.close:
        _close();
      case MenuKey.select:
        if (_highlight >= 0 && _highlight < items.length) {
          _choose(items[_highlight]);
        } else if (!widget.searchable) {
          _close();
        }
      default:
        setState(() {
          _highlight = moveHighlight(
            _highlight,
            key,
            items.length,
            (i) => items[i].enabled,
          );
        });
    }
    return KeyEventResult.handled;
  }

  String? _validate(List<T>? value) {
    final values = value ?? const [];
    if (widget.isRequired && values.isEmpty) return widget.requiredMessage;
    if (widget.multiSelect) return widget.multiValidator?.call(values);
    return widget.validator?.call(values.isEmpty ? null : values.first);
  }

  void _save(List<T>? value) {
    final values = value ?? const [];
    if (widget.multiSelect) {
      widget.onSelectionSaved?.call(values);
    } else {
      widget.onSaved?.call(values.isEmpty ? null : values.first);
    }
  }

  List<TapformDropdownItem<T>> _itemsFor(List<T> values) => [
        for (final value in values)
          widget.items.firstWhere(
            (item) => item.value == value,
            orElse: () =>
                TapformDropdownItem(value: value, label: value.toString()),
          ),
      ];

  String _selectionText(List<T> values) {
    if (values.isEmpty) return '';
    final items = _itemsFor(values);
    final builder = widget.selectionTextBuilder;
    if (builder != null) return builder(items);
    return items.map((item) => item.label).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final saves = widget.multiSelect
        ? widget.onSelectionSaved != null
        : widget.onSaved != null;
    return InputFormField<List<T>>(
      key: _fieldKey,
      initialValue: _initial,
      validator: _validate,
      onSaved: saves ? _save : null,
      enabled: widget.enabled,
      autovalidateMode: widget.autovalidateMode,
      forceErrorText: widget.errorText,
      onValidated: shakeIfInvalid,
      onAfterReset: (value) => _notify(value ?? const []),
      builder: _buildField,
    );
  }

  Widget _buildField(FormFieldState<List<T>> field) {
    final values = field.value ?? const [];
    final frame = FieldFrame.resolve(
      context,
      variant: widget.variant,
      size: widget.size,
      shape: widget.shape,
      style: widget.style,
      motion: widget.motion,
      labelPlacement: widget.labelPlacement,
      enabled: widget.enabled,
      loading: widget.isLoading,
      focused: focused || _open,
      hovered: hovered,
      filled: values.isNotEmpty,
      errorText: field.errorText,
      warningText: widget.warningText,
      successText: widget.successText,
      helperText: widget.helperText,
    );
    motion = frame.motion;
    final style = frame.style;
    final box = iconBoxOf(style);
    final suffix = <Widget>[
      if (widget.isLoading) fieldProgress(style, animate: frame.motion.animate),
      if (widget.clearable && values.isNotEmpty && widget.enabled)
        fieldIconButton(
          style: style,
          icon: const Icon(Icons.clear),
          tooltip: widget.clearSemanticLabel,
          onPressed: _clear,
        ),
      SizedBox.square(
        dimension: box,
        child: Center(
          child: AnimatedRotation(
            turns: _open ? 0.5 : 0,
            duration: frame.motion.duration,
            curve: frame.motion.curve,
            child: Icon(
              Icons.arrow_drop_down,
              size: style.iconSize + 4,
              color: style.iconColor,
            ),
          ),
        ),
      ),
      if (widget.suffixIcon != null) frame.sizedIcon(widget.suffixIcon)!,
    ];
    final surface = FieldButtonSurface(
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
      isEmpty: values.isEmpty,
      focused: focused || _open,
      hovered: hovered,
      text: _selectionText(values),
      semanticLabel: widget.semanticLabel ?? widget.label,
      expanded: _open,
      onActivate: _toggleMenu,
      onKeyEvent: _handleKey,
    );
    // The menu is not inside the surface's focus node, so key events from
    // the search box reach the menu handler through this wrapper.
    final input = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (node, event) => _searchFocus?.hasFocus ?? false
          ? _handleKey(node, event)
          : KeyEventResult.ignored,
      child: FieldMenuAnchor(
        key: _anchorKey,
        controller: _menu,
        groupId: _groupId,
        maxHeight: widget.maxMenuHeight,
        onTapOutside: () => _close(refocus: false),
        menuBuilder: (context, maxHeight) =>
            _buildMenu(context, maxHeight, style, frame.motion, values),
        child: surface,
      ),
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

  Widget _buildMenu(
    BuildContext context,
    double maxHeight,
    ResolvedFieldStyle style,
    ResolvedFieldMotion motion,
    List<T> values,
  ) {
    final items = _visibleItems;
    Widget? status;
    if (widget.isLoading) {
      status = FieldMenuMessage(
        text: widget.loadingText,
        style: style,
        progress: true,
        animate: motion.animate,
      );
    } else if (items.isEmpty) {
      status = widget.emptyBuilder?.call(context) ??
          FieldMenuMessage(
            text: widget.emptyText,
            style: style,
            icon: Icons.inbox_outlined,
          );
    }
    final search = _search;
    return FieldMenuPanel(
      style: style,
      maxHeight: maxHeight,
      header: widget.searchable && search != null
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                  child: TextField(
                    controller: search,
                    focusNode: _searchFocus,
                    autofocus: true,
                    style: style.textStyle,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: widget.searchHintText,
                      prefixIcon: const Icon(Icons.search),
                      isDense: true,
                      border: InputBorder.none,
                    ),
                    onChanged: (_) => setState(() {
                      final visible = _visibleItems;
                      _highlight = moveHighlight(
                        -1,
                        MenuKey.home,
                        visible.length,
                        (i) => visible[i].enabled,
                      );
                    }),
                    onSubmitted: (_) {
                      final visible = _visibleItems;
                      if (_highlight >= 0 && _highlight < visible.length) {
                        _choose(visible[_highlight]);
                      }
                    },
                  ),
                ),
                const Divider(height: 1),
              ],
            )
          : null,
      status: status,
      children: [
        for (var i = 0; i < items.length; i++)
          FieldMenuTile(
            style: style,
            title: items[i].label,
            subtitle: items[i].subtitle,
            leading: items[i].leading,
            enabled: items[i].enabled,
            selected: values.contains(items[i].value),
            highlighted: i == _highlight,
            multiSelect: widget.multiSelect,
            onTap: () => _choose(items[i]),
            child: widget.itemBuilder?.call(
              context,
              items[i],
              values.contains(items[i].value),
            ),
          ),
      ],
    );
  }
}
