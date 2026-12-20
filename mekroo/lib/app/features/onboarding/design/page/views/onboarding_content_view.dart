import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/animations/app_animated_action_bar.dart';
import 'package:mekroo/app/configs/animations/app_blur_reveal.dart';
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
              return _ParallaxTitle(
                page: controller.pageController,
                index: index,
                child: Container(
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
          child: AppBlurReveal(
            delay: const Duration(milliseconds: 1000),
            from: const Offset(0, 24),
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
        ),
      ],
    );
  }
}

/// A title that follows the swipe with depth: the leaving one lags behind the
/// page, shrinks, fades and blurs, the coming one sharpens in its place.
/// At rest it is exactly the plain title.
class _ParallaxTitle extends StatelessWidget {
  final PageController page;
  final int index;
  final Widget child;

  const _ParallaxTitle({required this.page, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: page,
      // The first title also appears like text in the Claude app.
      child: index == 0 ? AppBlurReveal(delay: const Duration(milliseconds: 700), child: child) : child,
      builder: (context, child) {
        final current = page.hasClients && page.position.haveDimensions ? page.page ?? 0 : 0.0;
        final delta = (current - index).clamp(-1.0, 1.0);
        final distance = delta.abs();

        final isRtl = Directionality.of(context) == TextDirection.rtl;
        final width = MediaQuery.sizeOf(context).width;
        final blur = distance * 6;

        return Opacity(
          opacity: (1 - distance * 1.2).clamp(0.0, 1.0),
          child: Transform.translate(
            // Moves back 35% of the swipe: the text lags behind the page.
            offset: Offset((isRtl ? -1 : 1) * delta * width * 0.35, 0),
            child: Transform.scale(
              scale: 1 - distance * 0.08,
              child: ImageFiltered(
                enabled: blur > 0.2,
                imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}
