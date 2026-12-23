import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/field_chrome.dart';
import '../core/field_frame.dart';
import '../core/field_style_resolver.dart';
import '../tapform_text_field_style.dart';
import '../tapform_text_field_types.dart';

// Building blocks shared by the specialised fields: a form field that
// reports validation and reset, focus and hover tracking, a button-like
// surface, and the anchored overlay menu used by the dropdown,
// autocomplete and tags fields. Internal.

/// A [FormField] that tells its owner when it validates and resets.
class InputFormField<T> extends FormField<T> {
  /// Creates the form field.
  const InputFormField({
    super.key,
    required super.builder,
    super.validator,
    super.onSaved,
    super.initialValue,
    super.enabled,
    super.autovalidateMode,
    super.forceErrorText,
    this.onValidated,
    this.onAfterReset,
  });

  /// Called after an explicit [FormFieldState.validate] with whether the
  /// value is valid. Automatic validation does not call it.
  final ValueChanged<bool>? onValidated;

  /// Called after [FormFieldState.reset] with the restored value.
  final ValueChanged<T?>? onAfterReset;

  @override
  FormFieldState<T> createState() => InputFormFieldState<T>();
}

/// State of [InputFormField].
class InputFormFieldState<T> extends FormFieldState<T> {
  InputFormField<T> get _field => widget as InputFormField<T>;

  @override
  void reset() {
    super.reset();
    _field.onAfterReset?.call(value);
  }

  @override
  bool validate() {
    final valid = super.validate();
    _field.onValidated?.call(valid);
    return valid;
  }
}

/// Focus ownership, focus and hover tracking and the error shake of a
/// field.
///
/// A focus node returned by [focusNodeOf] belongs to the caller and is never
/// disposed; otherwise the mixin creates one and disposes it.
mixin FieldFocusMixin<W extends StatefulWidget> on State<W> {
  FocusNode? _ownedFocusNode;
  FocusNode? _listened;

  /// Key of the field's shaker.
  final GlobalKey<FieldShakerState> shakerKey = GlobalKey();

  /// Whether the field (or a descendant, such as a menu search box) has
  /// focus.
  bool focused = false;

  /// Whether a mouse is over the field.
  bool hovered = false;

  /// The motion resolved by the last build, for the shake.
  ResolvedFieldMotion? motion;

  /// The caller's focus node in [widget], if any.
  FocusNode? focusNodeOf(W widget);

  /// The debug label of an owned focus node.
  String get focusDebugLabel;

  /// The focus node in use.
  FocusNode get focusNode =>
      focusNodeOf(widget) ??
      (_ownedFocusNode ??= FocusNode(debugLabel: focusDebugLabel));

  /// Called when the focus of the field changes.
  @protected
  void handleFocusChanged(bool focused) {}

  @override
  void initState() {
    super.initState();
    _listen();
    focused = focusNode.hasFocus;
  }

  @override
  void didUpdateWidget(W oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(focusNode, _listened)) {
      _listened?.removeListener(_handleFocus);
      _listen();
      _handleFocus();
    }
  }

  void _listen() {
    final node = focusNode;
    node.addListener(_handleFocus);
    _listened = node;
  }

  void _handleFocus() {
    final hasFocus = focusNode.hasFocus;
    if (hasFocus == focused) return;
    setState(() => focused = hasFocus);
    handleFocusChanged(hasFocus);
  }

  /// Records whether a mouse is over the field.
  void setHovered(bool value) {
    if (value != hovered) setState(() => hovered = value);
  }

  /// Shakes the field when [valid] is false and motion allows it.
  void shakeIfInvalid(bool valid) {
    if (valid) return;
    shakerKey.currentState?.shake(
      enabled: motion?.errorShake ?? false,
      haptic: motion?.haptics ?? false,
    );
  }

  @override
  void dispose() {
    _listened?.removeListener(_handleFocus);
    _ownedFocusNode?.dispose();
    super.dispose();
  }
}

/// A focusable, tappable field surface that shows a value instead of
/// editable text (date, time and dropdown fields).
///
/// Enter and Space activate it unless [onKeyEvent] handles them first.
class FieldButtonSurface extends StatelessWidget {
  /// Creates the surface.
  const FieldButtonSurface({
    super.key,
    required this.focusNode,
    required this.decoration,
    required this.style,
    required this.enabled,
    required this.isEmpty,
    required this.focused,
    required this.hovered,
    required this.text,
    this.autofocus = false,
    this.onActivate,
    this.onKeyEvent,
    this.semanticLabel,
    this.expanded,
  });

