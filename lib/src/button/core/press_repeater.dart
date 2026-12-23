import 'dart:async';

/// Repeats an action while a button is held, faster after a moment.
/// Internal.
///
/// [start] runs the step once at once and then every [interval]; after
/// [ticksBeforeFast] repeats it runs every [fastInterval]. Repetition stops
/// when the step returns false (for example at a limit), or when [stop] or
/// [dispose] is called (on pointer up or cancel, when the control is
/// disabled and when its state is disposed).
class PressRepeater {
  /// Creates a repeater.
  PressRepeater({
    this.interval = const Duration(milliseconds: 120),
    this.fastInterval = const Duration(milliseconds: 50),
    this.ticksBeforeFast = 8,
  });

  /// Time between repeats at first.
  final Duration interval;

  /// Time between repeats once fast.
  final Duration fastInterval;

  /// Repeats before switching to [fastInterval].
  final int ticksBeforeFast;

  Timer? _timer;
  int _ticks = 0;

  /// Whether a repetition is running.
  bool get isActive => _timer != null;

  /// Runs [step] once and, when it returns true, keeps running it until it
  /// returns false or [stop] is called. Stops any running repetition first.
  void start(bool Function() step) {
    stop();
    if (!step()) return;
    _ticks = 0;
    _timer = Timer.periodic(interval, (_) => _tick(step));
  }

  void _tick(bool Function() step) {
    if (!step()) {
      stop();
      return;
    }
    _ticks++;
    if (_ticks == ticksBeforeFast) {
      _timer?.cancel();
      _timer = Timer.periodic(fastInterval, (_) => _tick(step));
    }
  }

  /// Stops the repetition.
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Stops the repetition for good.
  void dispose() => stop();
}
