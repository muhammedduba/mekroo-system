import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/animations/app_fade_through.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/app_button_variant_enum.dart';
import 'package:mekroo_admin/app/configs/extensions/app_color_extension.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_empty_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/configs/utils/app_geo_util.dart';
import 'package:mekroo_admin/app/configs/layouts/app_css_line_layout.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';
import 'package:mekroo_admin/app/features/routes/list/design/controller/routes_controller.dart';
import 'package:mekroo_admin/app/features/routes/list/design/controller/routes_event.dart';
import 'package:mekroo_admin/app/features/routes/shared/design/views/route_details_pane_view.dart';

/// `.details` of the routes screen: the selected route summary, or the empty state.
///
/// Its height is the row height up to 750px (800px at ≥1550) and it scrolls inside; at ≤1000 it sits
/// under the list and the map, full width, with no limit. It cross-fades when the selection changes.
class RouteSummaryView extends GetView<RoutesController> {
  const RouteSummaryView({super.key});

  @override
  Widget build(BuildContext context) {
    return RouteDetailsPaneView(
      maxHeight: context.isWide ? AppDimensions.height800 : AppDimensions.height750,
      child: Obx(() {
        final route = controller.state.value.route;
        return AppFadeThrough(
          switchKey: route?.id ?? AppConstants.emptyText,
          child: route == null
              ? AppEmptyLayout(text: AppStrings.selectRouteEmpty.tr, icon: LucideIcons.mapPin)
              : _Summary(
                  route: route,
                  onEdit: () => controller.on(event: RoutesEvent.editPressed()),
                ),
        );
      }),
    );
  }
}

class _Summary extends StatelessWidget {
  final RouteLineModel route;
  final VoidCallback onEdit;

  const _Summary({required this.route, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final color = route.color.hexColor;
    final isActive = route.status.isActive;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // `.details-heading`
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingOrMargin18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppStrings.summaryTitle.tr, style: AppTextStyle.bold(AppDimensions.fontSize12)),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.paddingOrMargin5,
                  horizontal: AppDimensions.paddingOrMargin8,
                ),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.readStatusActiveBackground : AppColors.readStatusBackground,
                  borderRadius: BorderRadius.circular(AppDimensions.radius5),
                ),
                child: Text(
                  (isActive ? AppStrings.statusActive : AppStrings.statusDraft).tr,
                  style: AppTextStyle.regular(AppDimensions.fontSize09)
                      .copyWith(color: isActive ? AppColors.readStatusActive : AppColors.readStatus),
                ),
              ),
            ],
          ),
        ),
        // `h2.route-title`
        Padding(
          padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin8, bottom: AppDimensions.paddingOrMargin23),
          child: Semantics(
            container: true,
            header: true,
            child: Text(route.name, style: AppTextStyle.bold(AppDimensions.fontSize20)),
          ),
        ),
        // `.route-summary`: 2 columns, 20px between rows, 12px between columns
        Padding(
          padding: const EdgeInsets.only(bottom: AppDimensions.paddingOrMargin23),
          child: Column(
            spacing: AppDimensions.gap20,
            children: [
              Row(
                spacing: AppDimensions.gap12,
                children: [
                  Expanded(
                    child: _Fact(label: AppStrings.summaryCode.tr, value: route.code, color: color),
                  ),
                  Expanded(
                    child: _Fact(
                      label: AppStrings.summaryTime.tr,
                      value: AppStrings.minutes.trParams({'minutes': '${route.minutes}'}),
                    ),
                  ),
                ],
              ),
              Row(
                spacing: AppDimensions.gap12,
                children: [
                  Expanded(
                    child: _Fact(
                      label: AppStrings.summaryDistance.tr,
                      value: AppStrings.km.trParams({'km': AppGeoUtil.formatKm(route.distanceKm)}),
                    ),
                  ),
                  Expanded(
                    child: _Fact(label: AppStrings.summaryPoints.tr, value: '${route.pointsCount}'),
                  ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: AppDimensions.paddingOrMargin10),
          child: AppButtonLayout(
            label: AppStrings.editRoute.tr,
            icon: LucideIcons.pencil,
            iconSize: AppDimensions.iconSize16,
            variant: AppButtonVariantEnum.primary,
            expanded: true,
            onPressed: onEdit,
          ),
        ),
        // `.points-heading`
        Container(
          margin: const EdgeInsets.only(top: AppDimensions.paddingOrMargin19),
          padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin19),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: AppColors.pointsHeadingBorder, width: AppDimensions.border1),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppStrings.pointsSequence.tr, style: AppTextStyle.bold(AppDimensions.fontSize11)),
              const Icon(LucideIcons.arrowUp, size: AppDimensions.iconSize16, color: AppColors.text),
            ],
          ),
        ),
        // `p.hint`
        Padding(
          padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin10, bottom: AppDimensions.paddingOrMargin15),
          child: AppCssLineLayout(
            style: AppTextStyle.paragraph(AppDimensions.fontSize08),
            child: Text(AppStrings.pointsSequenceHint.tr, style: AppTextStyle.paragraph(AppDimensions.fontSize08)),
          ),
        ),
        if (route.nodes.isEmpty)
          AppEmptyLayout(text: AppStrings.noPointsYet.tr)
        else
          // `.read-points {margin:17px 0 25px}`: its top margin collapses with the hint's 15px (17px in all)
          Padding(
            padding: const EdgeInsets.only(
              top: AppDimensions.paddingOrMargin17 - AppDimensions.paddingOrMargin15,
              bottom: AppDimensions.paddingOrMargin25,
            ),
            child: _ReadPoints(route: route, color: color),
          ),
      ],
    );
  }
}

