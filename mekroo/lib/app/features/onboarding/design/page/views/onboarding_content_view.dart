import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/animations/app_animated_action_bar.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';
import 'package:mekroo/app/features/onboarding/design/controller/onboarding_controller.dart';
import 'package:mekroo/app/features/onboarding/design/controller/onboarding_event.dart';

/// Content section of Onboarding containing the carousel titles and animated action bar.
class OnboardingContentView extends GetView<OnboardingController> {
  const OnboardingContentView({super.key});

  static const List<String> _titles = [
    AppStrings.onboardingTitle1,
    AppStrings.onboardingTitle2,
    AppStrings.onboardingTitle3,
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Titles PageView
        Expanded(
          child: PageView.builder(
            controller: controller.pageController,
            itemCount: _titles.length,
            onPageChanged: (page) =>
                controller.on(event: OnboardingEvent.pageChanged(page)),
            itemBuilder: (context, index) {
              return Container(
                alignment: Alignment.topCenter,
                padding: EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingOrMargin24.w,
                  vertical: AppDimensions.paddingOrMargin12.h,
                ),
                child: Text(
                  _titles[index].tr,
                  textAlign: TextAlign.center,
                  style: context.headlineMedium.copyWith(
                    color: AppColors.primary,
                    fontSize: AppDimensions.fontSize20.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    height: 1.35,
                  ),
                ),
              );
            },
          ),
        ),

        // Action Buttons Bar
        Padding(
          padding: EdgeInsets.only(
            left: AppDimensions.paddingOrMargin24.w,
            right: AppDimensions.paddingOrMargin24.w,
            bottom: AppDimensions.paddingOrMargin32.h,
          ),
          child: Obx(
            () => AppAnimatedActionBar(
              primaryLabel: controller.state.value.isLastPage
                  ? AppStrings.start.tr
                  : AppStrings.next.tr,
              primaryIcon: Icon(
                Icons.arrow_back_rounded,
                color: AppColors.white,
                size: AppDimensions.iconSize20.w,
              ),
              onPrimaryPressed: () =>
                  controller.on(event: OnboardingEvent.next()),
              showSecondary: !controller.state.value.isFirstPage,
              secondaryIcon: Icon(
                Icons.arrow_forward_rounded,
                color: AppColors.primary,
                size: AppDimensions.iconSize20.w,
              ),
              onSecondaryPressed: () =>
                  controller.on(event: OnboardingEvent.previous()),
            ),
          ),
        ),
      ],
    );
  }
}
