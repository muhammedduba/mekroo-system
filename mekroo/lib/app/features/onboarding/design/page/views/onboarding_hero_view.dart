import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/animations/app_animated_dots_indicator.dart';
import 'package:mekroo/app/configs/animations/app_blur_reveal.dart';
import 'package:mekroo/app/configs/animations/app_drive_in.dart';
import 'package:mekroo/app/configs/constant/app_assets.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/features/onboarding/design/controller/onboarding_controller.dart';

/// Top Hero section of Onboarding containing the onboarding half van image and animated carousel dots below it.
class OnboardingHeroView extends GetView<OnboardingController> {
  const OnboardingHeroView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: AppDimensions.paddingOrMargin20.h),

        // Half Van illustration on wooden deck
        Expanded(
          flex: 3,
          child: Align(
            alignment: AlignmentGeometry.centerStart,
            // Drives in from the edge and parks, rocking on its suspension
            child: AppDriveIn(
              distance: 260,
              child: Image.asset(
                AppAssets.onboardingVan,
                fit: BoxFit.contain,
                alignment: Alignment.center,
              ),
            ),
          ),
        ),

        SizedBox(height: AppDimensions.paddingOrMargin24.h),

        // Animated Dots Indicator (placed below the image)
        AppBlurReveal(
          delay: const Duration(milliseconds: 900),
          child: Obx(
            () => AppAnimatedDotsIndicator(
              count: controller.state.value.totalPages,
              currentIndex: controller.state.value.currentPage,
              activeColor: AppColors.accent,
              inactiveColor: AppColors.borderLight,
              dotWidth: 7,
              dotHeight: 7,
              spacing: 6,
              borderRadius: 3.5,
              onDotTapped: (index) {
                controller.pageController.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOutCubic,
                );
              },
            ),
          ),
        ),

        SizedBox(height: AppDimensions.paddingOrMargin16.h),
      ],
    );
  }
}
