import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/layouts/app_circle_button_layout.dart';
import 'package:mekroo/app/configs/layouts/app_search_field_layout.dart';
import 'package:mekroo/app/configs/layouts/map/app_map_top_fade_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/features/home/map/design/controller/home_map_controller.dart';
import 'package:mekroo/app/features/home/map/design/controller/home_map_event.dart';

/// Top of the map: search bar and the details button, over a white fade.
class HomeMapHeaderView extends GetView<HomeMapController> {
  const HomeMapHeaderView({super.key});

  @override
  Widget build(BuildContext context) {
    final height = AppDimensions.mapSearchBarHeight.h;

    return AppMapTopFadeLayout(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppDimensions.paddingOrMargin16.w,
          AppDimensions.paddingOrMargin8.h,
          AppDimensions.paddingOrMargin16.w,
          AppDimensions.zero,
        ),
        child: Row(
          children: [
            // Search bar
            Expanded(
              child: Obx(() {
                final place = controller.state.value.selectedPlace;

                return AppSearchFieldLayout(
                  hint: AppStrings.goTo.tr,
                  text: place?.label,
                  height: height,
                  onTap: () => controller.on(event: HomeMapEvent.searchPressed()),
                  trailing: place == null ? const _SearchIcon() : const _ClearSearch(),
                );
              }),
            ),
            SizedBox(width: AppDimensions.paddingOrMargin10.w),

            // Details
            AppCircleButtonLayout(
              icon: Icons.info_outline_rounded,
              onTap: () => controller.on(event: HomeMapEvent.detailsPressed()),
              semanticLabel: AppStrings.details.tr,
              size: height,
              iconSize: AppDimensions.iconSize22.w,
              backgroundColor: AppColors.fieldFill,
              iconColor: AppColors.textPrimaryLight,
              elevated: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchIcon extends StatelessWidget {
  const _SearchIcon();

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.search_rounded, size: AppDimensions.iconSize22.w, color: AppColors.hint);
  }
}

class _ClearSearch extends GetView<HomeMapController> {
  const _ClearSearch();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppStrings.clear.tr,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => controller.on(event: HomeMapEvent.searchCleared()),
        child: Icon(Icons.close_rounded, size: AppDimensions.iconSize20.w, color: AppColors.textSecondaryLight),
      ),
    );
  }
}
