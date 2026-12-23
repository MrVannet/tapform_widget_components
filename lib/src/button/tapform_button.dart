import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/tapform_components_theme.dart';
import 'button_size_tokens.dart';
import 'button_style_adapter.dart';
import 'core/button_content.dart';
import 'core/button_shape.dart';
import 'motion/press_scale.dart';
import 'painting/button_backgrounds.dart';
import 'tapform_button_motion.dart';
import 'tapform_button_style.dart';
import 'tapform_button_theme.dart';
import 'tapform_button_types.dart';
import 'tapform_glass_style.dart';

/// Called with an error thrown by a button's `onPressed` callback.
typedef TapformErrorCallback = void Function(
    Object error, StackTrace stackTrace);

/// A themeable button with built-in handling of asynchronous actions.
///
/// Every button type is the same widget with a different appearance
/// ([TapformButtonVariant]), shape ([TapformButtonShape]) and size
/// ([TapformButtonSize]); the named constructors are shortcuts:
///
/// | Constructor | Appearance |
/// |---|---|
/// | [TapformButton.primary] (or the default constructor) | solid |
/// | [TapformButton.tonal] | soft, theme-derived fill |
/// | [TapformButton.outlined] | transparent with a border |
/// | [TapformButton.text] | transparent, no border |
/// | [TapformButton.pill] | any appearance, with a pill shape |
/// | [TapformButton.gradient] | a [Gradient] fill |
/// | [TapformButton.glass] | translucent, blurred glass |
/// | [TapformButton.icon] | icon only, any appearance |
/// | [TapformButton.loading] | loading state controlled by the caller |
///
/// **Actions.** [onPressed] may be synchronous or return a [Future]. While a
/// returned future is pending, the button shows a loading indicator and
/// ignores further presses, so an action can't be submitted twice. Any
/// returned future counts, including one from `Navigator.push`, which
/// completes only when the pushed route is popped; write
/// `onPressed: () { Navigator.push(...); }` to avoid a loading state there.
///
/// If [onPressed] throws, synchronously or asynchronously, the error is
/// passed to [onError], or reported with [FlutterError.reportError] when
/// [onError] is `null`. Errors are never silently swallowed. The loading
/// state always ends when the action finishes, and the button is safe to
/// remove while an action is still running.
///
/// **Styling** is resolved per property, with later layers winning; see
/// [TapformButtonThemeData] for the full order. Unset properties fall back
/// to the app's Material button theme and the `ColorScheme`, so light and
/// dark mode work without configuration.
///
/// **Motion.** The button scales down slightly while pressed and animates
/// colour, border and elevation changes; see [TapformButtonMotion]. Motion
/// is off when the platform asks to reduce it.
///
/// **Accessibility.** The interactive area is at least 48×48 on every
/// platform by default. While focused, the button draws a 2-pixel ring in
/// its foreground colour. Loading is announced as the button's value.
///
/// ```dart
/// TapformButton.primary(
///   label: 'Save',
///   leadingIcon: const Icon(Icons.save),
///   onPressed: () async => repository.save(),
///   onError: (error, stack) => showError(error),
/// )
/// ```
class TapformButton extends StatefulWidget {
  /// Creates a button with a text [label] or a custom [child] and any
  /// appearance.
  ///
  /// Exactly one of [label] and [child] must be provided. Use
  /// [TapformButton.icon] for icon-only buttons.
  const TapformButton({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.label,
    this.child,
    this.leadingIcon,
    this.trailingIcon,
    this.variant = TapformButtonVariant.primary,
    this.customVariant,
    this.size = TapformButtonSize.medium,
    this.shape,
    this.gradient,
    this.animateGradient = false,
    this.glass,
    this.isLoading,
    this.loadingWidget,
    this.loadingText,
    this.loadingSemanticLabel,
    this.onError,
    this.isFullWidth = false,
    this.style,
    this.motion,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.enableFeedback,
    this.mouseCursor,
  })  : icon = null,
        tooltip = null,
        assert(
          (label == null) != (child == null),
          'Provide exactly one of label or child.',
        );

