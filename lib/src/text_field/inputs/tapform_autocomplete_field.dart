import 'dart:async';

import 'package:flutter/material.dart';

import '../core/field_style_resolver.dart';
import '../tapform_text_field.dart';
import '../tapform_text_field_motion.dart';
import '../tapform_text_field_style.dart';
import '../tapform_text_field_types.dart';
import 'field_menu.dart';

/// Returns the suggestions for a query, synchronously or asynchronously.
typedef TapformSuggestionsBuilder<T> = FutureOr<Iterable<T>> Function(
  String query,
);

/// Builds a suggestion of a [TapformAutocompleteField] menu.
typedef TapformOptionBuilder<T> = Widget Function(
  BuildContext context,
  T option,
  bool highlighted,
);

/// A text field that suggests options from a local list or an asynchronous
/// source as the user types.
///
/// It renders a `TapformTextField`, so it takes part in [Form] validation
/// and saving and shares its variants, sizes, shapes, states and theme.
///
/// ```dart
/// TapformAutocompleteField<City>(
///   label: 'City',
///   suggestionsBuilder: (query) => api.searchCities(query),
///   displayStringForOption: (city) => city.name,
///   onSelected: (city) => setState(() => selected = city),
/// )
/// ```
///
/// **Queries.** [suggestionsBuilder] runs [debounceDuration] after the last
/// keystroke (immediately for [Duration.zero]) once the query has at least
/// [minQueryLength] characters. Only the newest query's results are shown:
/// a slower response for an older query never replaces them. While a
/// future is pending the menu shows [loadingText]; when it fails, the error
/// is swallowed (never logged or rethrown, as it may contain the query) and
/// the menu shows [suggestionsErrorText].
///
/// **Keyboard.** Arrow Up and Arrow Down move the highlight, Enter selects
/// the highlighted option and Escape closes the menu. Selecting an option
/// replaces the text with [displayStringForOption] and calls [onSelected].
/// Only text typed by the user queries suggestions; changing [controller]
/// programmatically does not.
///
/// **Ownership.** A [controller] or [focusNode] passed in belongs to the
/// caller and is never disposed. Otherwise the field creates its own and
/// disposes them. Because the text field always receives a controller,
/// [FormState.reset] keeps the current text, as `TapformTextField` does
/// with a caller's controller.
class TapformAutocompleteField<T extends Object> extends StatefulWidget {
  /// Creates an autocomplete field.
  const TapformAutocompleteField({
    super.key,
    required this.suggestionsBuilder,
    this.displayStringForOption = defaultStringForOption,
    this.optionBuilder,
    this.onSelected,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.onSubmitted,
    this.type = TapformTextFieldType.text,
    this.textInputAction,
    this.debounceDuration = const Duration(milliseconds: 300),
    this.minQueryLength = 1,
    this.loadingText = 'Loading…',
    this.emptyText = 'No suggestions',
    this.suggestionsErrorText = 'Could not load suggestions',
    this.loadingBuilder,
    this.emptyBuilder,
    this.errorBuilder,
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
    this.validator,
    this.onSaved,
  }) : assert(
          controller == null || initialValue == null,
          'Provide either a controller or an initialValue, not both.',
        );

  /// The default [displayStringForOption]: `option.toString()`.
  static String defaultStringForOption(Object option) => option.toString();

  /// Returns the suggestions for the current query.
  final TapformSuggestionsBuilder<T> suggestionsBuilder;

  /// The text of an option, shown in the menu and put in the field when it
  /// is selected.
  final String Function(T option) displayStringForOption;

  /// Builds the content of a suggestion; by default its display string.
  final TapformOptionBuilder<T>? optionBuilder;

  /// Called when a suggestion is selected.
  final ValueChanged<T>? onSelected;

  /// The text controller; see the class documentation for ownership. Not
  /// with [initialValue].
  final TextEditingController? controller;

  /// The initial text when no [controller] is given.
  final String? initialValue;

  /// Called when the user edits the text.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the text without choosing a suggestion.
  final ValueChanged<String>? onSubmitted;

  /// The input preset of the text field, such as
  /// [TapformTextFieldType.search].
  final TapformTextFieldType type;

  /// The keyboard action button.
  final TextInputAction? textInputAction;

  /// How long typing must pause before suggestions are requested.
  final Duration debounceDuration;

  /// The minimum number of characters (grapheme clusters, ignoring
  /// surrounding spaces) before suggestions are requested.
  final int minQueryLength;

  /// The message shown while suggestions load.
  final String loadingText;

  /// The message shown when there are no suggestions.
  final String emptyText;

