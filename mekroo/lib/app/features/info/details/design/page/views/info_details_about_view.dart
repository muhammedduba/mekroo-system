import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/animations/app_blur_reveal.dart';
import 'package:mekroo/app/configs/animations/app_spring_in.dart';
import 'package:mekroo/app/configs/constant/app_assets.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';
import 'package:mekroo/app/features/info/details/design/controller/info_details_controller.dart';

/// Flag and emblem, what the project is, and the app version.
class InfoDetailsAboutView extends GetView<InfoDetailsController> {
  const InfoDetailsAboutView({super.key});

  @override
  Widget build(BuildContext context) {
    final symbolHeight = AppDimensions.infoSymbolHeight.h;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppSpringIn(
              delay: const Duration(milliseconds: 200),
              child: Image.asset(AppAssets.syriaFlag, height: symbolHeight, fit: BoxFit.contain),
            ),
            SizedBox(width: AppDimensions.paddingOrMargin40.w),
            AppSpringIn(
              index: 1,
              delay: const Duration(milliseconds: 200),
              child: Image.asset(AppAssets.syriaEmblem, height: symbolHeight, fit: BoxFit.contain),
            ),
          ],
        ),
        SizedBox(height: AppDimensions.paddingOrMargin20.h),
        AppBlurReveal(
          delay: const Duration(milliseconds: 300),
          child: Text(
            AppStrings.aboutProject.tr,
            textAlign: TextAlign.center,
            style: context.bodyMedium.copyWith(
              fontSize: AppDimensions.fontSize13.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.primary,
              height: 1.8,
            ),
          ),
        ),
        SizedBox(height: AppDimensions.paddingOrMargin16.h),
        Obx(() {
          final version = controller.state.value.version;
          return Text(
            version.isEmpty ? AppConstants.emptyText : AppStrings.appVersion.trParams({'version': version}),
            textAlign: TextAlign.center,
            style: context.bodyMedium.copyWith(
              fontSize: AppDimensions.fontSize12.sp,
              color: AppColors.textPrimaryLight,
            ),
          );
        }),
      ],
    );
  }
}