  /// Creates a solid, high-emphasis button
  /// ([TapformButtonVariant.primary]).
  ///
  /// Its shape follows the theme; set [shape] or
  /// [TapformButtonStyle.borderRadius] (including `0`) to change it.
  const TapformButton.primary({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.label,
    this.child,
    this.leadingIcon,
    this.trailingIcon,
    this.customVariant,
    this.size = TapformButtonSize.medium,
    this.shape,
    this.isLoading,
    this.loadingWidget,
    this.loadingText,
    this.loadingSemanticLabel,
    this.onError,
    this.isFullWidth = false,
    this.style,
    this.motion,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.enableFeedback,
    this.mouseCursor,
  })  : variant = TapformButtonVariant.primary,
        icon = null,
        tooltip = null,
        gradient = null,
        animateGradient = false,
        glass = null,
        assert(
          (label == null) != (child == null),
          'Provide exactly one of label or child.',
        );

  /// Creates a soft button filled with a theme-derived tonal colour
  /// ([TapformButtonVariant.tonal]). Use
  /// [TapformButtonStyle.backgroundOpacity] to soften it further.
  const TapformButton.tonal({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.label,
    this.child,
    this.leadingIcon,
    this.trailingIcon,
    this.customVariant,
    this.size = TapformButtonSize.medium,
    this.shape,
    this.isLoading,
    this.loadingWidget,
    this.loadingText,
    this.loadingSemanticLabel,
    this.onError,
    this.isFullWidth = false,
    this.style,
    this.motion,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.enableFeedback,
    this.mouseCursor,
  })  : variant = TapformButtonVariant.tonal,
        icon = null,
        tooltip = null,
        gradient = null,
        animateGradient = false,
        glass = null,
        assert(
          (label == null) != (child == null),
          'Provide exactly one of label or child.',
        );

  /// Creates a transparent button with a border
  /// ([TapformButtonVariant.outlined]). Set
  /// [TapformButtonStyle.borderColor] and [TapformButtonStyle.borderWidth]
  /// to change the border.
  const TapformButton.outlined({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.label,
    this.child,
    this.leadingIcon,
    this.trailingIcon,
    this.customVariant,
    this.size = TapformButtonSize.medium,
    this.shape,
    this.isLoading,
    this.loadingWidget,
    this.loadingText,
    this.loadingSemanticLabel,
    this.onError,
    this.isFullWidth = false,
    this.style,
    this.motion,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.enableFeedback,
    this.mouseCursor,
  })  : variant = TapformButtonVariant.outlined,
        icon = null,
        tooltip = null,
        gradient = null,
        animateGradient = false,
        glass = null,
        assert(
          (label == null) != (child == null),
          'Provide exactly one of label or child.',
        );

  /// Creates a transparent, low-emphasis button without a border
  /// ([TapformButtonVariant.text]).
  const TapformButton.text({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.label,
    this.child,
    this.leadingIcon,
    this.trailingIcon,
    this.customVariant,
    this.size = TapformButtonSize.medium,
    this.shape,
    this.isLoading,
    this.loadingWidget,
    this.loadingText,
    this.loadingSemanticLabel,
    this.onError,
    this.isFullWidth = false,
    this.style,
    this.motion,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.enableFeedback,
    this.mouseCursor,
  })  : variant = TapformButtonVariant.text,
        icon = null,
        tooltip = null,
        gradient = null,
        animateGradient = false,
        glass = null,
        assert(
          (label == null) != (child == null),
          'Provide exactly one of label or child.',
        );

  /// Creates a pill-shaped button ([TapformButtonShape.stadium]) with any
  /// appearance: solid, tonal, outlined, text, gradient or glass.
  ///
  /// Change the height and padding with [size] or [style].
  const TapformButton.pill({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.label,
    this.child,
    this.leadingIcon,
    this.trailingIcon,
    this.variant = TapformButtonVariant.primary,
    this.customVariant,
    this.size = TapformButtonSize.medium,
    this.gradient,
    this.animateGradient = false,
    this.glass,
    this.isLoading,
    this.loadingWidget,
    this.loadingText,
    this.loadingSemanticLabel,
    this.onError,
    this.isFullWidth = false,
    this.style,
    this.motion,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.enableFeedback,
    this.mouseCursor,
  })  : shape = TapformButtonShape.stadium,
        icon = null,
        tooltip = null,
        assert(
          (label == null) != (child == null),
          'Provide exactly one of label or child.',
        );

