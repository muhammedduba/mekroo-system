import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';

import 'app_timeline_morph_geometry.dart';

/// One stop of an [AppTimelineMorph].
class AppTimelineMorphItem {
  final String title;
  final IconData icon;
  final Color color;

  /// Short info at the end of the expanded row, followed by a chevron.
  final String? trailing;

  /// Text under the title once expanded (up to [AppTimelineMorph.detailsMaxLines] lines).
  final String? details;

  /// Tap on the expanded row.
  final VoidCallback? onTap;

  const AppTimelineMorphItem({
    required this.title,
    required this.icon,
    required this.color,
    this.trailing,
    this.details,
    this.onTap,
  });
}

/// Route timeline that folds from a horizontal strip ([progress] 0) into a
/// vertical list with details ([progress] 1).
///
/// 1. Nodes, dashed connectors and titles travel from the strip to the list
///    (positions from [AppTimelineMorphGeometry]); the connector arrows fade out.
/// 2. Once the fold is mostly done, the trailing info and details of every stop
///    fade and slide in, one stop after the other (route sheet timeline in [AppConstants]).
///
/// It is driven by a plain value, so a drag can scrub it back and forth.
class AppTimelineMorph extends StatelessWidget {
  final double progress;
  final List<AppTimelineMorphItem> items;
  final TextStyle collapsedTitleStyle;
  final TextStyle expandedTitleStyle;
  final TextStyle trailingStyle;
  final TextStyle detailsStyle;
  final int detailsMaxLines;

  const AppTimelineMorph({
    super.key,
    required this.progress,
    required this.items,
    required this.collapsedTitleStyle,
    required this.expandedTitleStyle,
    required this.trailingStyle,
    required this.detailsStyle,
    this.detailsMaxLines = 2,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    final textDirection = Directionality.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    final defaultStyle = DefaultTextStyle.of(context).style;
    final trailingStyle = defaultStyle.merge(this.trailingStyle);
    final detailsStyle = defaultStyle.merge(this.detailsStyle);
    final t = progress.clamp(0.0, 1.0);
    final metrics = _metrics;
    final chevronSize = AppDimensions.timelineMorphChevron.w;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final detailsWidth = math.max(width - metrics.expandedNodeSize - metrics.gap, 0.0);

        // Texts decide the list rows size: measure them the way they are drawn.
        final rows = [
          for (final item in items)
            AppTimelineMorphRow(
              trailingWidth: item.trailing == null
                  ? 0
                  : _measure(item.trailing!, trailingStyle, textDirection, textScaler).width + chevronSize,
              detailsHeight: item.details == null
                  ? 0
                  : _measure(item.details!, detailsStyle, textDirection, textScaler,
                          maxLines: detailsMaxLines, maxWidth: detailsWidth)
                      .height,
            ),
        ];
        final geometry = AppTimelineMorphGeometry(
          width: width,
          rows: rows,
          metrics: metrics,
          textDirection: textDirection,
        );
        final titleStyle = TextStyle.lerp(collapsedTitleStyle, expandedTitleStyle, t)!;
        final titleAlignment = Alignment.lerp(
          Alignment.center,
          AlignmentDirectional.centerStart.resolve(textDirection),
          t,
        )!;

        return SizedBox(
          height: geometry.height(t),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              /// Dashed connectors between the nodes
              Positioned.fill(
                child: CustomPaint(
                  painter: _ConnectorPainter(
                    nodes: [for (var index = 0; index < items.length; index++) geometry.node(index, t)],
                    color: AppColors.hint,
                    strokeWidth: AppDimensions.timelineMorphConnector.w,
                    dash: AppDimensions.timelineMorphDash.w,
                    inset: AppDimensions.paddingOrMargin6.w,
                    arrowSize: AppDimensions.timelineMorphArrow.w,
                    arrowOpacity: 1 - t,
                  ),
                ),
              ),

              for (var index = 0; index < items.length; index++) ...[
                /// Node
                Positioned.fromRect(
                  rect: geometry.node(index, t),
                  child: _Node(item: items[index]),
                ),

                /// Title: centered under the node, then beside it
                Positioned.fromRect(
                  rect: geometry.title(index, t),
                  child: Align(
                    alignment: titleAlignment,
                    child: Text(
                      items[index].title,
                      maxLines: AppConstants.maxLines01,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: titleStyle,
                    ),
                  ),
                ),

                /// Trailing info, revealed once expanded
                if (items[index].trailing != null)
                  Positioned.fromRect(
                    rect: geometry.trailing(index, t),
                    child: _Reveal(
                      value: _reveal(index, t),
                      child: _Trailing(text: items[index].trailing!, style: trailingStyle, chevronSize: chevronSize),
                    ),
                  ),

                /// Details, revealed once expanded
                if (items[index].details != null)
                  Positioned.fromRect(
                    rect: geometry.details(index, t),
                    child: _Reveal(
                      value: _reveal(index, t),
                      child: Text(
                        items[index].details!,
                        maxLines: detailsMaxLines,
                        overflow: TextOverflow.ellipsis,
                        style: detailsStyle,
                      ),
                    ),
                  ),

                /// Whole row tappable, only once fully expanded
                if (items[index].onTap != null && t == 1)
                  Positioned.fromRect(
                    rect: geometry.row(index),
                    child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: items[index].onTap),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }

  AppTimelineMorphMetrics get _metrics => AppTimelineMorphMetrics(
        collapsedNodeSize: AppDimensions.timelineMorphCollapsedNode.w,
        expandedNodeSize: AppDimensions.timelineMorphExpandedNode.w,
        titleHeight: AppDimensions.timelineMorphTitleHeight.sp,
        stripGap: AppDimensions.timelineMorphStripGap.h,
        gap: AppDimensions.timelineMorphGap.w,
        rowGap: AppDimensions.timelineMorphRowGap.h,
        detailsGap: AppDimensions.timelineMorphDetailsGap.h,
      );

  /// Visibility of the extras of stop [index]: 0 until its turn, then 1.
  double _reveal(int index, double t) {
    const start = AppConstants.routeSheetDetailsStart;
    const span = AppConstants.routeSheetDetailsSpan;

    // Shrink the stagger when there are many stops so the last one still ends at 1.
    final stagger = items.length > 1
        ? math.min(AppConstants.routeSheetDetailsStagger, math.max(0.0, 1 - start - span) / (items.length - 1))
        : 0.0;
    final begin = start + stagger * index;

    return Interval(begin, begin + span, curve: Curves.easeOutCubic).transform(t);
  }

  static Size _measure(
    String text,
    TextStyle style,
    TextDirection textDirection,
    TextScaler textScaler, {
    int maxLines = 1,
    double maxWidth = double.infinity,
  }) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
      textScaler: textScaler,
      maxLines: maxLines,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
    final size = painter.size;
    painter.dispose();
    return size;
  }
}

class _Node extends StatelessWidget {
  final AppTimelineMorphItem item;

  const _Node({required this.item});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: item.color, shape: BoxShape.circle),
      child: Center(
        child: FractionallySizedBox(
          widthFactor: 0.58,
          heightFactor: 0.58,
          child: FittedBox(child: Icon(item.icon, color: AppColors.white)),
        ),
      ),
    );
  }
}

