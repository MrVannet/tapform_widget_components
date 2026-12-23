import 'package:flutter/widgets.dart';

/// Scales [child] to [pressedScale] while [states] contains
/// [WidgetState.pressed]. Internal.
///
/// Only this widget rebuilds on press; the button itself does not. With a
/// [pressedScale] of 1 or a zero [duration] it never animates, but it stays
/// in the tree so toggling motion settings does not rebuild the button's
/// state.
class PressScale extends StatefulWidget {
  /// Creates a press-scale wrapper.
  const PressScale({
    super.key,
    required this.states,
    required this.pressedScale,
    required this.duration,
    required this.curve,
    required this.child,
  });

  /// The button's interaction states.
  final WidgetStatesController states;

  /// Scale while pressed.
  final double pressedScale;

  /// Duration of the scale change.
  final Duration duration;

  /// Curve of the scale change.
  final Curve curve;

  /// The button.
  final Widget child;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    widget.states.addListener(_handleStates);
    _pressed = _isPressed;
  }

  @override
  void didUpdateWidget(PressScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.states != widget.states) {
      oldWidget.states.removeListener(_handleStates);
      widget.states.addListener(_handleStates);
      _pressed = _isPressed;
    }
  }

  @override
  void dispose() {
    widget.states.removeListener(_handleStates);
    super.dispose();
  }

  bool get _isPressed =>
      widget.states.value.contains(WidgetState.pressed) &&
      !widget.states.value.contains(WidgetState.disabled);

  void _handleStates() {
    final pressed = _isPressed;
    if (pressed != _pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? widget.pressedScale : 1,
      duration: widget.duration,
      curve: widget.curve,
      child: widget.child,
    );
  }
}