  /// Creates a button filled with a [Gradient]
  /// ([TapformButtonVariant.gradient]).
  ///
  /// [gradient] may be any [LinearGradient], [RadialGradient] or
  /// [SweepGradient]; it defaults to the theme's primary to tertiary
  /// colours. Unless a foreground colour is set, the label is white or
  /// near-black, whichever contrasts better with every gradient colour. In
  /// debug builds, a warning is printed when the foreground contrast falls
  /// below 4.5:1 against any gradient colour.
  ///
  /// With [animateGradient], the gradient slowly rotates (one turn every
  /// four seconds). The animation stops when the platform asks to reduce
  /// motion and while the button is disabled. A radial gradient centred on
  /// the button does not visibly change when rotated.
  const TapformButton.gradient({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.label,
    this.child,
    this.leadingIcon,
    this.trailingIcon,
    this.gradient,
    this.animateGradient = false,
    this.customVariant,
    this.size = TapformButtonSize.medium,
    this.shape,
    this.isLoading,
    this.loadingWidget,
    this.loadingText,
    this.loadingSemanticLabel,
    this.onError,
    this.isFullWidth = false,
    this.style,
    this.motion,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.enableFeedback,
    this.mouseCursor,
  })  : variant = TapformButtonVariant.gradient,
        icon = null,
        tooltip = null,
        glass = null,
        assert(
          (label == null) != (child == null),
          'Provide exactly one of label or child.',
        );

  /// Creates a translucent glass button ([TapformButtonVariant.glass]).
  ///
  /// See [TapformGlassStyle] for the settings, the opaque fallback and the
  /// performance cost. The glass look is most visible over imagery or
  /// colourful content.
  const TapformButton.glass({
    super.key,
    required this.onPressed,
    this.onLongPress,
    this.label,
    this.child,
    this.leadingIcon,
    this.trailingIcon,
    this.glass,
    this.customVariant,
    this.size = TapformButtonSize.medium,
    this.shape,
    this.isLoading,
    this.loadingWidget,
    this.loadingText,
    this.loadingSemanticLabel,
    this.onError,
    this.isFullWidth = false,
    this.style,
    this.motion,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.enableFeedback,
    this.mouseCursor,
  })  : variant = TapformButtonVariant.glass,
        icon = null,
        tooltip = null,
        gradient = null,
        animateGradient = false,
        assert(
          (label == null) != (child == null),
          'Provide exactly one of label or child.',
        );

  /// Creates an icon-only button.
  ///
  /// [semanticLabel] is required because an icon alone is not accessible to
  /// screen-reader users. [tooltip], if given, is shown on hover and
  /// long-press. The default [variant] is [TapformButtonVariant.text], a
  /// transparent icon button; the default [shape] is a circle. The visual
  /// size follows [size]; the interactive area stays at least 48×48.
  const TapformButton.icon({
    super.key,
    required this.onPressed,
    required Widget this.icon,
    required String this.semanticLabel,
    this.onLongPress,
    this.tooltip,
    this.variant = TapformButtonVariant.text,
    this.customVariant,
    this.size = TapformButtonSize.medium,
    this.shape,
    this.gradient,
    this.animateGradient = false,
    this.glass,
    this.isLoading,
    this.loadingWidget,
    this.loadingSemanticLabel,
    this.onError,
    this.style,
    this.motion,
    this.focusNode,
    this.autofocus = false,
    this.enableFeedback,
    this.mouseCursor,
  })  : label = null,
        child = null,
        leadingIcon = null,
        trailingIcon = null,
        loadingText = null,
        isFullWidth = false;

