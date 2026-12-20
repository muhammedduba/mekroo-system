import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Inline content of a block, laid out like the browser does (text, inputs and buttons side by side):
/// - each child goes on the current line when it fits, otherwise it starts a new one;
/// - lines start on the reading side (right in RTL);
/// - the children of a line share a baseline.
///
/// Its narrowest width is its widest child (a text counts its longest word), and its widest width the whole
/// content on one line, which is what a table column asks (`<td>`, `<label>` with an `<input>`).
/// Per-child rules come from [AppInlineFlowItem].
class AppInlineFlowLayout extends MultiChildRenderObjectWidget {
  const AppInlineFlowLayout({super.key, required super.children});

  @override
  RenderAppInlineFlow createRenderObject(BuildContext context) {
    return RenderAppInlineFlow(textDirection: Directionality.of(context));
  }

  @override
  void updateRenderObject(BuildContext context, RenderAppInlineFlow renderObject) {
    renderObject.textDirection = Directionality.of(context);
  }
}

/// How one child of an [AppInlineFlowLayout] takes part in its lines.
class AppInlineFlowItem extends ParentDataWidget<AppInlineFlowParentData> {
  /// `width:100%; max-width:{fillCap}` (a field): as wide as the flow, at most [fillCap]. It adds nothing to the
  /// narrowest width and its own [defaultWidth] (capped) to the widest.
  final double? fillCap;
  final double defaultWidth;

  /// A text that wraps between its words; any other child is one unbreakable box (`inline-block`).
  final bool breakable;

  /// Space after the child on its line (`margin-left` in RTL).
  final double endMargin;

  /// Distance from the top to the baseline, for a child without text (an icon button: the bottom of its icon).
  final double? baseline;

  const AppInlineFlowItem({
    super.key,
    this.fillCap,
    this.defaultWidth = 0,
    this.breakable = false,
    this.endMargin = 0,
    this.baseline,
    required super.child,
  });

  @override
  void applyParentData(RenderObject renderObject) {
    final parentData = renderObject.parentData! as AppInlineFlowParentData;
    if (parentData.fillCap == fillCap &&
        parentData.defaultWidth == defaultWidth &&
        parentData.breakable == breakable &&
        parentData.endMargin == endMargin &&
        parentData.baseline == baseline) {
      return;
    }
    parentData
      ..fillCap = fillCap
      ..defaultWidth = defaultWidth
      ..breakable = breakable
      ..endMargin = endMargin
      ..baseline = baseline;
    renderObject.parent?.markNeedsLayout();
  }

  @override
  Type get debugTypicalAncestorWidgetClass => AppInlineFlowLayout;
}

class AppInlineFlowParentData extends ContainerBoxParentData<RenderBox> {
  double? fillCap;
  double defaultWidth = 0;
  bool breakable = false;
  double endMargin = 0;
  double? baseline;
}

class RenderAppInlineFlow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, AppInlineFlowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, AppInlineFlowParentData> {
  RenderAppInlineFlow({required this._textDirection});

  /// Rounding slack when deciding whether a child still fits on its line.
  static const double _fitTolerance = 0.01;

  TextDirection _textDirection;
  double? _firstBaseline;

  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! AppInlineFlowParentData) child.parentData = AppInlineFlowParentData();
  }

  Iterable<RenderBox> get _children sync* {
    var child = firstChild;
    while (child != null) {
      yield child;
      child = childAfter(child);
    }
  }

  static AppInlineFlowParentData _data(RenderBox child) => child.parentData! as AppInlineFlowParentData;

  @override
  double computeMinIntrinsicWidth(double height) {
    var width = 0.0;
    for (final child in _children) {
      final data = _data(child);
      final double own;
      if (data.fillCap != null) {
        own = 0;
      } else if (data.breakable) {
        own = child.getMinIntrinsicWidth(double.infinity);
      } else {
        own = child.getMaxIntrinsicWidth(double.infinity);
      }
      width = math.max(width, own + data.endMargin);
    }
    return width;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    var width = 0.0;
    for (final child in _children) {
      final data = _data(child);
      final own = data.fillCap != null
          ? math.min(data.defaultWidth, data.fillCap!)
          : child.getMaxIntrinsicWidth(double.infinity);
      width += own + data.endMargin;
    }
    return width;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) => _firstBaseline;

  @override
  void performLayout() {
    final width = constraints.hasBoundedWidth ? constraints.maxWidth : computeMaxIntrinsicWidth(double.infinity);

    // Lines of children, each child at its start offset along the line
    final lines = <List<(RenderBox, double)>>[];
    var line = <(RenderBox, double)>[];
    var used = 0.0;
    for (final child in _children) {
      final data = _data(child);
      if (data.fillCap != null) {
        child.layout(BoxConstraints.tightFor(width: math.min(width, data.fillCap!)), parentUsesSize: true);
      } else {
        child.layout(BoxConstraints(maxWidth: width), parentUsesSize: true);
      }

      final advance = child.size.width + data.endMargin;
      if (line.isNotEmpty && used + advance > width + _fitTolerance) {
        lines.add(line);
        line = [];
        used = 0;
      }
      line.add((child, used));
      used += advance;
    }
    if (line.isNotEmpty) lines.add(line);

    var top = 0.0;
    _firstBaseline = null;
    for (final line in lines) {
      var ascent = 0.0;
      var descent = 0.0;
      for (final (child, _) in line) {
        final baseline = _baselineOf(child);
        ascent = math.max(ascent, baseline);
        descent = math.max(descent, child.size.height - baseline);
      }
      for (final (child, start) in line) {
        final x = _textDirection == TextDirection.rtl ? width - start - child.size.width : start;
        _data(child).offset = Offset(x, top + ascent - _baselineOf(child));
      }
      _firstBaseline ??= ascent;
      top += ascent + descent;
    }

    size = constraints.constrain(Size(width, top));
  }

  double _baselineOf(RenderBox child) {
    return _data(child).baseline ??
        child.getDistanceToBaseline(TextBaseline.alphabetic, onlyReal: true) ??
        child.size.height;
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);
}
