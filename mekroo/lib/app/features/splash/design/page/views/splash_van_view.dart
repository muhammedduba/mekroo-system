import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_assets.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/features/splash/design/controller/splash_controller.dart';

class SplashVanView extends GetView<SplashController> {
  const SplashVanView({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: AppDimensions.splashVanLeft.w,
      top: AppDimensions.splashVanTop.w,
      width: AppDimensions.splashVanWidth.w,
      child: AnimatedBuilder(
        animation: controller.animationController,
        builder: (context, child) {
          final frame = controller.driveFrame;
          final offset =
              frame.offsetAlong(AppDimensions.splashVanDriveAngle) +
              Offset(AppDimensions.zero, frame.vibration);

          return Transform.translate(
            offset: offset * 1.w,
            child: Transform(
              alignment: Alignment.centerRight,
              transform: Matrix4.identity()..setEntry(1, 0, -frame.pitch),
              child: child,
            ),
          );
        },
        child: Image.asset(AppAssets.splashVan, fit: BoxFit.fill),
      ),
    );
  }
}
