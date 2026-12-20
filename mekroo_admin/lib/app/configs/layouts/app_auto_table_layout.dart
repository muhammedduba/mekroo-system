import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:mekroo_admin/app/configs/animations/app_fade_slide_in.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/utils/app_auto_table_util.dart';

/// One body row of an [AppAutoTableLayout]: its cells, first column first (on the right in RTL).
class AppTableRow {
  final Key key;
  final List<Widget> cells;

  const AppTableRow({required this.key, required this.cells});
}

/// `<table style="width:100%; border-collapse:collapse">` with `th` / `td` cells, as `globals.css` styles them:
/// - the columns share [width] like the browser's automatic layout ([AppAutoTableUtil]); when they cannot fit,
///   the table is wider than [width] (put it in a sideways scroll);
/// - `th`: 15px padding, `td`: 18px × 15px; a 1px border under every row, split between the two rows it
///   separates (half a pixel in each);
/// - cell contents are centred vertically and start on the reading side.
///
/// Rows animate (Constitution IV): the first rows stagger in, a new key grows and fades in, a removed key shrinks
/// and fades out. Assistive technology reads a table of rows, column headers and cells.
class AppAutoTableLayout extends StatefulWidget {
  final List<Widget> header;
  final List<AppTableRow> rows;

  /// The table's `width:100%`: the content width of its container.
  final double width;

  const AppAutoTableLayout({super.key, required this.header, required this.rows, required this.width});

  @override
  State<AppAutoTableLayout> createState() => _AppAutoTableLayoutState();
}

/// One body row shown by the table, kept while it leaves.
class _Entry {
  final Key key;
  final AnimationController presence;
  final bool isInitial;
  List<Widget> cells;
  bool isLeaving = false;

  _Entry({required this.key, required this.cells, required this.presence, required this.isInitial});
}

class _AppAutoTableLayoutState extends State<AppAutoTableLayout> with TickerProviderStateMixin {
  static const Key _headerKey = ValueKey<String>('header');

  final List<_Entry> _entries = [];

  @override
  void initState() {
    super.initState();
    for (final row in widget.rows) {
      _entries.add(_newEntry(row, isInitial: true, presence: 1));
    }
  }

  @override
  void didUpdateWidget(covariant AppAutoTableLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    final duration = context.motion(AppConstants.listPresenceDuration);
    final byKey = {for (final entry in _entries) entry.key: entry};
    final newKeys = {for (final row in widget.rows) row.key};

    // Leaving: keep the row after its previous neighbour until it has shrunk away
    final leaving = <Key?, List<_Entry>>{};
    Key? previous;
    for (final entry in _entries) {
      if (!newKeys.contains(entry.key)) {
        if (!entry.isLeaving && duration != Duration.zero) {
          entry
            ..isLeaving = true
            ..presence.duration = duration
            ..presence.reverse();
        }
        if (entry.isLeaving) leaving.putIfAbsent(previous, () => []).add(entry);
      } else {
        previous = entry.key;
      }
    }

    final next = <_Entry>[...?leaving[null]];
    for (final row in widget.rows) {
      final entry = byKey[row.key];
      if (entry == null) {
        final added = _newEntry(row, isInitial: false, presence: duration == Duration.zero ? 1 : 0);
        added.presence
          ..duration = duration
          ..forward();
        next.add(added);
      } else {
        entry.cells = row.cells;
        if (entry.isLeaving) {
          // Back before it was gone
          entry
            ..isLeaving = false
            ..presence.duration = duration
            ..presence.forward();
        }
        next.add(entry);
      }
      next.addAll(leaving[row.key] ?? const []);
    }

    for (final entry in _entries) {
      if (!next.contains(entry)) _disposeAfterFrame(entry.presence);
    }
    _entries
      ..clear()
      ..addAll(next);
  }

  @override
  void dispose() {
    for (final entry in _entries) {
      entry.presence.dispose();
    }
    super.dispose();
  }

  _Entry _newEntry(AppTableRow row, {required bool isInitial, required double presence}) {
    late final _Entry entry;
    final controller = AnimationController(vsync: this, value: presence)
      ..addStatusListener((status) {
        if (status == AnimationStatus.dismissed && entry.isLeaving && mounted) {
          setState(() => _entries.remove(entry));
          _disposeAfterFrame(entry.presence);
        }
      });
    entry = _Entry(key: row.key, cells: row.cells, presence: controller, isInitial: isInitial);
    return entry;
  }

