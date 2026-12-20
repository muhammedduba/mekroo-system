import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/animations/app_animated_action_bar.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/layouts/app_circle_button_layout.dart';
import 'package:mekroo/app/configs/layouts/map/app_map_layout.dart';
import 'package:mekroo/app/configs/layouts/map/app_map_pin_layout.dart';
import 'package:mekroo/app/configs/layouts/map/app_map_top_fade_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';
import 'package:mekroo/app/features/home/search/design/controller/home_search_controller.dart';
import 'package:mekroo/app/features/home/search/design/controller/home_search_event.dart';

/// "Choose on map": the user moves the map under a fixed pin, then confirms.
class HomeSearchMapPickerView extends GetView<HomeSearchController> {
  const HomeSearchMapPickerView({super.key});

  @override
  Widget build(BuildContext context) {
    final barHeight = AppDimensions.mapSearchBarHeight.h;

    return Stack(
      fit: StackFit.expand,
      children: [
        AppMapLayout(
          controller: controller.pickerMap,
          initialCenter: controller.pickerInitialCenter,
          initialZoom: AppConstants.mapFocusZoom,
        ),

        // Pin whose tip marks the map center
        IgnorePointer(
          child: Center(
            child: Transform.translate(
              offset: Offset(AppDimensions.zero, -AppMapPinLayout.size / 2),
              child: const AppMapPinLayout(),
            ),
          ),
        ),

        // Back and hint, over the white fade
        Align(
          alignment: Alignment.topCenter,
          child: AppMapTopFadeLayout(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppDimensions.paddingOrMargin16.w,
                AppDimensions.paddingOrMargin8.h,
                AppDimensions.paddingOrMargin16.w,
                AppDimensions.zero,
              ),
              child: Row(
                children: [
                  AppCircleButtonLayout(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => controller.on(event: HomeSearchEvent.backPressed()),
                    semanticLabel: AppStrings.back.tr,
                    size: barHeight,
                    iconSize: AppDimensions.iconSize22.w,
                    backgroundColor: AppColors.fieldFill,
                    iconColor: AppColors.textPrimaryLight,
                    elevated: false,
                  ),
                  SizedBox(width: AppDimensions.paddingOrMargin10.w),
                  Expanded(
                    child: Container(
                      height: barHeight,
                      alignment: AlignmentDirectional.centerStart,
                      padding: EdgeInsets.symmetric(horizontal: AppDimensions.paddingOrMargin16.w),
                      decoration: BoxDecoration(
                        color: AppColors.fieldFill,
                        borderRadius: BorderRadius.circular(barHeight / 2),
                        border: Border.all(color: AppColors.fieldBorder),
                      ),
                      child: Text(
                        AppStrings.moveMapToChoose.tr,
                        maxLines: AppConstants.maxLines01,
                        overflow: TextOverflow.ellipsis,
                        style: context.bodyMedium.copyWith(
                          fontSize: AppDimensions.fontSize13.sp,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Confirm
        Positioned(
          left: AppDimensions.paddingOrMargin16.w,
          right: AppDimensions.paddingOrMargin16.w,
          bottom: MediaQuery.paddingOf(context).bottom + AppDimensions.paddingOrMargin24.h,
          child: AppAnimatedActionBar(
            primaryLabel: AppStrings.confirmLocation.tr,
            onPrimaryPressed: () => controller.on(event: HomeSearchEvent.mapPointConfirmed()),
          ),
        ),
      ],
    );
  }
}
