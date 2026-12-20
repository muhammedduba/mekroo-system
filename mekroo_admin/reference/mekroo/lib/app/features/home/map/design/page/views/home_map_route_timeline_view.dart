import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/animations/app_timeline_morph.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/extensions/app_route_format_extension.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';
import 'package:mekroo/app/features/home/data/models/route_leg_model.dart';
import 'package:mekroo/app/features/home/data/models/route_plan_model.dart';
import 'package:mekroo/app/features/home/map/design/controller/home_map_controller.dart';
import 'package:mekroo/app/features/home/map/design/controller/home_map_event.dart';
import 'package:mekroo/app/features/home/map/design/controller/home_map_route_style.dart';

/// The legs of the route (walk, then every microbus line) on [AppTimelineMorph].
class HomeMapRouteTimelineView extends GetView<HomeMapController> {
  final RoutePlanModel plan;
  final double progress;

  const HomeMapRouteTimelineView({super.key, required this.plan, required this.progress});

  @override
  Widget build(BuildContext context) {
    return AppTimelineMorph(
      progress: progress,
      collapsedTitleStyle: context.labelSmall.copyWith(
        fontSize: AppDimensions.fontSize12.sp,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimaryLight,
      ),
      expandedTitleStyle: context.titleMedium.copyWith(
        fontSize: AppDimensions.fontSize14.sp,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimaryLight,
      ),
      trailingStyle: context.labelSmall.copyWith(
        fontSize: AppDimensions.fontSize11.sp,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondaryLight,
      ),
      detailsStyle: context.labelSmall.copyWith(
        fontSize: AppDimensions.fontSize11.sp,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondaryLight,
        height: 1.5,
      ),
      items: [
        for (var index = 0; index < plan.legs.length; index++)
          AppTimelineMorphItem(
            title: plan.legs[index].isWalk ? AppStrings.walk.tr : plan.legs[index].name,
            icon: HomeMapRouteStyle.legIcon(plan.legs[index]),
            color: HomeMapRouteStyle.legColor(plan.legs[index]),
            trailing: _infoOf(plan.legs[index]),
            details: plan.legs[index].stops.isEmpty ? null : plan.legs[index].stops.join(' - '),
            onTap: () => controller.on(event: HomeMapEvent.routeLegPressed(index)),
          ),
      ],
    );
  }

  /// "A/6 · 1.4 كم · 7 د"
  String _infoOf(RouteLegModel leg) {
    return [
      ?leg.lineCode,
      leg.distanceMeters.asDistance,
      leg.durationMinutes.asMinutes,
    ].join(' · ');
  }
}