  /// The message shown when the suggestions could not be loaded.
  final String suggestionsErrorText;

  /// Builds the content shown while suggestions load, instead of
  /// [loadingText].
  final WidgetBuilder? loadingBuilder;

  /// Builds the content shown when there are no suggestions, instead of
  /// [emptyText].
  final WidgetBuilder? emptyBuilder;

  /// Builds the content shown when the suggestions could not be loaded,
  /// instead of [suggestionsErrorText].
  final WidgetBuilder? errorBuilder;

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

  /// Text shown while the field is empty.
  final String? hintText;

  /// Helper text under the field.
  final String? helperText;

  /// An error shown regardless of validation.
  final String? errorText;

  /// A success message under the field.
  final String? successText;

  /// A warning under the field.
  final String? warningText;

  /// An icon before the text.
  final Widget? prefixIcon;

  /// An icon after the text.
  final Widget? suffixIcon;

  /// Where the label goes.
  final TapformLabelPlacement? labelPlacement;

  /// Whether the label floats.
  final FloatingLabelBehavior? floatingLabelBehavior;

  /// Whether text is required; shows a marker after the label.
  final bool isRequired;

  /// The error when [isRequired] and the text is empty.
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

  /// Validates the text (after [isRequired]).
  final FormFieldValidator<String>? validator;

  /// Called by [FormState.save] with the text.
  final FormFieldSetter<String>? onSaved;

  @override
  State<TapformAutocompleteField<T>> createState() =>
      _TapformAutocompleteFieldState<T>();
}

enum _Status { idle, loading, ready, failed }

