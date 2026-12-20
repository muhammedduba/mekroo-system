import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/features/home/data/models/route_plan_model.dart';

import 'home_map_route_summary_view.dart';
import 'home_map_route_timeline_view.dart';

/// Content of the route sheet for a [progress]: 0 collapsed, 1 expanded.
class HomeMapRouteDetailsView extends StatelessWidget {
  final RoutePlanModel plan;
  final double progress;

  const HomeMapRouteDetailsView({super.key, required this.plan, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Transfer stations, distance, trip time
        HomeMapRouteSummaryView(plan: plan, progress: progress),

        Padding(
          padding: EdgeInsets.symmetric(vertical: AppDimensions.paddingOrMargin14.h),
          child: const Divider(
            height: AppDimensions.height01,
            thickness: AppDimensions.thickness01,
            color: AppColors.borderLight,
          ),
        ),

        // Legs timeline: horizontal strip -> vertical list with details
        HomeMapRouteTimelineView(plan: plan, progress: progress),
      ],
    );
  }
}
