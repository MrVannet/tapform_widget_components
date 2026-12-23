import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/tapform_components_theme.dart';
import 'tapform_button.dart';
import 'tapform_button_motion.dart';
import 'tapform_button_style.dart';
import 'tapform_button_types.dart';

/// Formats a quantity for display.
typedef TapformQuantityFormatter = String Function(int value);

/// A control with decrement and increment buttons around a quantity.
///
/// The stepper is controlled: it shows [value] and reports changes through
/// [onChanged]; the caller stores the new value and rebuilds. When
/// [onChanged] is `null` the stepper is disabled.
///
/// Each press changes the value by [step], clamped to [min] and [max]. The
/// decrement button is disabled at [min] and the increment button at [max].
/// With [enableLongPress], holding a button repeats the change, faster after
/// a moment, until it is released or a limit is reached.
///
/// The buttons are `TapformButton.icon` buttons, so they follow the
/// `TapformButtonThemeData` and accept [buttonStyle], [variant], [shape]
/// and [size]. The value is announced by screen readers when it changes,
/// and each button has its own label.
///
/// ```dart
/// TapformQuantityStepper(
///   value: quantity,
///   min: 1,
///   max: 10,
///   onChanged: (value) => setState(() => quantity = value),
/// )
/// ```
class TapformQuantityStepper extends StatefulWidget {
  /// Creates a quantity stepper.
  ///
  /// [step] must be positive, [min] must not exceed [max], and [value] must
  /// lie within [min] and [max]. These are checked in debug builds; in
  /// release builds the displayed value is clamped.
  const TapformQuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max,
    this.step = 1,
    this.enableLongPress = true,
    this.formatter,
    this.size = TapformButtonSize.small,
    this.variant = TapformButtonVariant.tonal,
    this.shape,
    this.buttonStyle,
    this.motion,
    this.decrementIcon,
    this.incrementIcon,
    this.valueTextStyle,
    this.valueMinWidth = 40,
    this.spacing = 8,
    this.padding,
    this.decoration,
    this.semanticLabel = 'Quantity',
    this.decrementSemanticLabel = 'Decrease',
    this.incrementSemanticLabel = 'Increase',
  })  : assert(step > 0, 'step must be greater than 0.'),
        assert(max == null || min <= max, 'min must not exceed max.'),
        assert(value >= min, 'value must not be below min.'),
        assert(max == null || value <= max, 'value must not exceed max.');

  /// The current quantity.
  final int value;

  /// Called with the new quantity. When `null`, the stepper is disabled.
  final ValueChanged<int>? onChanged;

  /// The smallest allowed value.
  final int min;

  /// The largest allowed value, or `null` for no limit.
  final int? max;

  /// The amount added or removed per press. Must be positive.
  final int step;

  /// Whether holding a button repeats the change.
  final bool enableLongPress;

  /// Formats the value for display and for screen readers. Defaults to the
  /// plain integer.
  final TapformQuantityFormatter? formatter;

  /// The size of the two buttons.
  final TapformButtonSize size;

  /// The appearance of the two buttons.
  final TapformButtonVariant variant;

  /// The shape of the two buttons. Defaults to a circle.
  final TapformButtonShape? shape;

  /// Style overrides for the two buttons, for example colours and borders.
  final TapformButtonStyle? buttonStyle;

  /// Motion overrides for the two buttons and the value transition.
  final TapformButtonMotion? motion;

  /// Replaces the default remove icon.
  final Widget? decrementIcon;

  /// Replaces the default add icon.
  final Widget? incrementIcon;

  /// Text style of the value. Defaults to the theme's `titleMedium` with
  /// tabular figures, so the width does not jump between digits.
  final TextStyle? valueTextStyle;

  /// The minimum width of the value, so the buttons do not move as it
  /// changes.
  final double valueMinWidth;

  /// The gap between the buttons and the value.
  final double spacing;

  /// Padding inside [decoration].
  final EdgeInsetsGeometry? padding;

  /// A decoration around the whole stepper, for example a border and
  /// background.
  final Decoration? decoration;

  /// Screen-reader label of the value.
  final String semanticLabel;

  /// Screen-reader label of the decrement button.
  final String decrementSemanticLabel;

  /// Screen-reader label of the increment button.
  final String incrementSemanticLabel;

  @override
  State<TapformQuantityStepper> createState() => _TapformQuantityStepperState();
}

class _TapformQuantityStepperState extends State<TapformQuantityStepper> {
  static const Duration _repeatInterval = Duration(milliseconds: 120);
  static const Duration _fastRepeatInterval = Duration(milliseconds: 50);
  static const int _ticksBeforeFast = 8;