  /// Creates a button whose loading state is controlled by the caller.
  ///
  /// The same as the default constructor with a required [isLoading]: while
  /// it is `true` the button shows [loadingWidget] (by default a progress
  /// indicator) and [loadingText], ignores presses and announces the
  /// loading state. The button keeps its size in both states. Every other
  /// constructor also accepts [isLoading].
  const TapformButton.loading({
    super.key,
    required bool this.isLoading,
    required this.onPressed,
    this.onLongPress,
    this.label,
    this.child,
    this.leadingIcon,
    this.trailingIcon,
    this.loadingWidget,
    this.loadingText,
    this.loadingSemanticLabel,
    this.variant = TapformButtonVariant.primary,
    this.customVariant,
    this.size = TapformButtonSize.medium,
    this.shape,
    this.gradient,
    this.animateGradient = false,
    this.glass,
    this.onError,
    this.isFullWidth = false,
    this.style,
    this.motion,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.enableFeedback,
    this.mouseCursor,
  })  : icon = null,
        tooltip = null,
        assert(
          (label == null) != (child == null),
          'Provide exactly one of label or child.',
        );

  /// Called when the button is activated by tap, keyboard or an
  /// accessibility action. May return a [Future]; the button shows a
  /// loading state until it completes.
  ///
  /// When both this and [onLongPress] are `null`, the button is disabled.
  final FutureOr<void> Function()? onPressed;

  /// Called when the button is long-pressed. Ignored while the button is
  /// loading.
  final VoidCallback? onLongPress;

  /// The text label. Mutually exclusive with [child].
  final String? label;

  /// Custom content. Mutually exclusive with [label].
  final Widget? child;

  /// The icon of an icon-only button created with [TapformButton.icon].
  final Widget? icon;

  /// The appearance.
  final TapformButtonVariant variant;

  /// The name of a style registered in
  /// [TapformButtonThemeData.customVariants], applied over [variant]'s
  /// theme style.
  ///
  /// An unknown name fails an assertion in debug builds and is ignored in
  /// release builds.
  final String? customVariant;

  /// The size.
  final TapformButtonSize size;

  /// The geometry. Wins over the theme; [style] wins over it.
  final TapformButtonShape? shape;

  /// The fill of a [TapformButtonVariant.gradient] button. Wins over the
  /// theme's [TapformButtonStyle.gradient]; [style] wins over it.
  final Gradient? gradient;

  /// Whether the gradient of a [TapformButtonVariant.gradient] button slowly
  /// rotates. Off when the platform asks to reduce motion.
  final bool animateGradient;

  /// Settings of a [TapformButtonVariant.glass] button, merged over the
  /// theme's [TapformButtonStyle.glass]; [style] wins over them.
  final TapformGlassStyle? glass;

  /// An icon shown before the label.
  ///
  /// It sits next to the label unless [TapformButtonStyle.iconPosition] is
  /// [TapformIconPosition.edges], which pins it to the start edge of a
  /// full-width or fixed-width button.
  final Widget? leadingIcon;

  /// An icon shown after the label.
  ///
  /// It sits next to the label unless [TapformButtonStyle.iconPosition] is
  /// [TapformIconPosition.edges], which pins it to the end edge of a
  /// full-width or fixed-width button.
  final Widget? trailingIcon;

  /// Controls the loading state from outside.
  ///
  /// When `null`, the button shows loading while a [Future] returned by
  /// [onPressed] is pending. When `true`, the button shows loading and
  /// ignores presses. When `false`, no indicator is shown, but presses are
  /// still ignored while the button's own action is running.
  final bool? isLoading;

  /// Replaces the default progress indicator while loading.
  final Widget? loadingWidget;

  /// Text shown next to the indicator while loading, such as "Saving…".
  /// The button is sized for both its label and this text, so it does not
  /// change size when loading starts.
  final String? loadingText;

  /// Announced by screen readers while the button is loading. Defaults to
  /// [loadingText], or "Loading".
  final String? loadingSemanticLabel;

  /// Receives errors thrown by [onPressed]. When `null`, errors are reported
  /// with [FlutterError.reportError].
  ///
  /// Called even if the button was removed from the tree while the action
  /// was running.
  final TapformErrorCallback? onError;

  /// Whether the button fills the available width.
  ///
  /// Requires a bounded width; inside a `Row`, also wrap the button in
  /// `Expanded`.
  final bool isFullWidth;

