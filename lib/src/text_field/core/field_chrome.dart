import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../button/painting/button_backgrounds.dart'
    show GlassLayers, defaultGlassBorderGradient, glassBackground;
import '../tapform_text_field_types.dart';
import 'field_borders.dart';
import 'field_style_resolver.dart';

// The visual frame shared by every field: label above, surface (glass,
// gradient, shake, tap target), supporting text and counter. Internal.

/// The kind of message shown under a field.
enum FieldMessageKind {
  /// Neutral helper text.
  helper,

  /// The value was accepted.
  success,

  /// The value needs attention.
  warning,

  /// The value is invalid.
  error,
}

/// A message shown under a field.
@immutable
class FieldMessage {
  /// Creates a message.
  const FieldMessage(this.kind, this.text, {this.maxLines});

  /// The kind, which decides the icon and colour.
  final FieldMessageKind kind;

  /// The text.
  final String text;

  /// The maximum number of lines before the text is truncated; `null` for
  /// one line for helper text and two for the others.
  final int? maxLines;

  @override
  bool operator ==(Object other) =>
      other is FieldMessage &&
      other.kind == kind &&
      other.text == text &&
      other.maxLines == maxLines;

  @override
  int get hashCode => Object.hash(kind, text, maxLines);
}

/// The validation state implied by a message, if any.
TapformFieldState? stateOfMessage(FieldMessage? message) =>
    switch (message?.kind) {
      FieldMessageKind.error => TapformFieldState.error,
      FieldMessageKind.warning => TapformFieldState.warning,
      FieldMessageKind.success => TapformFieldState.success,
      _ => null,
    };

/// The message to show: an error wins over a warning, which wins over a
/// success message, which wins over helper text.
FieldMessage? pickMessage({
  String? error,
  String? warning,
  String? success,
  String? helper,
  int? errorMaxLines,
  int? helperMaxLines,
}) {
  if (error != null) {
    return FieldMessage(FieldMessageKind.error, error, maxLines: errorMaxLines);
  }
  if (warning != null) {
    return FieldMessage(
      FieldMessageKind.warning,
      warning,
      maxLines: helperMaxLines,
    );
  }
  if (success != null) {
    return FieldMessage(
      FieldMessageKind.success,
      success,
      maxLines: helperMaxLines,
    );
  }
  if (helper != null) {
    return FieldMessage(
      FieldMessageKind.helper,
      helper,
      maxLines: helperMaxLines,
    );
  }
  return null;
}

/// Borders supplied by the caller that replace the resolved border in the
/// matching state.
@immutable
class FieldCustomBorders {
  /// Creates custom borders.
  const FieldCustomBorders({
    this.enabled,
    this.focused,
    this.error,
    this.focusedError,
    this.disabled,
  });

  /// Border while enabled.
  final InputBorder? enabled;

  /// Border while focused.
  final InputBorder? focused;

  /// Border while showing an error.
  final InputBorder? error;

  /// Border while focused and showing an error.
  final InputBorder? focusedError;

  /// Border while disabled.
  final InputBorder? disabled;

  /// Whether no border is set.
  bool get isEmpty =>
      enabled == null &&
      focused == null &&
      error == null &&
      focusedError == null &&
      disabled == null;

  /// The custom border for [states], or `null`.
  InputBorder? resolve(Set<TapformFieldState> states) {
    final focusedState = states.contains(TapformFieldState.focused);
    final errorState = states.contains(TapformFieldState.error);
    if (states.contains(TapformFieldState.disabled)) return disabled ?? enabled;
    if (errorState && focusedState) return focusedError ?? error ?? focused;
    if (errorState) return error ?? enabled;
    if (focusedState) return focused ?? enabled;
    return enabled;
  }
}

/// The side length of the box reserved for a prefix or suffix icon.
double iconBoxOf(ResolvedFieldStyle style) =>
    style.minHeight.clamp(24.0, kMinInteractiveDimension);

