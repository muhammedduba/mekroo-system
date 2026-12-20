import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/animations/app_blur_reveal.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/layouts/app_place_tile_layout.dart';
import 'package:mekroo/app/configs/layouts/app_status/app_loading_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/features/home/search/design/controller/home_search_controller.dart';
import 'package:mekroo/app/features/home/search/design/controller/home_search_event.dart';

/// Direction mode shortcuts in a bordered card: "Your location" and "Choose on map".
class HomeSearchQuickActionsView extends GetView<HomeSearchController> {
  const HomeSearchQuickActionsView({super.key});

  @override
  Widget build(BuildContext context) {
    // Comes in just after the page, like the first line of an answer
    return AppBlurReveal(
      delay: const Duration(milliseconds: 120),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: AppDimensions.paddingOrMargin16.w),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimensions.quickActionsRadius.r),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Column(
          children: [
            Obx(
              () => AppPlaceTileLayout(
                icon: Icons.near_me_outlined,
                mirrorIcon: true,
                title: AppStrings.yourLocation.tr,
                onTap: () => controller.on(event: HomeSearchEvent.currentLocationPressed()),
                trailing: controller.state.value.isLocating
                    ? SizedBox.square(
                        dimension: AppDimensions.iconSize18.w,
                        child: AppLoadingLayout(size: AppDimensions.iconSize18.w, color: AppColors.fieldFocus),
                      )
                    : null,
              ),
            ),
            Divider(
              height: AppDimensions.height01,
              thickness: AppDimensions.thickness01,
              indent: AppDimensions.paddingOrMargin16.w,
              endIndent: AppDimensions.paddingOrMargin16.w,
              color: AppColors.borderLight,
            ),
            AppPlaceTileLayout(
              icon: Icons.map_outlined,
              title: AppStrings.chooseOnMap.tr,
              onTap: () => controller.on(event: HomeSearchEvent.chooseOnMapPressed()),
            ),
          ],
        ),
      ),
    );
  }
}