/// `.route-summary>span`: the label and its value (`b`) under it.
class _Fact extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _Fact({required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyle.regular(AppDimensions.fontSize09).copyWith(color: AppColors.summaryLabel)),
        Padding(
          padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin9),
          child: Text(
            value,
            style: AppTextStyle.medium(AppDimensions.fontSize12).copyWith(color: color ?? AppColors.summaryValue),
          ),
        ),
      ],
    );
  }
}

/// `.read-points`: from the destination (top) down to the origin, joined by dashed lines.
class _ReadPoints extends StatelessWidget {
  final RouteLineModel route;
  final Color color;

  const _ReadPoints({required this.route, required this.color});

  @override
  Widget build(BuildContext context) {
    final points = route.nodes.reversed.toList();
    final count = points.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < count; index++)
          _ReadPoint(
            number: count - index,
            name: points[index].name,
            // `index === n − 1 ? origin : index === 0 ? destination : stop` (the origin wins for one point)
            role: index == count - 1
                ? AppStrings.roleOrigin.tr
                : (index == 0 ? AppStrings.roleDestination.tr : AppStrings.roleStop.tr),
            color: color,
            hasConnector: index < count - 1,
          ),
      ],
    );
  }
}

/// `.read-point`: the ringed number, the name and its role, at least 66px tall.
class _ReadPoint extends StatelessWidget {
  final int number;
  final String name;
  final String role;
  final Color color;
  final bool hasConnector;

  const _ReadPoint({
    required this.number,
    required this.name,
    required this.role,
    required this.color,
    required this.hasConnector,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // `min-height:66px; align-items:center`
        Container(
          constraints: const BoxConstraints(minHeight: AppDimensions.height66),
          alignment: AlignmentDirectional.centerStart,
          child: Row(
            spacing: AppDimensions.gap12,
            children: [
              Container(
                width: AppDimensions.width26,
                height: AppDimensions.height26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: AppDimensions.border2),
                ),
                child: Text('$number', style: AppTextStyle.index11.copyWith(color: color)),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(name, style: AppTextStyle.regular(AppDimensions.fontSize11)),
                    Padding(
                      padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin7),
                      child: Text(
                        role,
                        style: AppTextStyle.regular(AppDimensions.fontSize08).copyWith(color: AppColors.readPointRole),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // `.read-point:after`: a 24px dashed line, 45px down, 12px from the right
        if (hasConnector)
          const Positioned(top: AppDimensions.position45, right: AppDimensions.position12, child: _DashedLine()),
      ],
    );
  }
}

/// `border-right:1px dashed #c8dacd`, 24px tall.
class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      size: Size(AppDimensions.width2 / 2, AppDimensions.height24),
      painter: _DashedLinePainter(),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.readPointConnector
      ..strokeWidth = AppDimensions.border1;
    // Chrome draws a 1px dashed border as 3px dashes with 3px gaps
    for (var y = 0.0; y < size.height; y += AppDimensions.dashLength * 2) {
      canvas.drawLine(
        Offset(size.width / 2, y),
        Offset(size.width / 2, math.min(y + AppDimensions.dashLength, size.height)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) => false;
}