/// The resolved [InputBorder] for the current state.
InputBorder fieldInputBorder(
  ResolvedFieldStyle style, {
  required Set<TapformFieldState> states,
  FieldCustomBorders? custom,
}) {
  final override = custom?.resolve(states);
  if (override != null) return override;
  final side = fieldSide(style.borderColor, style.borderWidth);
  if (style.variant == TapformTextFieldVariant.underline) {
    return UnderlineInputBorder(borderSide: side);
  }
  if (style.notched) {
    return GlowOutlineInputBorder(
      borderSide: side,
      borderRadius: style.notchRadius!,
      shadows: style.shadows,
    );
  }
  final strokeByOverlay = style.variant == TapformTextFieldVariant.gradient;
  return FieldShapeBorder(
    shape: style.shape,
    borderSide: strokeByOverlay ? BorderSide.none : side,
    shadows: style.shadows,
    innerShadows: style.innerShadows,
  );
}

/// Builds the [InputDecoration] of a field from its resolved style.
///
/// The decoration never carries helper, error or counter text: the field
/// renders those itself, below the surface, so that the decorator's box is
/// exactly the visible surface (which the glass and gradient layers and the
/// tap target rely on).
InputDecoration buildFieldDecoration(
  ResolvedFieldStyle style, {
  required Set<TapformFieldState> states,
  Widget? label,
  String? hintText,
  int? hintMaxLines,
  FloatingLabelBehavior? floatingLabelBehavior,
  Widget? prefix,
  Widget? suffix,
  Widget? prefixIcon,
  Widget? suffixIcon,
  String? prefixText,
  String? suffixText,
  bool alignLabelWithHint = false,
  FieldCustomBorders? customBorders,
  EdgeInsetsGeometry? contentPadding,
}) {
  final border = fieldInputBorder(style, states: states, custom: customBorders);
  final box = iconBoxOf(style);
  final iconConstraints = BoxConstraints(minWidth: box, minHeight: box);
  final background = style.backgroundColor;
  final filled =
      background.a > 0 && style.variant != TapformTextFieldVariant.glass;
  return InputDecoration(
    label: label,
    hintText: hintText,
    hintMaxLines: hintMaxLines,
    hintStyle: style.hintStyle,
    labelStyle: style.labelStyle,
    floatingLabelStyle: style.floatingLabelStyle,
    floatingLabelBehavior: floatingLabelBehavior,
    isDense: true,
    contentPadding: contentPadding ?? style.contentPadding,
    constraints: BoxConstraints(
      minHeight: style.minHeight,
      maxHeight: style.maxHeight ?? double.infinity,
    ),
    prefix: prefix,
    suffix: suffix,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    prefixText: prefixText,
    suffixText: suffixText,
    prefixStyle: style.textStyle.copyWith(color: style.iconColor),
    suffixStyle: style.textStyle.copyWith(color: style.iconColor),
    prefixIconConstraints: iconConstraints,
    suffixIconConstraints: iconConstraints,
    prefixIconColor: style.iconColor,
    suffixIconColor: style.iconColor,
    filled: filled,
    fillColor: filled ? background : null,
    hoverColor: const Color(0x00000000),
    focusColor: const Color(0x00000000),
    border: border,
    enabledBorder: border,
    focusedBorder: border,
    disabledBorder: border,
    errorBorder: border,
    focusedErrorBorder: border,
    counterText: '',
    alignLabelWithHint: alignLabelWithHint,
  );
}

/// The label text with an optional required marker.
Widget fieldLabel(
  String text, {
  required bool isRequired,
  required Color requiredColor,
  String requiredSemanticLabel = 'required',
  TextStyle? style,
}) {
  if (!isRequired) return Text(text, style: style);
  return Text.rich(
    TextSpan(
      text: text,
      children: [
        TextSpan(
          text: ' *',
          semanticsLabel: ', $requiredSemanticLabel',
          style: TextStyle(color: requiredColor),
        ),
      ],
    ),
    style: style,
  );
}

/// A compact icon button for use inside a field.
Widget fieldIconButton({
  required ResolvedFieldStyle style,
  required Widget icon,
  required String tooltip,
  required VoidCallback? onPressed,
}) {
  final box = iconBoxOf(style);
  return IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: icon,
    iconSize: style.iconSize,
    color: style.iconColor,
    padding: EdgeInsets.zero,
    constraints: BoxConstraints.tightFor(width: box, height: box),
    style: IconButton.styleFrom(
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      minimumSize: Size.square(box),
    ),
  );
}

/// Lays out suffix widgets in a row, or returns the single one.
Widget? fieldAffixRow(List<Widget> children) => switch (children.length) {
      0 => null,
      1 => children.single,
      _ => Row(mainAxisSize: MainAxisSize.min, children: children),
    };

