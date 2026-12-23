import 'package:flutter/material.dart';

/// A single line of text that scrolls sideways in a loop when it is too
/// wide for the space it gets, and stays still when it fits.
///
/// Each loop pauses at the start so the beginning can be read. With
/// reduced motion (the platform's "remove animations" setting) the text
/// does not move and ends with an ellipsis instead. Screen readers read the
/// whole text once.
class MarqueeText extends StatefulWidget {
  /// Creates scrolling text.
  const MarqueeText(
    this.text, {
    super.key,
    this.style,
    this.velocity = 40,
    this.gap = 48,
    this.pause = const Duration(seconds: 2),
  });

  /// The text to show.
  final String text;

  /// Text style; defaults to the ambient `DefaultTextStyle`.
  final TextStyle? style;

  /// Scrolling speed in logical pixels per second.
  final double velocity;

  /// Space between the end of the text and its next repetition.
  final double gap;

  /// How long the text rests at the start of each loop.
  final Duration pause;

  @override
  State<MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<MarqueeText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// The scroll distance the controller is running for; `null` when still.
  double? _distance;

  /// Starts, restarts or stops the loop after the current frame, because
  /// the distance is only known during layout.
  void _scheduleLoop(double? distance) {
    if (distance == _distance) return;
    _distance = distance;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _distance != distance) return;
      if (distance == null) {
        _controller
          ..stop()
          ..value = 0;
        return;
      }
      final travel = Duration(
        milliseconds: (distance / widget.velocity * 1000).round(),
      );
      _controller
        ..duration = widget.pause + travel
        ..repeat();
    });
  }

  @override
  void initState() {
    super.initState();
    // Created here, not lazily: a lazy controller first created in
    // dispose() would look up an ancestor of a deactivated element.
    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.merge(widget.style);
    if (MediaQuery.disableAnimationsOf(context)) {
      _scheduleLoop(null);
      return Text(
        widget.text,
        style: style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        final textWidth = painter.width;
        final textHeight = painter.height;
        painter.dispose();

        if (textWidth <= constraints.maxWidth) {
          _scheduleLoop(null);
          return Text(widget.text, style: style, maxLines: 1);
        }

        final distance = textWidth + widget.gap;
        _scheduleLoop(distance);
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final pauseShare = widget.pause.inMicroseconds /
            (widget.pause.inMicroseconds +
                distance / widget.velocity * Duration.microsecondsPerSecond);
        final progress = CurvedAnimation(
          parent: _controller,
          curve: Interval(pauseShare.clamp(0.0, 0.9), 1),
        );
        final line = Text(
          widget.text,
          style: style,
          maxLines: 1,
          softWrap: false,
        );
        return Semantics(
          label: widget.text,
          child: ExcludeSemantics(
            child: SizedBox(
              height: textHeight,
              child: ClipRect(
                child: OverflowBox(
                  maxWidth: double.infinity,
                  alignment: AlignmentDirectional.centerStart,
                  child: AnimatedBuilder(
                    animation: progress,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(
                        (rtl ? 1 : -1) * progress.value * distance,
                        0,
                      ),
                      child: child,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [line, SizedBox(width: widget.gap), line],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
