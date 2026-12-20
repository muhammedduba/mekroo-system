import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// One column of a CSS grid row: a fixed width (`220px`) or a share of what is left
/// (`1fr`, `minmax(280px, 1fr)`).
@immutable
class AppGridTrack {
  /// The fixed width, or the `fr` weight.
  final double value;
  final bool isFraction;

  /// `minmax(min, 1fr)`: a fraction never goes under it.
  final double min;

  const AppGridTrack.fixed(this.value) : isFraction = false, min = 0;

  const AppGridTrack.fr(this.value, {this.min = 0}) : isFraction = true;

  @override
  bool operator ==(Object other) =>
      other is AppGridTrack && other.value == value && other.isFraction == isFraction && other.min == min;

  @override
  int get hashCode => Object.hash(value, isFraction, min);
}

/// One row of a CSS grid (`grid-template-columns`, `gap`): every child gets its track width, and all of
/// them stretch to the tallest one (or to [minHeight]), like grid items in a row.
///
/// The first child sits on the start side (the right in RTL). Unlike `IntrinsicHeight`, it works with
/// scroll views inside the children: each child is laid out once to measure it, then again at the
/// row height.
class AppEqualHeightRowLayout extends MultiChildRenderObjectWidget {
  final List<AppGridTrack> tracks;
  final double gap;

  /// The row never gets shorter (a grid container `min-height` stretching its single row).
  final double minHeight;

  const AppEqualHeightRowLayout({
    super.key,
    required this.tracks,
    required this.gap,
    this.minHeight = 0,
    required super.children,
  }) : assert(tracks.length == children.length);

  @override
  RenderObject createRenderObject(BuildContext context) {
    return RenderAppEqualHeightRow(tracks, gap, minHeight, Directionality.of(context));
  }

  @override
  void updateRenderObject(BuildContext context, RenderAppEqualHeightRow renderObject) {
    renderObject
      ..tracks = tracks
      ..gap = gap
      ..minHeight = minHeight
      ..textDirection = Directionality.of(context);
  }
}

class _EqualHeightRowParentData extends ContainerBoxParentData<RenderBox> {}

/// Render object of [AppEqualHeightRowLayout].
class RenderAppEqualHeightRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _EqualHeightRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _EqualHeightRowParentData> {
  RenderAppEqualHeightRow(this._tracks, this._gap, this._minHeight, this._textDirection);

  List<AppGridTrack> _tracks;

  set tracks(List<AppGridTrack> value) {
    if (listEquals(value, _tracks)) return;
    _tracks = value;
    markNeedsLayout();
  }

  double _gap;

  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _minHeight;

  set minHeight(double value) {
    if (value == _minHeight) return;
    _minHeight = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;

  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _EqualHeightRowParentData) child.parentData = _EqualHeightRowParentData();
  }

  /// Fixed tracks first, then the fractions share the rest (each at least its `min`).
  List<double> _widths(double width) {
    final gaps = _gap * math.max(0, _tracks.length - 1);
    final fixed = _tracks.where((track) => !track.isFraction).fold<double>(0, (sum, track) => sum + track.value);
    final fractions = _tracks.where((track) => track.isFraction).fold<double>(0, (sum, track) => sum + track.value);
    final free = math.max(0.0, width - gaps - fixed);

    return [
      for (final track in _tracks) track.isFraction ? math.max(track.min, free * track.value / fractions) : track.value,
    ];
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final children = getChildrenAsList();
    final widths = _widths(width);

    // Pass 1: each child at its own height; the tallest sets the row
    var height = _minHeight;
    for (var i = 0; i < children.length; i++) {
      children[i].layout(BoxConstraints.tightFor(width: widths[i]), parentUsesSize: true);
      height = math.max(height, children[i].size.height);
    }
    height = constraints.constrainHeight(height);

    // Pass 2: every child stretched to the row height, placed from the start side
    final isRtl = _textDirection == TextDirection.rtl;
    var start = 0.0;
    for (var i = 0; i < children.length; i++) {
      children[i].layout(BoxConstraints.tightFor(width: widths[i], height: height), parentUsesSize: true);
      final x = isRtl ? width - start - widths[i] : start;
      (children[i].parentData! as _EqualHeightRowParentData).offset = Offset(x, 0);
      start += widths[i] + _gap;
    }

    size = constraints.constrain(Size(width, height));
  }

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }
}
