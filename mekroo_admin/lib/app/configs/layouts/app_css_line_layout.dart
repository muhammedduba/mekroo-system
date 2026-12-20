import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';

/// A text whose CSS `line-height` is not a whole number of pixels (`p {line-height:1.9}` at 12px: 22.8px).
///
/// Flutter rounds every text line to whole pixels (23px), so stacked paragraphs drift 0.2px each. This box
/// keeps the browser's height instead: the child's line count × the exact CSS line ([style] size × height).
/// It also places the text like Chrome, which puts the floor of half the leading above the text (3px of 7.8)
/// where Flutter puts an even half.
class AppCssLineLayout extends SingleChildRenderObjectWidget {
  final TextStyle style;

  const AppCssLineLayout({super.key, required this.style, required Widget super.child});

  double get _cssLine => style.fontSize! * (style.height ?? 1);

  /// Where Chrome centers the first line's text: the floored half leading, then half the font's normal line.
  double get _textCenter {
    final content = AppTextStyle.normalLineOf(style);
    return ((_cssLine - content) / 2).floorToDouble() + content / 2;
  }

  @override
  RenderAppCssLine createRenderObject(BuildContext context) =>
      RenderAppCssLine(cssLine: _cssLine, textCenter: _textCenter);

  @override
  void updateRenderObject(BuildContext context, RenderAppCssLine renderObject) => renderObject
    ..cssLine = _cssLine
    ..textCenter = _textCenter;
}

class RenderAppCssLine extends RenderShiftedBox {
  RenderAppCssLine({required this._cssLine, required this._textCenter}) : super(null);

  double _cssLine;
  double _textCenter;

  set cssLine(double value) {
    if (value == _cssLine) return;
    _cssLine = value;
    markNeedsLayout();
  }

  set textCenter(double value) {
    if (value == _textCenter) return;
    _textCenter = value;
    markNeedsLayout();
  }

  /// Flutter's own line for this text.
  double get _flutterLine => _cssLine.roundToDouble();

  double _cssHeight(double childHeight) {
    final lines = (childHeight / _flutterLine).round();
    return lines == 0 ? childHeight : lines * _cssLine;
  }

  @override
  double computeMinIntrinsicHeight(double width) => _cssHeight(child?.getMinIntrinsicHeight(width) ?? 0);

  @override
  double computeMaxIntrinsicHeight(double width) => _cssHeight(child?.getMaxIntrinsicHeight(width) ?? 0);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final childSize = child?.getDryLayout(_childConstraints(constraints)) ?? Size.zero;
    return constraints.constrain(Size(childSize.width, _cssHeight(childSize.height)));
  }

  /// The width the parent gives (the text aligns itself in it); any height.
  BoxConstraints _childConstraints(BoxConstraints constraints) =>
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity);

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_childConstraints(constraints), parentUsesSize: true);
    size = constraints.constrain(Size(child.size.width, _cssHeight(child.size.height)));
    // Flutter centers the text in its own whole-pixel line
    (child.parentData! as BoxParentData).offset = Offset(0, _textCenter - _flutterLine / 2);
  }
}