/// A small progress indicator, or a static icon when motion is reduced.
Widget fieldProgress(ResolvedFieldStyle style, {required bool animate}) {
  final size = style.iconSize * 0.85;
  return SizedBox.square(
    dimension: iconBoxOf(style),
    child: Center(
      child: SizedBox.square(
        dimension: size,
        child: animate
            ? CircularProgressIndicator(
                strokeWidth: 2,
                color: style.iconColor,
              )
            : Icon(Icons.hourglass_empty, size: size, color: style.iconColor),
      ),
    ),
  );
}

/// The animated success check shown in the suffix of a successful field.
class FieldSuccessCheck extends StatelessWidget {
  /// Creates the check.
  const FieldSuccessCheck({
    super.key,
    required this.color,
    required this.size,
    required this.duration,
  });

  /// Stroke colour.
  final Color color;

  /// Icon size.
  final double size;

  /// Drawing duration; zero draws it at once.
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: duration == Duration.zero ? 1 : 0, end: 1),
        duration: duration * 2,
        curve: Curves.easeOutCubic,
        builder: (context, progress, _) => CustomPaint(
          size: Size.square(size),
          painter: _CheckPainter(color: color, progress: progress),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter({required this.color, required this.progress});

  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width / 10;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final rect = (Offset.zero & size).deflate(stroke);
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, paint);
    final check = Path()
      ..moveTo(size.width * 0.3, size.height * 0.52)
      ..lineTo(size.width * 0.45, size.height * 0.66)
      ..lineTo(size.width * 0.72, size.height * 0.38);
    for (final metric in check.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
    }
  }

  @override
  bool shouldRepaint(_CheckPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.progress != progress;
}

/// Shakes its child horizontally when [FieldShakerState.shake] is called.
class FieldShaker extends StatefulWidget {
  /// Creates a shaker.
  const FieldShaker({super.key, required this.child});

  /// The widget that shakes.
  final Widget child;

  @override
  State<FieldShaker> createState() => FieldShakerState();
}

/// State of [FieldShaker].
class FieldShakerState extends State<FieldShaker>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  /// Shakes the child once. Does nothing when [enabled] is false.
  void shake({required bool enabled, bool haptic = false}) {
    if (haptic) HapticFeedback.mediumImpact();
    if (!enabled || !mounted) return;
    final controller = _controller ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..addListener(() => setState(() {}));
    controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = _controller?.value ?? 0;
    if (t == 0 || t == 1) return widget.child;
    final dx = math.sin(t * math.pi * 6) * 6 * (1 - t);
    final direction = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    return Transform.translate(
      offset: Offset(dx * direction, 0),
      child: widget.child,
    );
  }
}

/// Expands the hit-test area of a child shorter than [minHeight] to
/// [minHeight], like Material buttons do, redirecting taps outside the
/// child to its nearest point.
class FieldTapTarget extends SingleChildRenderObjectWidget {
  /// Creates a tap target.
  const FieldTapTarget({super.key, required this.minHeight, super.child});

  /// The minimum height of the tappable area.
  final double minHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderFieldTapTarget(minHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderFieldTapTarget renderObject,
  ) {
    renderObject.minHeight = minHeight;
  }
}

/// Render object of [FieldTapTarget].
class RenderFieldTapTarget extends RenderShiftedBox {
  /// Creates the render object.
  RenderFieldTapTarget(this._minHeight) : super(null);

  double _minHeight;

  /// The minimum height of the tappable area.
  set minHeight(double value) {
    if (value == _minHeight) return;
    _minHeight = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.constrain(Size(0, _minHeight));
      return;
    }
    child.layout(constraints.loosen(), parentUsesSize: true);
    final height = math.max(child.size.height, _minHeight);
    size = constraints.constrain(Size(child.size.width, height));
    final parentData = child.parentData! as BoxParentData;
    parentData.offset = Offset(0, (size.height - child.size.height) / 2);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(super.computeMinIntrinsicHeight(width), _minHeight);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(super.computeMaxIntrinsicHeight(width), _minHeight);

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    final child = this.child;
    if (child == null) return false;
    final offset = (child.parentData! as BoxParentData).offset;
    var local = position - offset;
    if (!child.size.contains(local)) {
      local = Offset(
        local.dx.clamp(0, child.size.width),
        local.dy.clamp(0, math.max(0, child.size.height - 1)),
      );
    }
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(local + offset),
      position: local + offset,
      hitTest: (result, position) =>
          child.hitTest(result, position: position - offset),
    );
  }
}