class _TapformAutocompleteFieldState<T extends Object>
    extends State<TapformAutocompleteField<T>>
    with FieldFocusMixin<TapformAutocompleteField<T>> {
  final OverlayPortalController _menu = OverlayPortalController();
  TextEditingController? _ownedController;
  Timer? _debounce;
  int _request = 0;
  List<T> _options = const [];
  _Status _status = _Status.idle;
  int _highlight = -1;
  bool _dismissed = false;

  @override
  FocusNode? focusNodeOf(TapformAutocompleteField<T> widget) =>
      widget.focusNode;

  @override
  String get focusDebugLabel => 'TapformAutocompleteField';

  TextEditingController get _controller =>
      widget.controller ??
      (_ownedController ??= TextEditingController(text: widget.initialValue));

  bool get _menuVisible =>
      focused && !_dismissed && widget.enabled && _status != _Status.idle;

  @override
  void didUpdateWidget(TapformAutocompleteField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != null && widget.controller == null) {
      _ownedController ??=
          TextEditingController.fromValue(oldWidget.controller!.value);
    }
    if (!widget.enabled) _cancel();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  void handleFocusChanged(bool focused) {
    if (focused) {
      _menu.show();
    } else {
      _menu.hide();
      _debounce?.cancel();
      _dismissed = false;
    }
  }

  void _cancel() {
    _debounce?.cancel();
    _debounce = null;
    _request++;
    _options = const [];
    _status = _Status.idle;
    _highlight = -1;
  }

  void _handleChanged(String text) {
    widget.onChanged?.call(text);
    _debounce?.cancel();
    _dismissed = false;
    if (text.trim().characters.length < widget.minQueryLength) {
      setState(_cancel);
      return;
    }
    if (widget.debounceDuration == Duration.zero) {
      _query(text);
    } else {
      _debounce = Timer(widget.debounceDuration, () {
        _debounce = null;
        if (mounted) _query(text);
      });
    }
  }

  void _query(String text) {
    final request = ++_request;
    final FutureOr<Iterable<T>> result;
    try {
      result = widget.suggestionsBuilder(text);
    } catch (_) {
      _fail(request);
      return;
    }
    if (result is Future<Iterable<T>>) {
      setState(() => _status = _Status.loading);
      result.then(
        (options) => _apply(request, options),
        onError: (Object _) => _fail(request),
      );
    } else {
      _apply(request, result);
    }
  }

  void _apply(int request, Iterable<T> options) {
    if (!mounted || request != _request) return;
    setState(() {
      _options = List<T>.unmodifiable(options);
      _status = _Status.ready;
      _highlight = _options.isEmpty ? -1 : 0;
    });
  }

  void _fail(int request) {
    if (!mounted || request != _request) return;
    setState(() {
      _options = const [];
      _status = _Status.failed;
      _highlight = -1;
    });
  }

  void _select(T option) {
    final text = widget.displayStringForOption(option);
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() {
      _cancel();
      _dismissed = true;
    });
    widget.onSelected?.call(option);
  }

  void _handleSubmitted(String text) {
    if (_menuVisible && _highlight >= 0 && _highlight < _options.length) {
      _select(_options[_highlight]);
      return;
    }
    widget.onSubmitted?.call(text);
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (!_menuVisible) return KeyEventResult.ignored;
    final key = menuKeyOf(event, homeEnd: false);
    switch (key) {
      case null:
        return KeyEventResult.ignored;
      case MenuKey.close:
        setState(() => _dismissed = true);
      case MenuKey.select:
        if (_highlight < 0 || _highlight >= _options.length) {
          return KeyEventResult.ignored;
        }
        _select(_options[_highlight]);
      default:
        if (_options.isEmpty) return KeyEventResult.ignored;
        setState(() {
          _highlight =
              moveHighlight(_highlight, key, _options.length, (_) => true);
        });
    }
    return KeyEventResult.handled;
  }

  Rect? _surfaceRect(RenderBox target) {
    final context = focusNode.context;
    if (context == null || !context.mounted) return null;
    RenderBox? decorator;
    context.visitAncestorElements((element) {
      if (element.widget is InputDecorator) {
        decorator = element.findRenderObject() as RenderBox?;
        return false;
      }
      return true;
    });
    final box = decorator;
    if (box == null || !box.hasSize || !box.attached) return null;
    return box.localToGlobal(Offset.zero, ancestor: target) & box.size;
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final field = TapformTextField(
      controller: _controller,
      focusNode: focusNode,
      type: w.type,
      textInputAction: w.textInputAction,
      variant: w.variant,
      size: w.size,
      shape: w.shape,
      style: w.style,
      motion: w.motion,
      label: w.label,
      hintText: w.hintText,
      helperText: w.helperText,
      errorText: w.errorText,
      successText: w.successText,
      warningText: w.warningText,
      prefixIcon: w.prefixIcon,
      suffixIcon: w.suffixIcon,
      labelPlacement: w.labelPlacement,
      floatingLabelBehavior: w.floatingLabelBehavior,
      isRequired: w.isRequired,
      requiredMessage: w.requiredMessage,
      requiredSemanticLabel: w.requiredSemanticLabel,
      enabled: w.enabled,
      autofocus: w.autofocus,
      width: w.width,
      isFullWidth: w.isFullWidth,
      padding: w.padding,
      semanticLabel: w.semanticLabel,
      autovalidateMode: w.autovalidateMode,
      validator: w.validator,
      onSaved: w.onSaved,
      isLoading: _status == _Status.loading,
      onChanged: _handleChanged,
      onSubmitted: _handleSubmitted,
    );
    return FieldMenuAnchor(
      controller: _menu,
      groupId: EditableText,
      maxHeight: w.maxMenuHeight,
      anchorRect: _surfaceRect,
      onTapOutside: () {
        if (_menuVisible) setState(() => _dismissed = true);
      },
      menuBuilder: _buildMenu,
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: _handleKey,
        child: field,
      ),
    );
  }

  Widget _buildMenu(BuildContext context, double maxHeight) {
    if (!_menuVisible) return const SizedBox.shrink();
    final style = _menuStyle(context);
    final animate = !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    final Widget? status = switch (_status) {
      _Status.loading => widget.loadingBuilder?.call(context) ??
          FieldMenuMessage(
            text: widget.loadingText,
            style: style,
            progress: true,
            animate: animate,
          ),
      _Status.failed => widget.errorBuilder?.call(context) ??
          FieldMenuMessage(
            text: widget.suggestionsErrorText,
            style: style,
            icon: Icons.error_outline,
          ),
      _ when _options.isEmpty => widget.emptyBuilder?.call(context) ??
          FieldMenuMessage(
            text: widget.emptyText,
            style: style,
            icon: Icons.search_off,
          ),
      _ => null,
    };
    return FieldMenuPanel(
      style: style,
      maxHeight: maxHeight,
      status: status,
      children: [
        for (var i = 0; i < _options.length; i++)
          FieldMenuTile(
            style: style,
            title: widget.displayStringForOption(_options[i]),
            highlighted: i == _highlight,
            onTap: () => _select(_options[i]),
            child: widget.optionBuilder?.call(
              context,
              _options[i],
              i == _highlight,
            ),
          ),
      ],
    );
  }

  ResolvedFieldStyle _menuStyle(BuildContext context) => menuStyleOf(
        context,
        variant: widget.variant,
        size: widget.size,
        shape: widget.shape,
        style: widget.style,
      );
}
