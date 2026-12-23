import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Lays out a label with optional leading and trailing icons. Internal.
///
/// The label is [Flexible], so it wraps instead of overflowing in narrow
/// layouts or at large text sizes. In right-to-left text the leading icon is
/// on the right.
///
/// With [atEdges] the row fills the available width (see [EdgeIconsRow]):
/// the icons go to the start and end edges and the label is placed between
/// them according to [textAlign].
Widget buildLabelRow({
  required Widget label,
  required Widget? leading,
  required Widget? trailing,
  required double spacing,
  bool atEdges = false,
  TextAlign textAlign = TextAlign.center,
}) {
  if (leading == null && trailing == null) return label;
  if (atEdges) {
    return EdgeIconsRow(
      spacing: spacing,
      labelAlignment: _labelAlignment(textAlign),
      leading: leading,
      label: label,
      trailing: trailing,
    );
  }
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (leading != null) ...[leading, SizedBox(width: spacing)],
      Flexible(child: label),
      if (trailing != null) ...[SizedBox(width: spacing), trailing],
    ],
  );
}

AlignmentGeometry _labelAlignment(TextAlign textAlign) => switch (textAlign) {
      TextAlign.start => AlignmentDirectional.centerStart,
      TextAlign.end => AlignmentDirectional.centerEnd,
      TextAlign.left => Alignment.centerLeft,
      TextAlign.right => Alignment.centerRight,
      TextAlign.center || TextAlign.justify => Alignment.center,
    };

/// Lays out [leading] at the start edge, [trailing] at the end edge and
/// [label] between them. Internal.
///
/// Fills a bounded width (and sizes to its content when the width is
/// unbounded). Both sides reserve the width of the wider icon plus
/// [spacing], so a centred label is centred on the whole row even when only
/// one icon is present. The label wraps within the remaining width.
class EdgeIconsRow extends MultiChildRenderObjectWidget {
  /// Creates the row.
  EdgeIconsRow({
    super.key,
    required this.spacing,
    required this.labelAlignment,
    required Widget? leading,
    required Widget label,
    required Widget? trailing,
  })  : hasLeading = leading != null,
        hasTrailing = trailing != null,
        super(
          children: [
            if (leading != null) leading,
            label,
            if (trailing != null) trailing,
          ],
        );

  /// Gap between each side and the label.
  final double spacing;

  /// Position of the label in the space between the sides.
  final AlignmentGeometry labelAlignment;

  /// Whether the first child is the leading icon.
  final bool hasLeading;

  /// Whether the last child is the trailing icon.
  final bool hasTrailing;

  @override
  RenderEdgeIconsRow createRenderObject(BuildContext context) =>
      RenderEdgeIconsRow(
        spacing: spacing,
        labelAlignment: labelAlignment,
        hasLeading: hasLeading,
        hasTrailing: hasTrailing,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderEdgeIconsRow renderObject,
  ) {
    renderObject
      ..spacing = spacing
      ..labelAlignment = labelAlignment
      ..hasLeading = hasLeading
      ..hasTrailing = hasTrailing
      ..textDirection = Directionality.of(context);
  }
}

/// Parent data of [RenderEdgeIconsRow] children. Internal.
class EdgeIconsRowParentData extends ContainerBoxParentData<RenderBox> {}

/// The render object of [EdgeIconsRow]. Internal.
class RenderEdgeIconsRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, EdgeIconsRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, EdgeIconsRowParentData> {
  /// Creates the render object.
  RenderEdgeIconsRow({
    required double spacing,
    required AlignmentGeometry labelAlignment,
    required bool hasLeading,
    required bool hasTrailing,
    required TextDirection textDirection,
  })  : _spacing = spacing,
        _labelAlignment = labelAlignment,
        _hasLeading = hasLeading,
        _hasTrailing = hasTrailing,
        _textDirection = textDirection;

  /// Gap between each side and the label.
  double get spacing => _spacing;
  double _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  /// Position of the label in the space between the sides.
  AlignmentGeometry get labelAlignment => _labelAlignment;
  AlignmentGeometry _labelAlignment;
  set labelAlignment(AlignmentGeometry value) {
    if (value == _labelAlignment) return;
    _labelAlignment = value;
    markNeedsLayout();
  }

  /// Whether the first child is the leading icon.
  bool get hasLeading => _hasLeading;
  bool _hasLeading;
  set hasLeading(bool value) {
    if (value == _hasLeading) return;
    _hasLeading = value;
    markNeedsLayout();
  }

  /// Whether the last child is the trailing icon.
  bool get hasTrailing => _hasTrailing;
  bool _hasTrailing;
  set hasTrailing(bool value) {
    if (value == _hasTrailing) return;
    _hasTrailing = value;
    markNeedsLayout();
  }

