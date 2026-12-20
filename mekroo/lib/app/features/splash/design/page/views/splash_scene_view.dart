import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/features/splash/design/controller/splash_controller.dart';

import 'splash_floor_view.dart';
import 'splash_van_shadow_view.dart';
import 'splash_van_view.dart';

class SplashSceneView extends GetView<SplashController> {
  const SplashSceneView({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: AppDimensions.splashSceneTop.h,
      left: AppDimensions.zero,
      right: AppDimensions.zero,
      height: AppDimensions.splashSceneHeight.w,
      child: const Stack(
        clipBehavior: Clip.none,
        children: [
          /// Wooden floor
          SplashFloorView(),

          /// Van shadow projected on the floor
          SplashVanShadowView(),

          /// Van body
          SplashVanView(),
        ],
      ),
    );
  }
}
