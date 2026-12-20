import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mekroo/app/configs/constant/app_assets.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/layouts/app_isometric_surface_layout.dart';

/// Reusable isometric van illustration preview (Floor + Shadow + Van Body)
/// perfectly anchored and responsive for Onboarding and Welcome screens.
class AppIsometricVanPreview extends StatelessWidget {
  final double width;
  final double height;
  final bool animateFloat;

  const AppIsometricVanPreview({
    super.key,
    this.width = 300.0,
    this.height = 250.0,
    this.animateFloat = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width.w,
      height: height.w,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Wooden Floor Base
          Positioned(
            top: 25.w,
            width: width.w * 0.95,
            child: Image.asset(
              AppAssets.splashFloor,
              fit: BoxFit.contain,
            ),
          ),

          // Shadow projected on floor
          Positioned(
            top: 25.w,
            width: width.w * 0.95,
            child: ClipPath(
              clipper: AppIsometricSurfaceLayout(
                corner: Offset(
                  AppDimensions.splashSurfaceCornerX.w * (width / 375),
                  AppDimensions.splashSurfaceCornerY.w * (width / 375),
                ),
                length: AppDimensions.splashSurfaceLength.w * (width / 375),
                depth: AppDimensions.splashSurfaceDepth.w * (width / 375),
                angle: AppDimensions.splashVanDriveAngle,
              ),
              child: Image.asset(
                AppAssets.splashVanShadow,
                fit: BoxFit.contain,
              ),
            ),
          ),

          // Van Body
          Positioned(
            top: 5.w,
            width: width.w * 0.88,
            child: Image.asset(
              AppAssets.splashVan,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