  /// The focus node of the surface.
  final FocusNode focusNode;

  /// The decoration.
  final InputDecoration decoration;

  /// The resolved style.
  final ResolvedFieldStyle style;

  /// Whether the surface reacts to input.
  final bool enabled;

  /// Whether there is no value (the hint shows and the label rests).
  final bool isEmpty;

  /// Whether to paint as focused.
  final bool focused;

  /// Whether to paint as hovered.
  final bool hovered;

  /// The displayed value.
  final String text;

  /// Whether the surface takes focus when first built.
  final bool autofocus;

  /// Called on tap, Enter and Space.
  final VoidCallback? onActivate;

  /// Handles keys before the default activation keys.
  final FocusOnKeyEventCallback? onKeyEvent;

  /// The accessible name; defaults to the decoration's label.
  final String? semanticLabel;

  /// Whether an attached menu is open, or `null` when there is none.
  final bool? expanded;

  void _activate() {
    if (!enabled) return;
    focusNode.requestFocus();
    onActivate?.call();
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    final custom = onKeyEvent?.call(node, event) ?? KeyEventResult.ignored;
    if (custom != KeyEventResult.ignored) return custom;
    if (event is! KeyDownEvent || !enabled) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      _activate();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final label = decoration.label;
    Widget surface = InputDecorator(
      decoration: label == null
          ? decoration
          : decoration.copyWith(label: ExcludeSemantics(child: label)),
      isEmpty: isEmpty,
      isFocused: focused,
      isHovering: hovered,
      textAlignVertical: TextAlignVertical.center,
      child: ExcludeSemantics(
        child: Text(
          text,
          style: style.textStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
    surface = GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: enabled ? _activate : null,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        child: surface,
      ),
    );
    return Focus(
      focusNode: focusNode,
      autofocus: autofocus,
      canRequestFocus: enabled,
      onKeyEvent: _handleKey,
      child: Semantics(
        button: true,
        enabled: enabled,
        focused: focused,
        expanded: expanded,
        label: semanticLabel,
        value: text,
        onTap: enabled ? _activate : null,
        child: surface,
      ),
    );
  }
}

/// A navigation key of a menu.
enum MenuKey {
  /// Highlight the previous option.
  up,

  /// Highlight the next option.
  down,

  /// Highlight the first option.
  home,

  /// Highlight the last option.
  end,

  /// Choose the highlighted option.
  select,

  /// Close the menu.
  close,
}

/// The menu key of [event], or `null`.
MenuKey? menuKeyOf(KeyEvent event, {bool homeEnd = true}) {
  if (event is! KeyDownEvent && event is! KeyRepeatEvent) return null;
  final key = event.logicalKey;
  if (key == LogicalKeyboardKey.arrowUp) return MenuKey.up;
  if (key == LogicalKeyboardKey.arrowDown) return MenuKey.down;
  if (homeEnd && key == LogicalKeyboardKey.home) return MenuKey.home;
  if (homeEnd && key == LogicalKeyboardKey.end) return MenuKey.end;
  if (event is KeyRepeatEvent) return null;
  if (key == LogicalKeyboardKey.enter ||
      key == LogicalKeyboardKey.numpadEnter) {
    return MenuKey.select;
  }
  if (key == LogicalKeyboardKey.escape) return MenuKey.close;
  return null;
}

/// The next highlighted index after [key], skipping options for which
/// [isEnabled] is false; -1 when no option is enabled.
int moveHighlight(
  int current,
  MenuKey key,
  int count,
  bool Function(int index) isEnabled,
) {
  if (count == 0) return -1;
  int scan(int start, int delta) {
    var index = start;
    for (var n = 0; n < count; n++) {
      index += delta;
      if (index >= count) index = 0;
      if (index < 0) index = count - 1;
      if (isEnabled(index)) return index;
    }
    return -1;
  }

  return switch (key) {
    MenuKey.down => scan(current < 0 ? -1 : current, 1),
    MenuKey.up => scan(current < 0 ? count : current, -1),
    MenuKey.home => scan(-1, 1),
    MenuKey.end => scan(count, -1),
    _ => current,
  };
}

/// The resolved idle style of a field, for menus of fields that do not
/// resolve their own frame.
ResolvedFieldStyle menuStyleOf(
  BuildContext context, {
  TapformTextFieldVariant? variant,
  TapformTextFieldSize? size,
  TapformTextFieldShape? shape,
  TapformTextFieldStyle? style,
}) =>
    FieldFrame.resolve(
      context,
      variant: variant,
      size: size,
      shape: shape,
      style: style,
      enabled: true,
    ).style;

/// The corner radii of a menu attached to a field with [style].
BorderRadius fieldMenuRadius(ResolvedFieldStyle style) {
  final radius = style.notchRadius;
  if (radius == null) return BorderRadius.circular(12);
  Radius clamp(Radius r) => Radius.circular(math.min(r.x, 16));
  return BorderRadius.only(
    topLeft: clamp(radius.topLeft),
    topRight: clamp(radius.topRight),
    bottomLeft: clamp(radius.bottomLeft),
    bottomRight: clamp(radius.bottomRight),
  );
}

/// Shows a menu in the overlay, under its child (or above it when there is
/// no room below), as wide as the child.
///
/// Taps outside both the child and the menu call [onTapOutside]. Use
/// `EditableText` as [groupId] when the child contains a text field, so
/// that taps in the menu do not unfocus the field.
class FieldMenuAnchor extends StatefulWidget {
  /// Creates the anchor.
  const FieldMenuAnchor({
    super.key,
    required this.controller,
    required this.menuBuilder,
    required this.child,
    required this.groupId,
    this.onTapOutside,
    this.anchorRect,
    this.maxHeight = 320,
  });

