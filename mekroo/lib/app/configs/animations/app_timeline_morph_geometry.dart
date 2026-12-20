import 'dart:math' as math;
import 'dart:ui';

/// Sizes used by [AppTimelineMorphGeometry], in logical pixels.
class AppTimelineMorphMetrics {
  /// Node circle in the horizontal strip and in the vertical list.
  final double collapsedNodeSize;
  final double expandedNodeSize;

  /// Single-line title box.
  final double titleHeight;

  /// Node to title: under the node in the strip, beside it in the list.
  final double stripGap;
  final double gap;

  /// Between two rows of the list, and between a title and its details.
  final double rowGap;
  final double detailsGap;

  const AppTimelineMorphMetrics({
    required this.collapsedNodeSize,
    required this.expandedNodeSize,
    required this.titleHeight,
    required this.stripGap,
    required this.gap,
    required this.rowGap,
    required this.detailsGap,
  });
}

/// Text dependent sizes of one stop, measured by the widget: the trailing
/// text at the end of its row and the details under its title (0 when none).
class AppTimelineMorphRow {
  final double trailingWidth;
  final double detailsHeight;

  const AppTimelineMorphRow({this.trailingWidth = 0, this.detailsHeight = 0});
}

/// Where every piece of a timeline sits for a progress between the collapsed
/// horizontal strip (0) and the expanded vertical list (1).
///
/// ```
///  progress 0                          progress 1
///  (A) - - - > (B) - - - > (C)         (A) Title A           trailing >
///  Title A     Title B     Title C      ¦  details of A...
///                                      (B) Title B           trailing >
///                                       ¦  details of B...
///                                      (C) Title C           trailing >
/// ```
///
/// Both layouts are computed from the reading start (x grows away from it) and
/// mirrored for RTL. In between, each rect is a straight lerp of its two
/// resting rects: the strip visibly folds into the list and the height grows
/// linearly with the progress. Trailing texts and details only exist in the
/// list, they travel along with their node.
class AppTimelineMorphGeometry {
  AppTimelineMorphGeometry({
    required this.width,
    required this.rows,
    required this.metrics,
    this.textDirection = TextDirection.ltr,
  }) : assert(rows.isNotEmpty) {
    _layoutStrip();
    _layoutList();
  }

  final double width;
  final List<AppTimelineMorphRow> rows;
  final AppTimelineMorphMetrics metrics;
  final TextDirection textDirection;

  final List<Rect> _stripNodes = [];
  final List<Rect> _stripTitles = [];
  final List<Rect> _listNodes = [];
  final List<Rect> _listTitles = [];
  final List<Rect> _listTrailings = [];
  final List<Rect> _listDetails = [];
  final List<Rect> _listRows = [];
  late final double _stripHeight;
  late final double _listHeight;

  int get length => rows.length;

  double height(double progress) => lerpDouble(_stripHeight, _listHeight, progress)!;

  Rect node(int index, double progress) => _resolve(_node(index, progress));

  Rect title(int index, double progress) {
    return _resolve(Rect.lerp(_stripTitles[index], _listTitles[index], progress)!);
  }

  Rect trailing(int index, double progress) => _travelling(_listTrailings, index, progress);

  Rect details(int index, double progress) => _travelling(_listDetails, index, progress);

  /// The whole row of the expanded list (its tap area).
  Rect row(int index) => _resolve(_listRows[index]);

  Rect _node(int index, double progress) {
    return Rect.lerp(_stripNodes[index], _listNodes[index], progress)!;
  }

  /// A list-only rect moved by the travel of its node.
  Rect _travelling(List<Rect> rects, int index, double progress) {
    final travel = _node(index, progress).topLeft - _listNodes[index].topLeft;
    return _resolve(rects[index].shift(travel));
  }

  /// Every stop gets an equal slot: node centered on top, title centered under it.
  void _layoutStrip() {
    final slot = width / length;
    final size = metrics.collapsedNodeSize;

    for (var index = 0; index < length; index++) {
      _stripNodes.add(Rect.fromCenter(
        center: Offset(slot * (index + 0.5), size / 2),
        width: size,
        height: size,
      ));
      _stripTitles.add(Rect.fromLTWH(slot * index, size + metrics.stripGap, slot, metrics.titleHeight));
    }
    _stripHeight = size + metrics.stripGap + metrics.titleHeight;
  }

  /// One row per stop: node at the start, title beside it, trailing at the end,
  /// details under the title.
  void _layoutList() {
    final size = metrics.expandedNodeSize;
    final textStart = size + metrics.gap;
    var top = 0.0;

    for (var index = 0; index < length; index++) {
      final row = rows[index];
      final titleTop = top + (size - metrics.titleHeight) / 2;
      final trailingSpace = row.trailingWidth > 0 ? row.trailingWidth + metrics.gap : 0.0;
      final detailsTop = titleTop + metrics.titleHeight + metrics.detailsGap;
      final bottom = row.detailsHeight > 0 ? detailsTop + row.detailsHeight : top + size;
      final rowHeight = math.max(size, bottom - top);

      _listNodes.add(Rect.fromLTWH(0, top, size, size));
      _listTitles.add(Rect.fromLTWH(
        textStart,
        titleTop,
        math.max(width - textStart - trailingSpace, 0),
        metrics.titleHeight,
      ));
      _listTrailings.add(Rect.fromLTWH(width - row.trailingWidth, titleTop, row.trailingWidth, metrics.titleHeight));
      _listDetails.add(Rect.fromLTWH(textStart, detailsTop, math.max(width - textStart, 0), row.detailsHeight));
      _listRows.add(Rect.fromLTWH(0, top, width, rowHeight));

      top += rowHeight;
      if (index < length - 1) top += metrics.rowGap;
    }
    _listHeight = top;
  }

  Rect _resolve(Rect rect) {
    if (textDirection == TextDirection.ltr) return rect;
    return Rect.fromLTWH(width - rect.right, rect.top, rect.width, rect.height);
  }
}