  /// Its row still listens until the next frame removes it.
  static void _disposeAfterFrame(AnimationController controller) {
    WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());
  }

  @override
  Widget build(BuildContext context) {
    // The header and the first rows stagger in together
    var initialIndex = 1;

    return _AutoTable(
      width: widget.width,
      children: [
        _TableRow(
          key: _headerKey,
          isHeader: true,
          presence: null,
          children: [
            for (final cell in widget.header)
              Semantics(
                role: SemanticsRole.columnHeader,
                container: true,
                child: AppFadeSlideIn(child: cell),
              ),
          ],
        ),
        for (final entry in _entries) _row(entry, entry.isInitial ? initialIndex++ : null),
      ],
    );
  }

  Widget _row(_Entry entry, int? staggerIndex) {
    return _TableRow(
      key: entry.key,
      isHeader: false,
      presence: entry.presence,
      children: [
        for (final cell in entry.cells)
          // A leaving row can no longer be used
          IgnorePointer(
            ignoring: entry.isLeaving,
            child: ExcludeFocus(
              excluding: entry.isLeaving,
              child: ExcludeSemantics(
                excluding: entry.isLeaving,
                child: Semantics(
                  role: SemanticsRole.cell,
                  container: true,
                  child: staggerIndex == null ? cell : AppFadeSlideIn(index: staggerIndex, child: cell),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

//region Render

class _AutoTable extends MultiChildRenderObjectWidget {
  final double width;

  const _AutoTable({required this.width, required super.children});

  @override
  _RenderAutoTable createRenderObject(BuildContext context) {
    return _RenderAutoTable(width: width, textDirection: Directionality.of(context));
  }

  @override
  void updateRenderObject(BuildContext context, _RenderAutoTable renderObject) {
    renderObject
      ..width = width
      ..textDirection = Directionality.of(context);
  }
}

class _TableRow extends MultiChildRenderObjectWidget {
  final bool isHeader;
  final Animation<double>? presence;

  const _TableRow({super.key, required this.isHeader, required this.presence, required super.children});

  @override
  _RenderTableRow createRenderObject(BuildContext context) {
    return _RenderTableRow(isHeader: isHeader, presence: presence, textDirection: Directionality.of(context));
  }

  @override
  void updateRenderObject(BuildContext context, _RenderTableRow renderObject) {
    renderObject
      ..isHeader = isHeader
      ..presence = presence
      ..textDirection = Directionality.of(context);
  }
}

/// The table width and the column widths a row lays its cells out with.
class _RowConstraints extends BoxConstraints {
  final List<double> columnWidths;

  const _RowConstraints({required double width, required this.columnWidths}) : super(minWidth: width, maxWidth: width);

  @override
  bool operator ==(Object other) {
    return other is _RowConstraints && super == other && listEquals(other.columnWidths, columnWidths);
  }

  @override
  int get hashCode => Object.hash(super.hashCode, Object.hashAll(columnWidths));
}

class _RowParentData extends ContainerBoxParentData<_RenderTableRow> {}

class _CellParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderAutoTable extends RenderBox
    with
        ContainerRenderObjectMixin<_RenderTableRow, _RowParentData>,
        RenderBoxContainerDefaultsMixin<_RenderTableRow, _RowParentData> {
  _RenderAutoTable({required this._width, required this._textDirection});

  double _width;
  TextDirection _textDirection;

  set width(double value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _RowParentData) child.parentData = _RowParentData();
  }

  Iterable<_RenderTableRow> get _rows sync* {
    var row = firstChild;
    while (row != null) {
      yield row;
      row = childAfter(row);
    }
  }

  /// Each column's narrowest and widest width, padding included, over every row (leaving ones too, so nothing
  /// jumps while they shrink).
  ({List<double> mins, List<double> maxes}) _columnLimits() {
    final mins = <double>[];
    final maxes = <double>[];
    for (final row in _rows) {
      final padding = row.horizontalPadding * 2;
      var column = 0;
      for (final cell in row.cells) {
        final min = cell.getMinIntrinsicWidth(double.infinity) + padding;
        final max = cell.getMaxIntrinsicWidth(double.infinity) + padding;
        if (column == mins.length) {
          mins.add(min);
          maxes.add(max);
        } else {
          mins[column] = math.max(mins[column], min);
          maxes[column] = math.max(maxes[column], max);
        }
        column++;
      }
    }
    return (mins: mins, maxes: maxes);
  }

  @override
  double computeMinIntrinsicWidth(double height) => _columnLimits().mins.fold(0.0, (a, b) => a + b);

  @override
  double computeMaxIntrinsicWidth(double height) => _columnLimits().maxes.fold(0.0, (a, b) => a + b);

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..role = SemanticsRole.table;
  }

  @override
  void performLayout() {
    final limits = _columnLimits();
    final widths = AppAutoTableUtil.columnWidths(mins: limits.mins, maxes: limits.maxes, available: _width);
    final tableWidth = math.max(_width, widths.fold(0.0, (a, b) => a + b));

    var top = 0.0;
    for (final row in _rows) {
      row.layout(_RowConstraints(width: tableWidth, columnWidths: widths), parentUsesSize: true);
      (row.parentData! as _RowParentData).offset = Offset(0, top);
      top += row.size.height;
    }
    // The last border's outer half
    if (childCount > 0) top += AppDimensions.tableBorderHalf;

    size = constraints.constrain(Size(tableWidth, top));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);
}

class _RenderTableRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _CellParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _CellParentData> {
  _RenderTableRow({required this._isHeader, required this._presence, required this._textDirection});

  bool _isHeader;
  Animation<double>? _presence;
  TextDirection _textDirection;

  /// The row's height before its presence animation.
  double _fullHeight = 0;

  set isHeader(bool value) {
    if (value == _isHeader) return;
    _isHeader = value;
    markNeedsLayout();
  }

  set presence(Animation<double>? value) {
    if (value == _presence) return;
    if (attached) _presence?.removeListener(markNeedsLayout);
    _presence = value;
    if (attached) _presence?.addListener(markNeedsLayout);
    markNeedsLayout();
  }

  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  /// `th` 15px, `td` 15px.
  double get horizontalPadding => AppDimensions.paddingOrMargin15;

  /// `th` 15px, `td` 18px.
  double get _verticalPadding => _isHeader ? AppDimensions.paddingOrMargin15 : AppDimensions.paddingOrMargin18;

  /// The half of the border above the row (the header has none above it).
  double get _topBorderHalf => _isHeader ? 0 : AppDimensions.tableBorderHalf;

  double get _presenceValue => _presence?.value ?? 1;

  Iterable<RenderBox> get cells sync* {
    var cell = firstChild;
    while (cell != null) {
      yield cell;
      cell = childAfter(cell);
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _presence?.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _presence?.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _CellParentData) child.parentData = _CellParentData();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..role = SemanticsRole.row;
  }

  @override
  void performLayout() {
    final rowConstraints = constraints as _RowConstraints;
    final widths = rowConstraints.columnWidths;
    final tableWidth = rowConstraints.maxWidth;

    var content = 0.0;
    var column = 0;
    for (final cell in cells) {
      final contentWidth = math.max(0.0, widths[column++] - horizontalPadding * 2);
      cell.layout(BoxConstraints(maxWidth: contentWidth), parentUsesSize: true);
      content = math.max(content, cell.size.height);
    }

    final contentTop = _topBorderHalf + _verticalPadding;
    var start = 0.0;
    column = 0;
    for (final cell in cells) {
      final width = widths[column++];
      final contentWidth = math.max(0.0, width - horizontalPadding * 2);
      final inset = horizontalPadding + (_textDirection == TextDirection.rtl ? contentWidth - cell.size.width : 0);
      final x = _textDirection == TextDirection.rtl ? tableWidth - start - width + inset : start + horizontalPadding;
      (cell.parentData! as _CellParentData).offset = Offset(x, contentTop + (content - cell.size.height) / 2);
      start += width;
    }

    _fullHeight = contentTop + content + _verticalPadding + AppDimensions.tableBorderHalf;
    final factor = Curves.easeOutCubic.transform(_presenceValue.clamp(0.0, 1.0));
    size = Size(tableWidth, _fullHeight * factor);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final opacity = _presenceValue.clamp(0.0, 1.0);
    if (opacity == 0) return;

    void paintRow(PaintingContext context, Offset offset) {
      defaultPaint(context, offset);
      // The bottom border, centred on the row boundary
      final color = _isHeader ? AppColors.tableHeaderBorder : AppColors.tableRowBorder;
      context.canvas.drawRect(
        Rect.fromLTWH(
          offset.dx,
          offset.dy + _fullHeight - AppDimensions.tableBorderHalf,
          size.width,
          AppDimensions.border1,
        ),
        Paint()..color = color,
      );
    }

    if (opacity >= 1 && size.height >= _fullHeight) {
      paintRow(context, offset);
      return;
    }

    layer = context.pushOpacity(offset, (opacity * 255).round(), (context, offset) {
      context.pushClipRect(needsCompositing, offset, Offset.zero & size, paintRow);
    }, oldLayer: layer as OpacityLayer?);
  }
}

//endregion Render