  /// Shows and hides the menu.
  final OverlayPortalController controller;

  /// Builds the menu with the height available to it.
  final Widget Function(BuildContext context, double maxHeight) menuBuilder;

  /// The field.
  final Widget child;

  /// The tap region group shared by the field and the menu.
  final Object groupId;

  /// Called on a tap outside the field and the menu.
  final VoidCallback? onTapOutside;

  /// The rectangle, in the child's coordinates, that the menu attaches to;
  /// `null` (or a `null` result) for the whole child.
  final Rect? Function(RenderBox child)? anchorRect;

  /// The maximum height of the menu.
  final double maxHeight;

  @override
  State<FieldMenuAnchor> createState() => _FieldMenuAnchorState();
}

class _FieldMenuAnchorState extends State<FieldMenuAnchor> {
  static const double _gap = 4;
  static const double _margin = 8;

  final LayerLink _link = LayerLink();
  final GlobalKey _targetKey = GlobalKey();

  Widget _buildMenu(BuildContext context) {
    final box = _targetKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) {
      return const SizedBox.shrink();
    }
    final rect = widget.anchorRect?.call(box) ?? Offset.zero & box.size;
    final origin = box.localToGlobal(rect.topLeft);
    final media = MediaQuery.of(context);
    final below = media.size.height -
        media.viewInsets.bottom -
        media.padding.bottom -
        (origin.dy + rect.height) -
        _gap -
        _margin;
    final above = origin.dy - media.padding.top - _gap - _margin;
    final flip = below < math.min(widget.maxHeight, 160) && above > below;
    final available = math.max(0.0, flip ? above : below);
    final maxHeight = math.min(widget.maxHeight, available);
    return Align(
      alignment: Alignment.topLeft,
      child: CompositedTransformFollower(
        link: _link,
        showWhenUnlinked: false,
        targetAnchor: Alignment.topLeft,
        followerAnchor: flip ? Alignment.bottomLeft : Alignment.topLeft,
        offset: flip
            ? rect.topLeft - const Offset(0, _gap)
            : rect.bottomLeft + const Offset(0, _gap),
        child: TapRegion(
          groupId: widget.groupId,
          onTapOutside: (_) => widget.onTapOutside?.call(),
          child: SizedBox(
            width: rect.width,
            child: widget.menuBuilder(context, maxHeight),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return OverlayPortal(
      controller: widget.controller,
      overlayChildBuilder: _buildMenu,
      child: TapRegion(
        groupId: widget.groupId,
        child: CompositedTransformTarget(
          key: _targetKey,
          link: _link,
          child: widget.child,
        ),
      ),
    );
  }
}

/// The surface of a field menu: an optional header (such as a search box)
/// over a status message or a scrollable list of options.
class FieldMenuPanel extends StatelessWidget {
  /// Creates the panel.
  const FieldMenuPanel({
    super.key,
    required this.style,
    required this.maxHeight,
    required this.children,
    this.header,
    this.status,
  });

  /// The resolved style of the field.
  final ResolvedFieldStyle style;

  /// The maximum height.
  final double maxHeight;

  /// The options.
  final List<Widget> children;

  /// Content above the options.
  final Widget? header;

  /// Replaces the options (loading, empty or error message).
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: fieldMenuRadius(style)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (header != null) header!,
            Flexible(
              child: status ??
                  SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A status row of a field menu (loading, empty, error).
class FieldMenuMessage extends StatelessWidget {
  /// Creates the row.
  const FieldMenuMessage({
    super.key,
    required this.text,
    required this.style,
    this.icon,
    this.progress = false,
    this.animate = true,
  });

  /// The message.
  final String text;

  /// The resolved style of the field.
  final ResolvedFieldStyle style;

  /// An icon before the message.
  final IconData? icon;

  /// Whether to show a progress indicator before the message.
  final bool progress;

  /// Whether the progress indicator animates.
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            if (progress)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: ExcludeSemantics(
                  child: fieldProgress(style, animate: animate),
                ),
              )
            else if (icon != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: Icon(icon, size: style.iconSize, color: color),
              ),
            Expanded(
              child: Text(
                text,
                style: style.helperStyle.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// An option of a field menu, at least 48 logical pixels tall.
///
/// Options never take focus: the field keeps it and moves the highlight
/// with the arrow keys.
class FieldMenuTile extends StatefulWidget {
  /// Creates the option.
  const FieldMenuTile({
    super.key,
    required this.style,
    this.title,
    this.subtitle,
    this.leading,
    this.child,
    this.selected = false,
    this.highlighted = false,
    this.enabled = true,
    this.multiSelect = false,
    this.onTap,
  });

  /// The resolved style of the field.
  final ResolvedFieldStyle style;

  /// The option text, unless [child] is given.
  final String? title;

  /// Text under [title].
  final String? subtitle;

  /// A widget before [title].
  final Widget? leading;

  /// Custom content replacing the title, subtitle and leading widget.
  final Widget? child;

  /// Whether the option is selected.
  final bool selected;

  /// Whether the option is highlighted by the keyboard.
  final bool highlighted;

  /// Whether the option can be chosen.
  final bool enabled;

  /// Whether the menu allows several selected options (shows checkboxes).
  final bool multiSelect;

  /// Called when the option is chosen.
  final VoidCallback? onTap;

  @override
  State<FieldMenuTile> createState() => _FieldMenuTileState();
}

class _FieldMenuTileState extends State<FieldMenuTile> {
  @override
  void initState() {
    super.initState();
    if (widget.highlighted) _reveal();
  }

  @override
  void didUpdateWidget(FieldMenuTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.highlighted && !oldWidget.highlighted) _reveal();
  }

  void _reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final scheme = Theme.of(context).colorScheme;
    final foreground =
        w.enabled ? scheme.onSurface : scheme.onSurface.withValues(alpha: 0.38);
    final background = w.highlighted
        ? scheme.onSurface.withValues(alpha: 0.10)
        : w.selected
            ? scheme.secondaryContainer
            : const Color(0x00000000);
    final textStyle = w.style.textStyle.copyWith(color: foreground);
    final trailing = w.multiSelect
        ? Icon(
            w.selected ? Icons.check_box : Icons.check_box_outline_blank,
            color: w.selected && w.enabled ? scheme.primary : foreground,
            size: w.style.iconSize,
          )
        : w.selected
            ? Icon(Icons.check, color: foreground, size: w.style.iconSize)
            : null;
    final content = w.child ??
        Row(
          children: [
            if (w.leading != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: IconTheme.merge(
                  data:
                      IconThemeData(color: foreground, size: w.style.iconSize),
                  child: w.leading!,
                ),
              ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(w.title ?? '', style: textStyle),
                  if (w.subtitle != null)
                    Text(
                      w.subtitle!,
                      style: w.style.helperStyle.copyWith(
                        color: w.enabled
                            ? scheme.onSurfaceVariant
                            : scheme.onSurface.withValues(alpha: 0.38),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: w.enabled,
        selected: w.selected,
        checked: w.multiSelect ? w.selected : null,
        inMutuallyExclusiveGroup: w.multiSelect ? null : true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            canRequestFocus: false,
            onTap: w.enabled ? w.onTap : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 90),
              color: background,
              constraints:
                  const BoxConstraints(minHeight: kMinInteractiveDimension),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                children: [
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: textStyle,
                      child: content,
                    ),
                  ),
                  if (trailing != null)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 12),
                      child: trailing,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
