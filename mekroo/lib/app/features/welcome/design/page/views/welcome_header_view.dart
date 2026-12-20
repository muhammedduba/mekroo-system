import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/animations/app_blur_reveal.dart';
import 'package:mekroo/app/configs/animations/app_drive_in.dart';
import 'package:mekroo/app/configs/constant/app_assets.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';
import 'package:mekroo/app/features/welcome/design/controller/welcome_controller.dart';

/// Top Header section of the Welcome screen with App title, single full van image, and welcome messages below it.
class WelcomeHeaderView extends GetView<WelcomeController> {
  const WelcomeHeaderView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(height: AppDimensions.paddingOrMargin16.h),

        // Brand Title "مكروو"
        AppBlurReveal(
          child: Text(
            AppStrings.appName.tr,
            style: context.headlineLarge.copyWith(
              color: AppColors.primary,
              fontSize: AppDimensions.fontSize24.sp,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
        ),

        SizedBox(height: AppDimensions.paddingOrMargin16.h),

        // Full Van on wooden deck single image
        AppDriveIn(
          delay: const Duration(milliseconds: 150),
          child: Image.asset(
            AppAssets.welcomeVan,
            height: 200.h,
            fit: BoxFit.contain,
          ),
        ),

        SizedBox(height: AppDimensions.paddingOrMargin20.h),

        // Welcome Headline "اهلا بك في تطبيق مكروو"
        AppBlurReveal(
          delay: const Duration(milliseconds: 900),
          child: Text(
            AppStrings.welcomeToMekroo.tr,
            textAlign: TextAlign.center,
            style: context.headlineMedium.copyWith(
              color: AppColors.primary,
              fontSize: AppDimensions.fontSize20.sp,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),

        SizedBox(height: AppDimensions.paddingOrMargin6.h),

        // Subtitle "اختر مدينة للمتابعة"
        AppBlurReveal(
          delay: const Duration(milliseconds: 1000),
          child: Text(
            AppStrings.selectCityToContinue.tr,
            textAlign: TextAlign.center,
            style: context.bodyMedium.copyWith(
              color: AppColors.textSecondaryLight,
              fontSize: AppDimensions.fontSize13.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