  /// Direction that decides which edge is the start.
  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox? get _leading => hasLeading ? firstChild : null;
  RenderBox get _label => hasLeading ? childAfter(firstChild!)! : firstChild!;
  RenderBox? get _trailing => hasTrailing ? lastChild : null;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! EdgeIconsRowParentData) {
      child.parentData = EdgeIconsRowParentData();
    }
  }

  /// Width reserved on each side for the given icon widths.
  double _side(double leading, double trailing) =>
      math.max(leading, trailing) + spacing;

  double _sideIntrinsic(double Function(RenderBox) width) => _side(
        _leading == null ? 0 : width(_leading!),
        _trailing == null ? 0 : width(_trailing!),
      );

  @override
  double computeMinIntrinsicWidth(double height) =>
      2 * _sideIntrinsic((c) => c.getMinIntrinsicWidth(height)) +
      _label.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      2 * _sideIntrinsic((c) => c.getMaxIntrinsicWidth(height)) +
      _label.getMaxIntrinsicWidth(height);

  double _intrinsicHeight(double width, double Function(RenderBox, double) f) {
    final side = _sideIntrinsic((c) => c.getMaxIntrinsicWidth(double.infinity));
    final labelWidth =
        width.isFinite ? math.max(0.0, width - 2 * side) : double.infinity;
    return [
      if (_leading != null) f(_leading!, double.infinity),
      f(_label, labelWidth),
      if (_trailing != null) f(_trailing!, double.infinity),
    ].reduce(math.max);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _intrinsicHeight(width, (c, w) => c.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _intrinsicHeight(width, (c, w) => c.getMaxIntrinsicHeight(w));

  ({Size size, Size leading, Size label, Size trailing, double side}) _measure(
    BoxConstraints constraints,
    Size Function(RenderBox, BoxConstraints) layoutChild,
  ) {
    final iconConstraints = BoxConstraints(maxHeight: constraints.maxHeight);
    final leading =
        _leading == null ? Size.zero : layoutChild(_leading!, iconConstraints);
    final trailing = _trailing == null
        ? Size.zero
        : layoutChild(_trailing!, iconConstraints);
    final side = _side(leading.width, trailing.width);
    final label = layoutChild(
      _label,
      BoxConstraints(
        maxWidth: constraints.hasBoundedWidth
            ? math.max(0.0, constraints.maxWidth - 2 * side)
            : double.infinity,
        maxHeight: constraints.maxHeight,
      ),
    );
    final size = constraints.constrain(
      Size(
        constraints.hasBoundedWidth
            ? constraints.maxWidth
            : label.width + 2 * side,
        [leading.height, label.height, trailing.height].reduce(math.max),
      ),
    );
    return (
      size: size,
      leading: leading,
      label: label,
      trailing: trailing,
      side: side,
    );
  }

  @override
  @protected
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _measure(constraints, (child, c) => child.getDryLayout(c)).size;

  @override
  void performLayout() {
    final m = _measure(constraints, (child, c) {
      child.layout(c, parentUsesSize: true);
      return child.size;
    });
    size = m.size;
    final ltr = textDirection == TextDirection.ltr;
    double centerY(Size child) => (size.height - child.height) / 2;

    void place(RenderBox? child, Size childSize, {required bool start}) {
      if (child == null) return;
      final x = start == ltr ? 0.0 : size.width - childSize.width;
      (child.parentData! as EdgeIconsRowParentData).offset =
          Offset(x, centerY(childSize));
    }

    place(_leading, m.leading, start: true);
    place(_trailing, m.trailing, start: false);
    final free = math.max(0.0, size.width - 2 * m.side - m.label.width);
    final x = labelAlignment.resolve(textDirection).x;
    (_label.parentData! as EdgeIconsRowParentData).offset =
        Offset(m.side + free * (x + 1) / 2, centerY(m.label));
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// Cross-fades between the button's content and its loading layer.
/// Internal.
///
/// Both layers are always laid out and the button takes the larger of the
/// two, so it never changes size when loading starts or ends, even with
/// [loadingText]. The hidden layer is not painted, and a custom
/// [loadingWidget]'s animations are paused while it is hidden.
///
/// The loading state is exposed as the button's semantic value (for example
/// "Save, Loading") outside of any fade, so it is announced immediately.
class LoadingContent extends StatelessWidget {
  /// Creates the loading cross-fade.
  const LoadingContent({
    super.key,
    required this.loading,
    required this.duration,
    required this.curve,
    required this.indicatorColor,
    required this.indicatorSize,
    required this.loadingWidget,
    required this.loadingText,
    required this.spacing,
    required this.semanticValue,
    required this.child,
  });

  /// Whether the loading layer is shown.
  final bool loading;

  /// Duration of the cross-fade.
  final Duration duration;

  /// Curve of the cross-fade.
  final Curve curve;

  /// Colour of the default indicator; defaults to the icon colour.
  final Color? indicatorColor;

  /// Size of the default indicator; defaults to the icon size.
  final double? indicatorSize;

  /// Replaces the default indicator.
  final Widget? loadingWidget;

  /// Text shown next to the indicator while loading.
  final String? loadingText;

  /// Gap between the indicator and [loadingText].
  final double spacing;

  /// Announced as the button's value while loading.
  final String semanticValue;

  /// The normal content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Inside a Material button, IconTheme carries the resolved foreground
    // colour and icon size for the current state.
    final iconTheme = IconTheme.of(context);
    final size = indicatorSize ?? iconTheme.size ?? 18;
    // While idle, the default indicator is replaced by an empty box of the
    // same size, so no progress indicator exists in the tree (apps' tests
    // can rely on that) and the size still accounts for the loading layer.
    final indicator = loadingWidget ??
        SizedBox.square(
          dimension: size,
          child: loading
              ? CircularProgressIndicator(
                  strokeWidth: size < 20 ? 2 : 2.5,
                  color: indicatorColor ?? iconTheme.color,
                )
              : null,
        );
    final text = loadingText;
    final Widget loadingLayer = text == null
        ? indicator
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              indicator,
              SizedBox(width: spacing),
              Flexible(child: Text(text, textAlign: TextAlign.center)),
            ],
          );

    return Semantics(
      value: loading ? semanticValue : null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedOpacity(
            opacity: loading ? 0 : 1,
            duration: duration,
            curve: curve,
            alwaysIncludeSemantics: true,
            child: child,
          ),
          ExcludeSemantics(
            child: TickerMode(
              enabled: loading,
              child: AnimatedOpacity(
                key: const ValueKey('tapform-button-loading'),
                opacity: loading ? 1 : 0,
                duration: duration,
                curve: curve,
                child: loadingLayer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
