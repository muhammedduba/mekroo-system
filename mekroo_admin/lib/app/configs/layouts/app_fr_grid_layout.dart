import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// `display:grid; grid-template-columns:1fr 1fr …; gap` on one row (`.two-col` in a table cell).
///
/// Unlike a [Row] of [Expanded]s, each column keeps at least its own narrowest content (`1fr` is
/// `minmax(auto, 1fr)`), and the grid reports the browser's intrinsic widths: narrowest = the columns'
/// narrowest widths added up, widest = every column as wide as the widest content.
class AppFrGridLayout extends MultiChildRenderObjectWidget {
  final double gap;

  const AppFrGridLayout({super.key, required this.gap, required super.children});

  @override
  RenderAppFrGrid createRenderObject(BuildContext context) {
    return RenderAppFrGrid(gap: gap, textDirection: Directionality.of(context));
  }

  @override
  void updateRenderObject(BuildContext context, RenderAppFrGrid renderObject) {
    renderObject
      ..gap = gap
      ..textDirection = Directionality.of(context);
  }
}

class _FrGridParentData extends ContainerBoxParentData<RenderBox> {}

class RenderAppFrGrid extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FrGridParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FrGridParentData> {
  RenderAppFrGrid({required this._gap, required this._textDirection});

  double _gap;
  TextDirection _textDirection;

  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FrGridParentData) child.parentData = _FrGridParentData();
  }

  List<RenderBox> get _children {
    final children = <RenderBox>[];
    var child = firstChild;
    while (child != null) {
      children.add(child);
      child = childAfter(child);
    }
    return children;
  }

  double get _gaps => _gap * math.max(0, childCount - 1);

  @override
  double computeMinIntrinsicWidth(double height) {
    return _children.fold<double>(_gaps, (sum, child) => sum + child.getMinIntrinsicWidth(double.infinity));
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final widest = _children.fold<double>(
      0,
      (max, child) => math.max(max, child.getMaxIntrinsicWidth(double.infinity)),
    );
    return widest * childCount + _gaps;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    return defaultComputeDistanceToFirstActualBaseline(baseline);
  }

  /// `1fr` tracks: equal shares, except a track whose content needs more keeps its content width.
  List<double> _trackWidths(List<RenderBox> children, double width) {
    final mins = [for (final child in children) child.getMinIntrinsicWidth(double.infinity)];
    final fixed = List<bool>.filled(children.length, false);
    while (true) {
      final fixedTotal = [
        for (var i = 0; i < mins.length; i++)
          if (fixed[i]) mins[i],
      ].fold<double>(0, (a, b) => a + b);
      final flexible = fixed.where((isFixed) => !isFixed).length;
      if (flexible == 0) return mins;

      final share = math.max(0.0, width - _gaps - fixedTotal) / flexible;
      var changed = false;
      for (var i = 0; i < mins.length; i++) {
        if (!fixed[i] && mins[i] > share) {
          fixed[i] = true;
          changed = true;
        }
      }
      if (!changed) return [for (var i = 0; i < mins.length; i++) fixed[i] ? mins[i] : share];
    }
  }

  @override
  void performLayout() {
    final children = _children;
    final width = constraints.hasBoundedWidth ? constraints.maxWidth : computeMaxIntrinsicWidth(double.infinity);
    final tracks = _trackWidths(children, width);

    var start = 0.0;
    var height = 0.0;
    for (var i = 0; i < children.length; i++) {
      final child = children[i];
      child.layout(BoxConstraints.tightFor(width: tracks[i]), parentUsesSize: true);
      final x = _textDirection == TextDirection.rtl ? width - start - tracks[i] : start;
      (child.parentData! as _FrGridParentData).offset = Offset(x, 0);
      start += tracks[i] + _gap;
      height = math.max(height, child.size.height);
    }

    size = constraints.constrain(Size(width, height));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);
}