/// The translucent glass layers behind a glass field.
class FieldGlassBackdrop extends StatelessWidget {
  /// Creates the backdrop.
  const FieldGlassBackdrop({
    super.key,
    required this.style,
    required this.focused,
    required this.disabled,
    required this.duration,
  });

  /// The resolved style.
  final ResolvedFieldStyle style;

  /// Whether the field has focus (brightens the highlight).
  final bool focused;

  /// Whether the field is disabled (halves the effect).
  final bool disabled;

  /// Highlight transition duration.
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final glass = style.glass;
    final tint = glass.tint ?? scheme.surface;
    final opacity = glass.opacity ?? (dark ? 0.2 : 0.3);
    final highlight = glass.highlightColor ?? const Color(0xFFFFFFFF);
    final useFallback = (glass.useFallback ?? false) ||
        (MediaQuery.maybeHighContrastOf(context) ?? false);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: focused ? 1 : 0),
      duration: duration,
      builder: (context, t, _) {
        final strength = 0.65 + 0.35 * t;
        final layers = GlassLayers(
          blurSigma: glass.blurSigma ?? 12,
          tint: tint.withValues(alpha: tint.a * (opacity + 0.08 * t)),
          highlightColor: highlight.withValues(alpha: highlight.a * strength),
          borderGradient:
              glass.borderGradient ?? defaultGlassBorderGradient(highlight),
          innerShadowColor: glass.innerShadowColor,
          fallbackColor: glass.fallbackColor ?? scheme.surfaceContainerHigh,
          useFallback: useFallback,
        );
        return glassBackground(
          context: context,
          states: {if (disabled) WidgetState.disabled},
          shape: style.shape,
          glass: layers,
          shadows: null,
          child: null,
        );
      },
    );
  }
}

/// Paints the gradient border of the gradient variant over [child], and
/// rotates it while [rotate] is true.
class FieldGradientStroke extends StatefulWidget {
  /// Creates the stroke.
  const FieldGradientStroke({
    super.key,
    required this.shape,
    required this.gradient,
    required this.width,
    required this.rotate,
    required this.cycle,
    required this.duration,
    required this.child,
  });

  /// The field's geometry.
  final OutlinedBorder shape;

  /// The stroke's gradient.
  final Gradient gradient;

  /// The stroke width.
  final double width;

  /// Whether the gradient rotates.
  final bool rotate;

  /// Time of one rotation.
  final Duration cycle;

  /// Duration of gradient and width transitions.
  final Duration duration;

  /// The field.
  final Widget child;

  @override
  State<FieldGradientStroke> createState() => _FieldGradientStrokeState();
}

class _FieldGradientStrokeState extends State<FieldGradientStroke>
    with SingleTickerProviderStateMixin {
  AnimationController? _rotation;

  @override
  void initState() {
    super.initState();
    _syncRotation();
  }

  @override
  void didUpdateWidget(FieldGradientStroke oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.cycle != oldWidget.cycle) _rotation?.duration = widget.cycle;
    _syncRotation();
  }

  void _syncRotation() {
    if (widget.rotate) {
      final rotation = _rotation ??=
          AnimationController(vsync: this, duration: widget.cycle);
      if (!rotation.isAnimating) rotation.repeat();
    } else {
      _rotation?.stop();
    }
  }

  @override
  void dispose() {
    _rotation?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    return TweenAnimationBuilder<_Stroke>(
      tween: _StrokeTween(end: _Stroke(widget.gradient, widget.width)),
      duration: widget.duration,
      builder: (context, stroke, child) => CustomPaint(
        foregroundPainter: GradientStrokePainter(
          shape: widget.shape,
          gradient: stroke.gradient,
          width: stroke.width,
          textDirection: direction,
          rotation: widget.rotate ? _rotation : null,
        ),
        child: child,
      ),
      child: widget.child,
    );
  }
}

@immutable
class _Stroke {
  const _Stroke(this.gradient, this.width);

  final Gradient gradient;
  final double width;
}

