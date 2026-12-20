import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';
import 'package:mekroo/app/features/splash/design/controller/splash_controller.dart';

import 'splash_loading_view.dart';

class SplashBrandView extends GetView<SplashController> {
  const SplashBrandView({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: AppDimensions.splashBrandLeft.w,
      top: AppDimensions.splashBrandTop.h,
      child: FadeTransition(
        opacity: controller.introAnimation,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppDimensions.paddingOrMargin12.h,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// App name
            Text(
              AppStrings.appName.tr,
              style: context.displayLarge.copyWith(
                fontSize: AppDimensions.splashBrandFontSize.sp,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),

            /// Loading
            const SplashLoadingView(),
          ],
        ),
      ),
    );
  }
}
