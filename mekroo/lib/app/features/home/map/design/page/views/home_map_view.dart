import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/animations/app_spring_in.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/layouts/app_circle_button_layout.dart';
import 'package:mekroo/app/configs/layouts/map/app_map_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/features/home/map/design/controller/home_map_controller.dart';
import 'package:mekroo/app/features/home/map/design/controller/home_map_event.dart';

/// The map, opened on the selected governorate, with the location and directions buttons.
class HomeMapView extends GetView<HomeMapController> {
  const HomeMapView({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AppMapLayout(
          controller: controller.map,
          initialCenter: controller.state.value.governorate.center,
        ),
        const _MapActions(),
      ],
    );
  }
}

/// Location button over the directions button, hidden while showing a route.
class _MapActions extends GetView<HomeMapController> {
  const _MapActions();

  static const Duration _popDelay = Duration(milliseconds: AppConstants.duration400);

  @override
  Widget build(BuildContext context) {
    return PositionedDirectional(
      start: AppDimensions.paddingOrMargin16.w,
      bottom: MediaQuery.paddingOf(context).bottom + AppDimensions.mapActionsBottom.h,
      child: Obx(() {
        final state = controller.state.value;
        final isVisible = !state.isDirections;

        return IgnorePointer(
          ignoring: !isVisible,
          child: AnimatedSlide(
            offset: isVisible ? Offset.zero : const Offset(0, 0.3),
            duration: const Duration(milliseconds: AppConstants.duration300),
            curve: Curves.easeOutCubic,
            child: AnimatedOpacity(
              opacity: isVisible ? AppConstants.opacity01 : AppConstants.opacity00,
              duration: const Duration(milliseconds: AppConstants.duration250),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Both pop in once the map is there, one after the other
                  AppSpringIn(
                    delay: _popDelay,
                    child: AppCircleButtonLayout(
                      icon: Icons.my_location_rounded,
                      onTap: () => controller.on(event: HomeMapEvent.myLocationPressed()),
                      semanticLabel: AppStrings.locateMe.tr,
                      size: AppDimensions.mapLocationButtonSize.w,
                      iconColor: state.userLocation == null ? AppColors.primary : AppColors.mapBlue,
                      isLoading: state.isLocating,
                    ),
                  ),
                  SizedBox(height: AppDimensions.paddingOrMargin12.h),
                  AppSpringIn(
                    index: 1,
                    delay: _popDelay,
                    child: AppCircleButtonLayout(
                      icon: Icons.directions_rounded,
                      onTap: () => controller.on(event: HomeMapEvent.directionsPressed()),
                      semanticLabel: AppStrings.directions.tr,
                      size: AppDimensions.mapDirectionButtonSize.w,
                      backgroundColor: AppColors.primary,
                      iconColor: AppColors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
