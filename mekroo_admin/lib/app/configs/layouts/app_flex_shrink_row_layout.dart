import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// `display:flex` on one row with the browser's `flex-shrink:1`: when the children do not fit, each one gives
/// up width in proportion to its basis, but never below its minimum (`min-width:auto`, the narrowest
/// content); a child that would go below it keeps its minimum and the others share the rest.
///
/// A child's basis is its widest content and its minimum its narrowest content, unless an
/// [AppFlexShrinkItem] gives them (a fixed `width` box whose content can be narrower). Children are centered
/// vertically (`align-items:center`) and placed from the start of the text direction, [gap] apart. They
/// never grow: a row that fits leaves the room after them empty.
class AppFlexShrinkRowLayout extends MultiChildRenderObjectWidget {
  final double gap;

  const AppFlexShrinkRowLayout({super.key, this.gap = 0, required super.children});

  @override
  RenderAppFlexShrinkRow createRenderObject(BuildContext context) {
    return RenderAppFlexShrinkRow(gap: gap, textDirection: Directionality.of(context));
  }

  @override
  void updateRenderObject(BuildContext context, RenderAppFlexShrinkRow renderObject) {
    renderObject
      ..gap = gap
      ..textDirection = Directionality.of(context);
  }
}

/// The basis (`width`) and minimum width of one child of [AppFlexShrinkRowLayout].
class AppFlexShrinkItem extends ParentDataWidget<_FlexShrinkParentData> {
  final double? basis;
  final double? minWidth;

  const AppFlexShrinkItem({super.key, this.basis, this.minWidth, required super.child});

  @override
  void applyParentData(RenderObject renderObject) {
    final parentData = renderObject.parentData! as _FlexShrinkParentData;
    if (parentData.basis == basis && parentData.minWidth == minWidth) return;
    parentData
      ..basis = basis
      ..minWidth = minWidth;
    renderObject.parent?.markNeedsLayout();
  }

  @override
  Type get debugTypicalAncestorWidgetClass => AppFlexShrinkRowLayout;
}

class _FlexShrinkParentData extends ContainerBoxParentData<RenderBox> {
  double? basis;
  double? minWidth;
}

class RenderAppFlexShrinkRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FlexShrinkParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FlexShrinkParentData> {
  RenderAppFlexShrinkRow({required this._gap, required this._textDirection});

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
    if (child.parentData is! _FlexShrinkParentData) child.parentData = _FlexShrinkParentData();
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

  double _basisOf(RenderBox child) =>
      (child.parentData! as _FlexShrinkParentData).basis ?? child.getMaxIntrinsicWidth(double.infinity);

  double _minOf(RenderBox child) => math.min(
    _basisOf(child),
    (child.parentData! as _FlexShrinkParentData).minWidth ?? child.getMinIntrinsicWidth(double.infinity),
  );

  /// The widths the browser gives the children in [available] (CSS flexbox "resolve the flexible lengths",
  /// shrinking only).
  List<double> _widths(double available) {
    final children = _children;
    final basis = [for (final child in children) _basisOf(child)];
    final minimum = [for (final child in children) _minOf(child)];
    final widths = [...basis];
    final frozen = List.filled(children.length, false);

    while (frozen.contains(false)) {
      var free = available - _gaps;
      var scaled = 0.0;
      for (var i = 0; i < widths.length; i++) {
        free -= frozen[i] ? widths[i] : basis[i];
        if (!frozen[i]) scaled += basis[i];
      }
      if (free >= 0 || scaled == 0) {
        for (var i = 0; i < widths.length; i++) {
          if (!frozen[i]) widths[i] = basis[i];
        }
        break;
      }

      var anyViolation = false;
      for (var i = 0; i < widths.length; i++) {
        if (frozen[i]) continue;
        final target = basis[i] + free * basis[i] / scaled;
        if (target < minimum[i]) {
          widths[i] = minimum[i];
          frozen[i] = true;
          anyViolation = true;
        } else {
          widths[i] = target;
        }
      }
      if (!anyViolation) break;
    }
    return widths;
  }

  @override
  double computeMinIntrinsicWidth(double height) => _children.fold<double>(_gaps, (sum, child) => sum + _minOf(child));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _children.fold<double>(_gaps, (sum, child) => sum + _basisOf(child));

  @override
  double computeMinIntrinsicHeight(double width) => _heightFor(width, (child, w) => child.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) => _heightFor(width, (child, w) => child.getMaxIntrinsicHeight(w));

  double _heightFor(double width, double Function(RenderBox child, double width) heightOf) {
    final children = _children;
    final widths = _widths(width.isFinite ? width : computeMaxIntrinsicWidth(double.infinity));
    var height = 0.0;
    for (var i = 0; i < children.length; i++) {
      height = math.max(height, heightOf(children[i], widths[i]));
    }
    return height;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final children = _children;
    final available = constraints.hasBoundedWidth ? constraints.maxWidth : computeMaxIntrinsicWidth(double.infinity);
    final widths = _widths(available);
    var height = 0.0;
    for (var i = 0; i < children.length; i++) {
      height = math.max(height, children[i].getDryLayout(BoxConstraints.tightFor(width: widths[i])).height);
    }
    return constraints.constrain(Size(available, height));
  }

  @override
  void performLayout() {
    final children = _children;
    final available = constraints.hasBoundedWidth ? constraints.maxWidth : computeMaxIntrinsicWidth(double.infinity);
    final widths = _widths(available);

    var height = 0.0;
    for (var i = 0; i < children.length; i++) {
      children[i].layout(BoxConstraints.tightFor(width: widths[i]), parentUsesSize: true);
      height = math.max(height, children[i].size.height);
    }
    size = constraints.constrain(Size(available, height));

    var start = 0.0;
    for (final child in children) {
      final x = _textDirection == TextDirection.rtl ? size.width - start - child.size.width : start;
      (child.parentData! as _FlexShrinkParentData).offset = Offset(x, (size.height - child.size.height) / 2);
      start += child.size.width + _gap;
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);
}
