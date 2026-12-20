import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/animations/app_animated_value.dart';
import 'package:mekroo_admin/app/configs/animations/app_count_up_text.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_empty_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/features/dashboard/data/models/network_stats_model.dart';

/// `.donut-wrap`: the active share as a donut, its legend beside it, and the empty message without routes.
class DashboardReadinessView extends StatelessWidget {
  final NetworkStatsModel stats;

  const DashboardReadinessView({super.key, required this.stats});

  /// `gap:35px`, 15px at ≤1200, 45px at ≤1000.
  double _gap(BuildContext context) {
    if (context.isTabletDown) return AppDimensions.gap45;
    if (context.isLaptopDown) return AppDimensions.gap15;
    return AppDimensions.gap35;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: _gap(context),
          children: [
            _Donut(stats: stats),
            _Legend(stats: stats),
          ],
        ),
        if (!stats.hasRoutes) AppEmptyLayout(text: AppStrings.chartReadinessEmpty.tr),
      ],
    );
  }
}

/// `.donut`: a `conic-gradient` disc (active from the top, clockwise) under a white center with the
/// percentage. Announced as one image (`aria-label`).
class _Donut extends StatelessWidget {
  final NetworkStatsModel stats;

  const _Donut({required this.stats});

  @override
  Widget build(BuildContext context) {
    final isLaptopDown = context.isLaptopDown;
    final size = isLaptopDown ? AppDimensions.width145 : AppDimensions.width170;
    final center = isLaptopDown ? AppDimensions.width109 : AppDimensions.width128;
    final label = AppStrings.donutAria.trParams({'active': '${stats.activeCount}', 'draft': '${stats.draftCount}'});

    return Semantics(
      container: true,
      image: true,
      label: label,
      excludeSemantics: true,
      child: AppAnimatedValue(
        value: stats.activeShare,
        builder: (context, share) => CustomPaint(
          painter: DashboardDonutPainter(share: share),
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: Container(
                width: center,
                height: center,
                decoration: const BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppDimensions.gap10,
                  children: [
                    AppCountUpText(
                      value: stats.activePercent,
                      style: AppTextStyle.medium(AppDimensions.fontSize28),
                      suffix: AppStrings.percent.tr,
                      suffixStyle: AppTextStyle.medium(AppDimensions.fontSize13),
                    ),
                    Text(
                      AppStrings.donutLabel.tr,
                      style: AppTextStyle.regular(AppDimensions.fontSize09).copyWith(color: AppColors.donutLabel),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints `conic-gradient(#34a853 0 X%, #e7ede9 X% 100%)` on the whole disc.
class DashboardDonutPainter extends CustomPainter {
  /// Active share, 0…1.
  final double share;

  const DashboardDonutPainter({required this.share});

  static const double _top = -math.pi / 2;
  static const double _turn = 2 * math.pi;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawOval(rect, Paint()..color = AppColors.donutTrack);
    if (share <= 0) return;

    canvas.drawArc(rect, _top, _turn * share, true, Paint()..color = AppColors.brand);
  }

  @override
  bool shouldRepaint(DashboardDonutPainter oldDelegate) => oldDelegate.share != share;
}

/// `.chart-legend`: active and draft counts.
class _Legend extends StatelessWidget {
  final NetworkStatsModel stats;

  const _Legend({required this.stats});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      // `min-width:110px`, 90px at ≤1200
      constraints: BoxConstraints(minWidth: context.isLaptopDown ? AppDimensions.width90 : AppDimensions.width110),
      child: IntrinsicWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppDimensions.gap20,
          children: [
            _LegendItem(color: AppColors.brand, label: AppStrings.statusActive.tr, count: stats.activeCount),
            _LegendItem(color: AppColors.donutTrack, label: AppStrings.statusDraft.tr, count: stats.draftCount),
          ],
        ),
      ),
    );
  }
}

/// A square, the label, and the count pushed to the other end (`b {margin-right:auto}`).
class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final int count;

  const _LegendItem({required this.color, required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyle.regular(AppDimensions.fontSize11);

    return Row(
      children: [
        Container(
          width: AppDimensions.width9,
          height: AppDimensions.height9,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppDimensions.radius3)),
        ),
        const SizedBox(width: AppDimensions.gap9),
        Text(label, style: style),
        const SizedBox(width: AppDimensions.gap9),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AppCountUpText(value: count, style: AppTextStyle.bold(AppDimensions.fontSize11)),
          ),
        ),
      ],
    );
  }
}
