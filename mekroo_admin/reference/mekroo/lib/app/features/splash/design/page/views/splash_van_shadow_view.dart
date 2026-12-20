import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_assets.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/layouts/app_isometric_surface_layout.dart';
import 'package:mekroo/app/features/splash/design/controller/splash_controller.dart';

class SplashVanShadowView extends GetView<SplashController> {
  const SplashVanShadowView({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: ClipPath(
        clipper: AppIsometricSurfaceLayout(
          corner: Offset(
            AppDimensions.splashSurfaceCornerX.w,
            AppDimensions.splashSurfaceCornerY.w,
          ),
          length: AppDimensions.splashSurfaceLength.w,
          depth: AppDimensions.splashSurfaceDepth.w,
          angle: AppDimensions.splashVanDriveAngle,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: AppDimensions.splashVanLeft.w,
              top: AppDimensions.splashVanTop.w,
              width: AppDimensions.splashVanWidth.w,
              child: AnimatedBuilder(
                animation: controller.animationController,
                builder: (context, child) {
                  final offset = controller.driveFrame.offsetAlong(
                    AppDimensions.splashVanDriveAngle,
                  );

                  return Transform.translate(
                    offset: offset * 1.w,
                    child: child,
                  );
                },
                child: Image.asset(AppAssets.splashVanShadow, fit: BoxFit.fill),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
