import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A flex column whose [body] takes what the [footer] leaves (`.map-area`: `.map {flex:1}` above
/// `.map-bottom`).
///
/// Unlike `Column` + `Expanded`, it also lays out without a height limit (the measuring pass of a grid
/// row): the body then takes its own height. The body widget stays the same in both cases, so its
/// state is never rebuilt from scratch.
class AppFillColumnLayout extends MultiChildRenderObjectWidget {
  AppFillColumnLayout({super.key, required Widget body, Widget? footer}) : super(children: [body, ?footer]);

  @override
  RenderObject createRenderObject(BuildContext context) => RenderAppFillColumn();
}

class _FillColumnParentData extends ContainerBoxParentData<RenderBox> {}

/// Render object of [AppFillColumnLayout].
class RenderAppFillColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _FillColumnParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _FillColumnParentData> {
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _FillColumnParentData) child.parentData = _FillColumnParentData();
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final body = firstChild!;
    final footer = childAfter(body);

    var footerHeight = 0.0;
    if (footer != null) {
      footer.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
      footerHeight = footer.size.height;
    }

    if (constraints.hasBoundedHeight) {
      final bodyHeight = math.max(0.0, constraints.maxHeight - footerHeight);
      body.layout(BoxConstraints(minWidth: width, maxWidth: width, maxHeight: bodyHeight), parentUsesSize: true);
    } else {
      // A minimum height (`.map-area {height:500px}` on small screens) still goes to the body
      final minBody = math.max(0.0, constraints.minHeight - footerHeight);
      body.layout(BoxConstraints(minWidth: width, maxWidth: width, minHeight: minBody), parentUsesSize: true);
    }

    (body.parentData! as _FillColumnParentData).offset = Offset.zero;
    if (footer != null) (footer.parentData! as _FillColumnParentData).offset = Offset(0, body.size.height);

    size = constraints.constrain(Size(width, body.size.height + footerHeight));
  }

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }
}
