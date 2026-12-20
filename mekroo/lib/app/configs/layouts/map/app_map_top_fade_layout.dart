import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';

/// White veil fading out over the top of the map, under the header content,
/// so the fields read well whatever the map shows.
///
/// The veil ignores touches: the map stays draggable everywhere around the content.
class AppMapTopFadeLayout extends StatelessWidget {
  final Widget child;

  const AppMapTopFadeLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0, 0.65, 1],
                  colors: [
                    AppColors.surfaceLight.withValues(alpha: AppConstants.opacity0_9),
                    AppColors.surfaceLight.withValues(alpha: AppConstants.opacity0_7),
                    AppColors.surfaceLight.withValues(alpha: AppConstants.opacity00),
                  ],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.only(bottom: AppDimensions.mapHeaderFadeExtent.h),
            child: child,
          ),
        ),
      ],
    );
  }
}