  /// Per-property overrides that win over every theme layer.
  final TapformButtonStyle? style;

  /// Motion overrides that win over the theme's motion settings.
  final TapformButtonMotion? motion;

  /// The label announced by screen readers. Defaults to [label]. Required
  /// for icon-only buttons.
  final String? semanticLabel;

  /// The tooltip of an icon-only button.
  final String? tooltip;

  /// An optional focus node. The caller owns it; the button never disposes
  /// it.
  final FocusNode? focusNode;

  /// Whether the button requests focus when first built.
  final bool autofocus;

  /// Whether the platform's acoustic and haptic tap feedback is used (the
  /// Material default, mainly on Android). See also
  /// [TapformButtonMotion.enableHapticFeedback].
  final bool? enableFeedback;

  /// The mouse cursor over the enabled button. Disabled buttons show the
  /// basic cursor and loading buttons a progress cursor.
  final MouseCursor? mouseCursor;

  bool get _iconOnly => icon != null;

  @override
  State<TapformButton> createState() => _TapformButtonState();
}

/// Motion settings with every value resolved. Internal.
typedef _Motion = ({
  Duration duration,
  Curve curve,
  double pressScale,
  bool animate,
  bool haptics,
});

class _TapformButtonState extends State<TapformButton>
    with TickerProviderStateMixin {
  final WidgetStatesController _states = WidgetStatesController();
  AnimationController? _gradientRotation;
  bool _inFlight = false;
  bool _contrastWarned = false;

  bool get _busy => _inFlight || widget.isLoading == true;

  bool get _enabled => widget.onPressed != null || widget.onLongPress != null;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncGradientAnimation();
  }

  @override
  void didUpdateWidget(TapformButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncGradientAnimation();
  }

  @override
  void dispose() {
    _gradientRotation?.dispose();
    _states.dispose();
    super.dispose();
  }

  _Motion _resolveMotion(TapformComponentsTheme components) {
    final m = const TapformButtonMotion()
        .merge(components.button?.motion)
        .merge(widget.motion);
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final animate = (m.enableAnimation ?? true) && !reduce;
    return (
      duration: animate
          ? (m.duration ??
              components.animationDuration ??
              TapformComponentsTheme.defaultAnimationDuration)
          : Duration.zero,
      curve: m.curve ?? components.effectiveAnimationCurve,
      pressScale: animate ? (m.pressScale ?? 0.96) : 1.0,
      animate: animate,
      haptics: m.enableHapticFeedback ?? false,
    );
  }

  void _syncGradientAnimation() {
    final shouldAnimate = widget.animateGradient &&
        widget.variant == TapformButtonVariant.gradient &&
        _enabled &&
        _resolveMotion(TapformComponentsTheme.of(context)).animate;
    if (shouldAnimate && _gradientRotation == null) {
      _gradientRotation = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 4),
      )..repeat();
    } else if (!shouldAnimate && _gradientRotation != null) {
      _gradientRotation!.dispose();
      _gradientRotation = null;
    }
  }

  void _handlePressed() => unawaited(_run());

  void _handleLongPress() {
    if (_busy) return;
    if (_resolveMotion(TapformComponentsTheme.of(context)).haptics) {
      unawaited(HapticFeedback.mediumImpact());
    }
    widget.onLongPress?.call();
  }

  Future<void> _run() async {
    final callback = widget.onPressed;
    if (callback == null || _busy) return;
    if (_resolveMotion(TapformComponentsTheme.of(context)).haptics) {
      unawaited(HapticFeedback.lightImpact());
    }

    final FutureOr<void> result;
    try {
      result = callback();
    } catch (error, stackTrace) {
      _reportError(error, stackTrace);
      return;
    }
    if (result is! Future) return;

    setState(() => _inFlight = true);
    try {
      await result;
    } catch (error, stackTrace) {
      _reportError(error, stackTrace);
    } finally {
      if (mounted) {
        setState(() => _inFlight = false);
      } else {
        _inFlight = false;
      }
    }
  }

  void _reportError(Object error, StackTrace stackTrace) {
    final onError = widget.onError;
    if (onError != null) {
      onError(error, stackTrace);
      return;
    }
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'tapform_widget_components',
        context: ErrorDescription('while running TapformButton.onPressed'),
      ),
    );
  }

  TapformButtonStyle _resolveStyle(
    ThemeData theme,
    TapformButtonThemeData? buttonTheme,
  ) {
    var style = buttonSizeTokens(
      widget.size,
      theme.textTheme,
      iconOnly: widget._iconOnly,
    )
        .merge(buttonTheme?.style)
        .merge(buttonTheme?.sizes[widget.size])
        .merge(buttonTheme?.variants[widget.variant]);
    final name = widget.customVariant;
    if (name != null) {
      final custom = buttonTheme?.customVariants[name];
      assert(
        custom != null,
        'Unknown custom button variant "$name". Register it in '
        'TapformButtonThemeData.customVariants.',
      );
      style = style.merge(custom);
    }
    return style
        .merge(
          TapformButtonStyle(
            shape: widget.shape,
            gradient: widget.gradient,
            glass: widget.glass,
          ),
        )
        .merge(widget.style);
  }

  /// The foreground colour Material would use for [variant] when the style
  /// sets none, honouring the app's button themes.
  Color _materialForeground(BuildContext context, ThemeData theme) {
    final scheme = theme.colorScheme;
    const enabled = <WidgetState>{};
    if (widget._iconOnly) {
      return IconButtonTheme.of(context)
              .style
              ?.foregroundColor
              ?.resolve(enabled) ??
          switch (widget.variant) {
            TapformButtonVariant.primary => scheme.onPrimary,
            TapformButtonVariant.tonal => scheme.onSecondaryContainer,
            _ => scheme.onSurfaceVariant,
          };
    }
    return switch (widget.variant) {
      TapformButtonVariant.primary ||
      TapformButtonVariant.gradient ||
      TapformButtonVariant.glass =>
        FilledButtonTheme.of(context)
                .style
                ?.foregroundColor
                ?.resolve(enabled) ??
            scheme.onPrimary,
      TapformButtonVariant.tonal => FilledButtonTheme.of(context)
              .style
              ?.foregroundColor
              ?.resolve(enabled) ??
          scheme.onSecondaryContainer,
      TapformButtonVariant.outlined => OutlinedButtonTheme.of(context)
              .style
              ?.foregroundColor
              ?.resolve(enabled) ??
          scheme.primary,
      TapformButtonVariant.text =>
        TextButtonTheme.of(context).style?.foregroundColor?.resolve(enabled) ??
            scheme.primary,
    };
  }

  /// The shape used when a fill or shadow has to be drawn by the package
  /// and nothing configures the shape.
  OutlinedBorder _fallbackShape(BuildContext context) {
    if (widget._iconOnly) return const CircleBorder();
    final themed = switch (widget.variant) {
      TapformButtonVariant.outlined => OutlinedButtonTheme.of(context).style,
      TapformButtonVariant.text => TextButtonTheme.of(context).style,
      _ => FilledButtonTheme.of(context).style,
    };
    return themed?.shape?.resolve(const <WidgetState>{}) ??
        const StadiumBorder();
  }

  Gradient _defaultGradient(ColorScheme scheme) => LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: [scheme.primary, scheme.tertiary],
      );

  void _checkGradientContrast(Gradient gradient, Color foreground) {
    assert(() {
      if (_contrastWarned) return true;
      final ratio = minContrastOver(gradient, foreground);
      if (ratio < 4.5) {
        _contrastWarned = true;
        debugPrint(
          'TapformButton.gradient: the foreground colour has a contrast of '
          '${ratio.toStringAsFixed(2)}:1 against part of the gradient; '
          'normal text needs at least 4.5:1.',
        );
      }
      return true;
    }());
  }

  ButtonLayerBuilder? _backgroundBuilder({
    required TapformButtonStyle style,
    required ThemeData theme,
    required OutlinedBorder? shape,
    required Gradient? gradient,
  }) {
    final scheme = theme.colorScheme;
    final shadows = widget._iconOnly ? null : style.shadows;
    switch (widget.variant) {
      case TapformButtonVariant.gradient:
        final disabledColor = style.disabledBackgroundColor ??
            scheme.onSurface.withValues(alpha: 0.12);
        final rotation = _gradientRotation;
        return (context, states, child) {
          Widget paint(Gradient g, Widget? child) => gradientBackground(
                context: context,
                states: states,
                shape: shape!,
                gradient: g,
                disabledColor: disabledColor,
                shadows: shadows,
                child: child,
              );
          if (rotation == null) return paint(gradient!, child);
          return AnimatedBuilder(
            animation: rotation,
            builder: (context, child) => paint(
              withGradientTransform(
                gradient!,
                GradientRotation(rotation.value * 2 * math.pi),
              ),
              child,
            ),
            child: child,
          );
        };
      case TapformButtonVariant.glass:
        final glass = style.glass ?? const TapformGlassStyle();
        final dark = theme.brightness == Brightness.dark;
        final tint = glass.tint ?? scheme.surface;
        final opacity = glass.opacity ?? (dark ? 0.2 : 0.3);
        final highlight = glass.highlightColor ?? const Color(0xFFFFFFFF);
        final layers = GlassLayers(
          blurSigma: glass.blurSigma ?? 12,
          tint: tint.withValues(alpha: tint.a * opacity),
          highlightColor: highlight,
          borderGradient:
              glass.borderGradient ?? defaultGlassBorderGradient(highlight),
          innerShadowColor: glass.innerShadowColor,
          fallbackColor: glass.fallbackColor ?? scheme.surfaceContainerHigh,
          useFallback: (glass.useFallback ?? false) ||
              (MediaQuery.maybeHighContrastOf(context) ?? false),
        );
        return (context, states, child) => glassBackground(
              context: context,
              states: states,
              shape: shape!,
              glass: layers,
              shadows: shadows,
              child: child,
            );
      case TapformButtonVariant.primary:
      case TapformButtonVariant.tonal:
      case TapformButtonVariant.outlined:
      case TapformButtonVariant.text:
        if (shadows == null || shadows.isEmpty) return null;
        return (context, states, child) => withOuterShadows(
              context: context,
              shape: shape!,
              shadows: states.contains(WidgetState.disabled) ? null : shadows,
              child: child ?? const SizedBox.shrink(),
            );
    }
  }

  Widget _buildContent(TapformButtonStyle style) {
    final icon = widget.icon;
    if (icon != null) {
      return Semantics(
        label: widget.semanticLabel,
        child: ExcludeSemantics(child: icon),
      );
    }
    final textAlign = style.textAlign ?? TextAlign.center;
    Widget result = buildLabelRow(
      label: widget.child ?? Text(widget.label!, textAlign: textAlign),
      leading: widget.leadingIcon,
      trailing: widget.trailingIcon,
      spacing: style.iconSpacing ?? 8,
      // The content is only wider than its natural size, and its width only
      // known to be bounded, when the button's width is forced.
      atEdges: style.iconPosition == TapformIconPosition.edges &&
          (widget.isFullWidth || style.width != null),
      textAlign: textAlign,
    );
    if (widget.semanticLabel != null) {
      result = Semantics(
        label: widget.semanticLabel,
        excludeSemantics: true,
        child: result,
      );
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final components = TapformComponentsTheme.of(context);
    final motion = _resolveMotion(components);
    final style = _resolveStyle(theme, components.button);
    final variant = widget.variant;
    final customFill = variant == TapformButtonVariant.gradient ||
        variant == TapformButtonVariant.glass;
    final hasShadows =
        !widget._iconOnly && (style.shadows?.isNotEmpty ?? false);

    var shape = resolveButtonShape(style);
    if (shape == null && (customFill || hasShadows)) {
      shape = _fallbackShape(context);
    }

    final gradient = variant == TapformButtonVariant.gradient
        ? (style.gradient ?? _defaultGradient(scheme))
        : null;
    final Color? defaultForeground = switch (variant) {
      TapformButtonVariant.gradient => readableForegroundOver(gradient!),
      TapformButtonVariant.glass => scheme.onSurface,
      _ => null,
    };
    final foreground = style.foregroundColor ??
        defaultForeground ??
        _materialForeground(context, theme);
    if (gradient != null) _checkGradientContrast(gradient, foreground);

    final backgroundBuilder = _backgroundBuilder(
      style: style,
      theme: theme,
      shape: shape,
      gradient: gradient,
    );
    final loading = widget.isLoading ?? _inFlight;
    var materialStyle = toMaterialButtonStyle(
      style,
      variant: variant,
      shape: shape,
      colorScheme: scheme,
      foreground: foreground,
      // Icon-only buttons are drawn by the labelled Material classes, so
      // the IconButton foreground and overlay are passed in explicitly.
      defaultForeground: widget._iconOnly ? foreground : defaultForeground,
      defaultOverlay: widget._iconOnly ? foreground : null,
      defaultBackground: switch (variant) {
        TapformButtonVariant.primary => scheme.primary,
        TapformButtonVariant.tonal => scheme.secondaryContainer,
        _ => null,
      },
      loading: loading,
      animationDuration: motion.duration,
      customFill: customFill,
      backgroundBuilder: backgroundBuilder,
      mouseCursor: widget.mouseCursor,
      enableFeedback: widget.enableFeedback,
    );
    if (widget._iconOnly) {
      // Then the app's IconButtonTheme, then the IconButton circle.
      materialStyle = materialStyle
          .merge(IconButtonTheme.of(context).style)
          .merge(
              const ButtonStyle(shape: WidgetStatePropertyAll(CircleBorder())));
    }

    final content = LoadingContent(
      loading: loading,
      duration: motion.duration,
      curve: motion.curve,
      indicatorColor: style.loadingIndicatorColor ?? style.foregroundColor,
      indicatorSize: style.loadingIndicatorSize,
      loadingWidget: widget.loadingWidget,
      loadingText: widget.loadingText,
      spacing: style.iconSpacing ?? 8,
      semanticValue:
          widget.loadingSemanticLabel ?? widget.loadingText ?? 'Loading',
      child: _buildContent(style),
    );

    final VoidCallback? onPressed =
        widget.onPressed == null ? null : _handlePressed;
    final VoidCallback? onLongPress =
        widget.onLongPress == null ? null : _handleLongPress;
    // Custom shadows are painted outside the shape, so the Material must
    // not clip the background layer.
    final Clip? clip = backgroundBuilder == null ? null : Clip.none;

    // Icon-only buttons use the same Material classes as labelled ones:
    // IconButton only takes `statesController` and `onLongPress` from
    // Flutter 3.29, and the package supports 3.27.
    Widget button = switch (variant) {
      TapformButtonVariant.primary ||
      TapformButtonVariant.gradient ||
      TapformButtonVariant.glass =>
        FilledButton(
          onPressed: onPressed,
          onLongPress: onLongPress,
          style: materialStyle,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          statesController: _states,
          clipBehavior: clip,
          child: content,
        ),
      TapformButtonVariant.tonal => FilledButton.tonal(
          onPressed: onPressed,
          onLongPress: onLongPress,
          style: materialStyle,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          statesController: _states,
          clipBehavior: clip,
          child: content,
        ),
      TapformButtonVariant.outlined => OutlinedButton(
          onPressed: onPressed,
          onLongPress: onLongPress,
          style: materialStyle,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          statesController: _states,
          clipBehavior: clip,
          child: content,
        ),
      TapformButtonVariant.text => TextButton(
          onPressed: onPressed,
          onLongPress: onLongPress,
          style: materialStyle,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          statesController: _states,
          clipBehavior: clip,
          child: content,
        ),
    };
    final tooltip = widget.tooltip;
    if (tooltip != null) button = Tooltip(message: tooltip, child: button);

    final Widget result = PressScale(
      states: _states,
      pressedScale: motion.pressScale,
      duration: motion.duration,
      curve: motion.curve,
      child: button,
    );
    if (!widget.isFullWidth) return result;
    return SizedBox(width: double.infinity, child: result);
  }
}
