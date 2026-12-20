import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/animations/app_morph_sheet.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/enums/state_app_enum.dart';
import 'package:mekroo/app/configs/layouts/app_status/app_loading_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_shadows.dart';
import 'package:mekroo/app/features/home/map/design/controller/home_map_controller.dart';

import 'home_map_route_details_view.dart';

/// Bottom sheet with the route details: its height follows the content, and
/// dragging it up morphs the summary into the full details.
class HomeMapRouteSheetView extends GetView<HomeMapController> {
  const HomeMapRouteSheetView({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final maxHeight = media.size.height - media.padding.top - AppDimensions.routeSheetHeaderReserve.h;

    return Positioned(
      left: AppDimensions.zero,
      right: AppDimensions.zero,
      bottom: AppDimensions.zero,
      child: Obx(() {
        final state = controller.state.value;
        final plan = state.isDirections ? state.routePlan : null;
        final isLoading = state.isDirections && plan == null && state.routeStatus == StateAppEnum.loading;

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: AppConstants.duration350),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.bottomCenter,
            children: [...previous, ?current],
          ),
          transitionBuilder: (child, animation) => SlideTransition(
            position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(animation),
            child: child,
          ),
          child: plan != null
              ? AppMorphSheet(
                  key: ValueKey(plan),
                  controller: controller.routeSheetAnimation,
                  maxHeight: maxHeight,
                  padding: EdgeInsets.fromLTRB(
                    AppDimensions.paddingOrMargin16.w,
                    AppDimensions.zero,
                    AppDimensions.paddingOrMargin16.w,
                    media.padding.bottom + AppDimensions.paddingOrMargin16.h,
                  ),
                  builder: (context, progress) => HomeMapRouteDetailsView(plan: plan, progress: progress),
                )
              : isLoading
                  ? const _RouteLoading()
                  : const SizedBox.shrink(),
        );
      }),
    );
  }
}

class _RouteLoading extends StatelessWidget {
  const _RouteLoading();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom + AppDimensions.paddingOrMargin24.h,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingOrMargin24.w,
        vertical: AppDimensions.paddingOrMargin16.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppDimensions.radius24.r),
        boxShadow: AppShadows.floating,
      ),
      child: AppLoadingLayout(
        type: AppLoadingType.threeBounce,
        size: AppDimensions.iconSize20.w,
        color: AppColors.primary,
      ),
    );
  }
}