class _StrokeTween extends Tween<_Stroke> {
  _StrokeTween({super.end});

  @override
  _Stroke lerp(double t) {
    final a = begin ?? end!;
    final b = end!;
    return _Stroke(
      Gradient.lerp(a.gradient, b.gradient, t) ?? b.gradient,
      a.width + (b.width - a.width) * t,
    );
  }
}

/// The message and counter row under a field.
class FieldSupportingText extends StatelessWidget {
  /// Creates the row.
  const FieldSupportingText({
    super.key,
    required this.style,
    required this.message,
    required this.counter,
    required this.duration,
  });

  /// The resolved style.
  final ResolvedFieldStyle style;

  /// The message, if any.
  final FieldMessage? message;

  /// The counter, if any.
  final Widget? counter;

  /// Transition duration.
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    final padding = style.contentPadding.resolve(Directionality.of(context));
    Widget? text;
    if (message != null) {
      final textStyle = message.kind == FieldMessageKind.error
          ? style.errorStyle
          : style.helperStyle;
      final icon = switch (message.kind) {
        FieldMessageKind.helper => null,
        FieldMessageKind.success => Icons.check_circle_outline,
        FieldMessageKind.warning => Icons.warning_amber_rounded,
        FieldMessageKind.error => Icons.error_outline,
      };
      final maxLines =
          message.maxLines ?? (message.kind == FieldMessageKind.helper ? 1 : 2);
      Widget content = Text(
        message.text,
        style: textStyle,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
      );
      if (icon != null) {
        final size = (textStyle.fontSize ?? 12) + 2;
        content = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 4, top: 1),
              child: Icon(icon, size: size, color: textStyle.color),
            ),
            Flexible(child: content),
          ],
        );
      }
      text = Semantics(
        key: ValueKey(message),
        container: true,
        liveRegion: message.kind == FieldMessageKind.error ||
            message.kind == FieldMessageKind.warning,
        child: content,
      );
    }
    final switcher = AnimatedSwitcher(
      duration: duration,
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.topStart,
        children: [...previous, if (current != null) current],
      ),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, -0.25), end: Offset.zero)
              .animate(animation),
          child: child,
        ),
      ),
      child: text ?? const SizedBox.shrink(key: ValueKey('none')),
    );
    return Padding(
      padding: EdgeInsets.only(
        top: 4,
        left: padding.left,
        right: padding.right,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AnimatedSize(
              duration: duration,
              alignment: AlignmentDirectional.topStart,
              child: switcher,
            ),
          ),
          if (counter != null) ...[const SizedBox(width: 16), counter!],
        ],
      ),
    );
  }
}

/// A character counter that turns to the error colour and pulses when the
/// limit is reached. Rebuilds with the controller without rebuilding the
/// field.
class FieldCounter extends StatelessWidget {
  /// Creates the counter.
  const FieldCounter({
    super.key,
    required this.controller,
    required this.style,
    required this.maxLength,
    required this.duration,
    this.counterText,
    this.semanticLabelBuilder,
  });

  /// The field's controller.
  final TextEditingController controller;

  /// The resolved style.
  final ResolvedFieldStyle style;

  /// The character limit, if any.
  final int? maxLength;

  /// Transition duration.
  final Duration duration;

  /// Text that replaces the count.
  final String? counterText;

