import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_assets.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/features/splash/design/controller/splash_controller.dart';

class SplashFloorView extends GetView<SplashController> {
  const SplashFloorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: AppDimensions.zero,
      left: AppDimensions.splashFloorLeft.w,
      width: AppDimensions.splashFloorWidth.w,
      child: FadeTransition(
        opacity: controller.introAnimation,
        child: Image.asset(AppAssets.splashFloor, fit: BoxFit.fill),
      ),
    );
  }
}
