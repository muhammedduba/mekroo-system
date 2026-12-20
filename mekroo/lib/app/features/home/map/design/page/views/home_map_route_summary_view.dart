import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/animations/app_count_up.dart';
import 'package:mekroo/app/configs/animations/app_size_fade.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/extensions/app_route_format_extension.dart';
import 'package:mekroo/app/configs/layouts/app_sheet_header_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';
import 'package:mekroo/app/features/home/data/models/route_plan_model.dart';
import 'package:mekroo/app/features/home/map/design/controller/home_map_controller.dart';
import 'package:mekroo/app/features/home/map/design/controller/home_map_event.dart';

/// Head of the route sheet:
///
/// ```
///  2 محطة نقل - 3 كم                       (x)      <- the distance fades out when expanded
///  15     الوقت المتوقع للوصول، يتضمن ...
///  دقيقة  ...
/// ```
class HomeMapRouteSummaryView extends GetView<HomeMapController> {
  final RoutePlanModel plan;
  final double progress;

  const HomeMapRouteSummaryView({super.key, required this.plan, required this.progress});

  @override
  Widget build(BuildContext context) {
    final titleStyle = context.titleMedium.copyWith(
      fontSize: AppDimensions.fontSize15.sp,
      fontWeight: FontWeight.w700,
      color: AppColors.primary,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              AppStrings.transferStations.trParams({'count': '${plan.ridesCount}'}),
              style: titleStyle,
            ),

            // Total distance, only while collapsed
            Expanded(
              child: AppSizeFade(
                factor: 1 - progress,
                axis: Axis.horizontal,
                child: Text(
                  ' - ${plan.distanceMeters.asDistance}',
                  maxLines: AppConstants.maxLines01,
                  style: titleStyle.copyWith(fontWeight: FontWeight.w400, color: AppColors.textSecondaryLight),
                ),
              ),
            ),

            AppSheetCircleButton(
              icon: Icons.close_rounded,
              semanticLabel: AppStrings.close.tr,
              onTap: () => controller.on(event: HomeMapEvent.directionsClosed()),
            ),
          ],
        ),
        SizedBox(height: AppDimensions.paddingOrMargin10.h),
        Row(
          children: [
            _RouteTime(minutes: plan.durationMinutes),
            SizedBox(width: AppDimensions.paddingOrMargin14.w),
            Expanded(
              child: Text(
                AppStrings.routeTimeHint.tr,
                maxLines: AppConstants.maxLines03,
                overflow: TextOverflow.ellipsis,
                style: context.bodyMedium.copyWith(
                  fontSize: AppDimensions.fontSize12.sp,
                  color: AppColors.textPrimaryLight,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RouteTime extends StatelessWidget {
  final int minutes;

  const _RouteTime({required this.minutes});

  @override
  Widget build(BuildContext context) {
    final style = context.titleMedium.copyWith(
      fontSize: AppDimensions.routeTimeFontSize.sp,
      fontWeight: FontWeight.w700,
      color: AppColors.mapRouteOrange,
      height: 1.1,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Counts up to the trip time when a route arrives
        AppCountUpText(minutes, style: style),
        Text(
          AppStrings.minutes.tr,
          style: style.copyWith(fontSize: AppDimensions.fontSize12.sp, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