  /// Builds the screen-reader text, for localisation.
  final String Function(int count, int? maxLength)? semanticLabelBuilder;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final count = value.text.characters.length;
        final max = maxLength;
        final atLimit = max != null && count >= max;
        final text = counterText ?? (max == null ? '$count' : '$count/$max');
        final semantics = semanticLabelBuilder?.call(count, max) ??
            (max == null ? '$count characters' : '$count of $max characters');
        return Semantics(
          label: semantics,
          child: ExcludeSemantics(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: atLimit ? 1 : 0),
              duration: duration,
              builder: (context, t, child) => Transform.scale(
                scale: 1 + 0.08 * math.sin(t * math.pi),
                child: child,
              ),
              child: AnimatedDefaultTextStyle(
                duration: duration,
                style: style.counterStyle.copyWith(
                  color: atLimit ? style.errorColor : null,
                ),
                child: Text(text),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The common frame of every field.
class FieldChrome extends StatelessWidget {
  /// Creates the frame.
  const FieldChrome({
    super.key,
    required this.style,
    required this.motion,
    required this.states,
    required this.input,
    this.labelAbove,
    this.message,
    this.counter,
    this.below,
    this.shakerKey,
    this.onHoverChanged,
    this.animateSize = false,
    this.expands = false,
    this.decorateSurface = true,
    this.width,
    this.isFullWidth = true,
    this.padding,
  });

  /// Whether the glass backdrop and gradient stroke of those variants are
  /// drawn around [input]. Fields that draw several surfaces themselves
  /// (such as code cells) set it to false.
  final bool decorateSurface;

  /// The resolved style.
  final ResolvedFieldStyle style;

  /// The resolved motion.
  final ResolvedFieldMotion motion;

  /// The active states.
  final Set<TapformFieldState> states;

  /// Whether the surface fills the available height.
  final bool expands;

  /// The decorated input (a `TextField` or `InputDecorator`).
  final Widget input;

  /// A label shown above the surface.
  final Widget? labelAbove;

  /// The message under the surface.
  final FieldMessage? message;

  /// The counter under the surface.
  final Widget? counter;

  /// Extra content under the message, such as a strength meter.
  final Widget? below;

  /// Key of the shaker, to shake the surface.
  final GlobalKey<FieldShakerState>? shakerKey;

  /// Called when a mouse enters or leaves the surface.
  final ValueChanged<bool>? onHoverChanged;

  /// Whether size changes of the surface animate (multi-line growth).
  final bool animateSize;

  /// A fixed width.
  final double? width;

  /// Whether the field fills the available width. When false and [width]
  /// is null, the field is at most 320 logical pixels wide.
  final bool isFullWidth;

  /// Padding around the whole field.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final disabled = states.contains(TapformFieldState.disabled);
    var surface = input;
    if (decorateSurface && style.variant == TapformTextFieldVariant.glass) {
      surface = Stack(
        children: [
          Positioned.fill(
            child: FieldGlassBackdrop(
              style: style,
              focused: states.contains(TapformFieldState.focused),
              disabled: disabled,
              duration: motion.duration,
            ),
          ),
          surface,
        ],
      );
    }
    if (decorateSurface && style.variant == TapformTextFieldVariant.gradient) {
      final solid = disabled ||
          states.contains(TapformFieldState.error) ||
          states.contains(TapformFieldState.warning) ||
          states.contains(TapformFieldState.success) ||
          style.borderGradient == null;
      surface = FieldGradientStroke(
        shape: style.shape,
        gradient:
            solid ? solidGradient(style.borderColor) : style.borderGradient!,
        width: style.borderWidth,
        rotate: motion.animateGradient &&
            !solid &&
            states.contains(TapformFieldState.focused),
        cycle: motion.gradientCycle,
        duration: motion.duration,
        child: surface,
      );
    }
    if (animateSize && motion.animate) {
      surface = AnimatedSize(
        duration: motion.duration,
        curve: motion.curve,
        alignment: AlignmentDirectional.topStart,
        child: surface,
      );
    }
    final onHover = onHoverChanged;
    if (onHover != null) {
      surface = MouseRegion(
        onEnter: (_) => onHover(true),
        onExit: (_) => onHover(false),
        child: surface,
      );
    }
    surface = FieldShaker(key: shakerKey, child: surface);
    if (style.tapTargetSize == MaterialTapTargetSize.padded &&
        style.minHeight < kMinInteractiveDimension) {
      surface = FieldTapTarget(
        minHeight: kMinInteractiveDimension,
        child: surface,
      );
    }

    if (expands) surface = Expanded(child: surface);
    final showSupporting = message != null || counter != null;
    Widget result = Column(
      mainAxisSize: expands ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (labelAbove != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: DefaultTextStyle.merge(
              style: style.labelStyle,
              child: labelAbove!,
            ),
          ),
        surface,
        if (showSupporting)
          FieldSupportingText(
            style: style,
            message: message,
            counter: counter,
            duration: motion.duration,
          ),
        if (below != null) below!,
      ],
    );
    if (width != null) {
      result = SizedBox(width: width, child: result);
    } else if (!isFullWidth) {
      result = ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: result,
      );
    }
    if (padding != null) result = Padding(padding: padding!, child: result);
    return result;
  }
}
