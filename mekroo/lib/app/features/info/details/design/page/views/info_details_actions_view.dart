import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/animations/app_fade_slide_in.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/layouts/app_menu_button_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/features/info/details/design/controller/info_details_controller.dart';
import 'package:mekroo/app/features/info/details/design/controller/info_details_event.dart';

/// The two groups of actions of the details sheet.
class InfoDetailsActionsView extends GetView<InfoDetailsController> {
  const InfoDetailsActionsView({super.key});

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(height: AppDimensions.paddingOrMargin10.h);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _GroupDivider(),
        AppFadeSlideIn(
          index: 4,
          child: AppMenuButtonLayout(
            label: AppStrings.sendSuggestion.tr,
            onTap: () => controller.on(event: InfoDetailsEvent.suggestionPressed()),
          ),
        ),
        gap,
        AppFadeSlideIn(
          index: 5,
          child: AppMenuButtonLayout(
            label: AppStrings.offlineMaps.tr,
            onTap: () => controller.on(event: InfoDetailsEvent.offlineMapsPressed()),
          ),
        ),
        const _GroupDivider(),
        AppFadeSlideIn(
          index: 6,
          child: AppMenuButtonLayout(
            label: AppStrings.rateApp.tr,
            onTap: () => controller.on(event: InfoDetailsEvent.rateAppPressed()),
          ),
        ),
        gap,
        AppFadeSlideIn(
          index: 7,
          child: AppMenuButtonLayout(
            label: AppStrings.shareApp.tr,
            onTap: () => controller.on(event: InfoDetailsEvent.shareAppPressed()),
          ),
        ),
      ],
    );
  }
}

class _GroupDivider extends StatelessWidget {
  const _GroupDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppDimensions.paddingOrMargin24.h),
      child: const Divider(
        height: AppDimensions.height01,
        thickness: AppDimensions.thickness01,
        color: AppColors.borderLight,
      ),
    );
  }
}