  Timer? _repeat;
  int _ticks = 0;
  int? _lastReported;
  int _direction = 0;

  int get _current => _clamp(_lastReported ?? widget.value);

  int _clamp(int value) {
    final max = widget.max;
    if (value < widget.min) return widget.min;
    if (max != null && value > max) return max;
    return value;
  }

  bool get _canDecrement => widget.onChanged != null && _current > widget.min;

  bool get _canIncrement {
    final max = widget.max;
    return widget.onChanged != null && (max == null || _current < max);
  }

  @override
  void didUpdateWidget(TapformQuantityStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) _lastReported = null;
    if (widget.onChanged == null) _stopRepeat();
  }

  @override
  void dispose() {
    _stopRepeat();
    super.dispose();
  }

  /// Changes the value by one step in [direction] (-1 or 1). Returns
  /// whether it changed.
  bool _change(int direction) {
    final onChanged = widget.onChanged;
    if (onChanged == null) return false;
    final current = _current;
    final next = _clamp(current + direction * widget.step);
    if (next == current) return false;
    _direction = direction;
    _lastReported = next;
    onChanged(next);
    return true;
  }

  void _startRepeat(int direction) {
    _stopRepeat();
    if (!_change(direction)) return;
    _ticks = 0;
    _repeat = Timer.periodic(_repeatInterval, (_) => _tick(direction));
  }

  void _tick(int direction) {
    if (!mounted || !_change(direction)) {
      _stopRepeat();
      return;
    }
    _ticks++;
    if (_ticks == _ticksBeforeFast) {
      _repeat?.cancel();
      _repeat = Timer.periodic(_fastRepeatInterval, (_) => _tick(direction));
    }
  }

  void _stopRepeat() {
    _repeat?.cancel();
    _repeat = null;
  }

  Widget _button({
    required int direction,
    required bool enabled,
    required Widget icon,
    required String label,
  }) {
    final button = TapformButton.icon(
      icon: icon,
      semanticLabel: label,
      variant: widget.variant,
      size: widget.size,
      shape: widget.shape ?? TapformButtonShape.circle,
      style: widget.buttonStyle,
      motion: widget.motion,
      onPressed: enabled
          ? () {
              _change(direction);
            }
          : null,
      onLongPress: enabled && widget.enableLongPress
          ? () => _startRepeat(direction)
          : null,
    );
    if (!widget.enableLongPress) return button;
    return Listener(
      onPointerUp: (_) => _stopRepeat(),
      onPointerCancel: (_) => _stopRepeat(),
      child: button,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final components = TapformComponentsTheme.of(context);
    final motion = const TapformButtonMotion()
        .merge(components.button?.motion)
        .merge(widget.motion);
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final animate = (motion.enableAnimation ?? true) && !reduce;
    final duration = animate
        ? (motion.duration ?? components.effectiveAnimationDuration(context))
        : Duration.zero;
    final curve = motion.curve ?? components.effectiveAnimationCurve;

    final value = _clamp(widget.value);
    final text = widget.formatter?.call(value) ?? '$value';
    final enabled = widget.onChanged != null;
    final baseStyle = theme.textTheme.titleMedium ?? const TextStyle();
    final textStyle = baseStyle.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
      color: enabled
          ? null
          : theme.colorScheme.onSurface.withValues(
              alpha: 0.38,
            ),
    ).merge(widget.valueTextStyle);

    final valueView = Semantics(
      label: widget.semanticLabel,
      value: text,
      liveRegion: true,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: widget.valueMinWidth),
          child: AnimatedSwitcher(
            duration: duration,
            switchInCurve: curve,
            switchOutCurve: curve,
            transitionBuilder: (child, animation) {
              final incoming = child.key == ValueKey(text);
              final from = (incoming ? 0.5 : -0.5) * _direction;
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(
                    begin: Offset(0, from),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Text(
              text,
              key: ValueKey(text),
              style: textStyle,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );

    Widget result = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _button(
          direction: -1,
          enabled: _canDecrement,
          icon: widget.decrementIcon ?? const Icon(Icons.remove),
          label: widget.decrementSemanticLabel,
        ),
        SizedBox(width: widget.spacing),
        Flexible(child: valueView),
        SizedBox(width: widget.spacing),
        _button(
          direction: 1,
          enabled: _canIncrement,
          icon: widget.incrementIcon ?? const Icon(Icons.add),
          label: widget.incrementSemanticLabel,
        ),
      ],
    );
    final padding = widget.padding;
    if (padding != null) result = Padding(padding: padding, child: result);
    final decoration = widget.decoration;
    if (decoration != null) {
      result = DecoratedBox(decoration: decoration, child: result);
    }
    return result;
  }
}