class _Trailing extends StatelessWidget {
  final String text;
  final TextStyle style;
  final double chevronSize;

  const _Trailing({required this.text, required this.style, required this.chevronSize});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text, maxLines: AppConstants.maxLines01, softWrap: false, style: style),
        // Points right in both directions, like the design.
        Icon(
          Icons.chevron_right_rounded,
          size: chevronSize,
          color: AppColors.hint,
          textDirection: TextDirection.ltr,
        ),
      ],
    );
  }
}

/// Fades a list-only piece in with a short upward slide.
class _Reveal extends StatelessWidget {
  final double value;
  final Widget child;

  const _Reveal({required this.value, required this.child});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: value,
      child: Transform.translate(
        offset: Offset(0, (1 - value) * AppDimensions.timelineMorphDetailsSlide.h),
        child: child,
      ),
    );
  }
}

/// Dashed lines between consecutive nodes, stopping short of each circle,
/// with an arrow head showing the travel direction.
class _ConnectorPainter extends CustomPainter {
  final List<Rect> nodes;
  final Color color;
  final double strokeWidth;
  final double dash;
  final double inset;
  final double arrowSize;
  final double arrowOpacity;

  _ConnectorPainter({
    required this.nodes,
    required this.color,
    required this.strokeWidth,
    required this.dash,
    required this.inset,
    required this.arrowSize,
    required this.arrowOpacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final arrow = Paint()
      ..color = color.withValues(alpha: color.a * arrowOpacity)
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    for (var index = 0; index < nodes.length - 1; index++) {
      final from = nodes[index].center;
      final to = nodes[index + 1].center;
      final distance = (to - from).distance;
      final startGap = nodes[index].width / 2 + inset;
      final endGap = nodes[index + 1].width / 2 + inset;
      if (distance <= startGap + endGap) continue;

      final direction = (to - from) / distance;
      final start = from + direction * startGap;
      final end = to - direction * endGap;
      final length = distance - startGap - endGap;

      for (var offset = 0.0; offset < length; offset += dash * 2) {
        canvas.drawLine(start + direction * offset, start + direction * math.min(offset + dash, length), line);
      }

      if (arrowOpacity > 0) {
        final back = -direction * arrowSize;
        canvas
          ..drawLine(end, end + _rotate(back, AppConstants.timelineArrowAngle), arrow)
          ..drawLine(end, end + _rotate(back, -AppConstants.timelineArrowAngle), arrow);
      }
    }
  }

  Offset _rotate(Offset vector, double angle) {
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    return Offset(vector.dx * cos - vector.dy * sin, vector.dx * sin + vector.dy * cos);
  }

  @override
  bool shouldRepaint(_ConnectorPainter oldDelegate) {
    return !listEquals(oldDelegate.nodes, nodes) ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dash != dash ||
        oldDelegate.inset != inset ||
        oldDelegate.arrowSize != arrowSize ||
        oldDelegate.arrowOpacity != arrowOpacity;
  }
}
