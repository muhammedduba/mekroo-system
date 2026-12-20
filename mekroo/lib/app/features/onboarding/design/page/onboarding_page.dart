import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/layouts/app_controller_scope_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/features/onboarding/design/controller/onboarding_controller.dart';

import 'views/onboarding_content_view.dart';
import 'views/onboarding_hero_view.dart';

@RoutePage()
class OnboardingPage extends GetView<OnboardingController>
    implements AutoRouteWrapper {
  const OnboardingPage({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return AppControllerScopeLayout<OnboardingController>(child: this);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            // Top Van illustration & animated dots
            Expanded(flex: 10, child: OnboardingHeroView()),

            // Titles PageView & animated action bar
            Expanded(flex: 4, child: OnboardingContentView()),
          ],
        ),
      ),
    );
  }
}
