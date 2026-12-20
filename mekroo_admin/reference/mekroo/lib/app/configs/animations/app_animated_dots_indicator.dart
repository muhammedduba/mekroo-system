import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';

/// A generic, reusable animated dots indicator widget that smoothly transitions
/// size, width, and color when navigating between pages or carousel items.
class AppAnimatedDotsIndicator extends StatelessWidget {
  final int count;
  final int currentIndex;
  final Color activeColor;
  final Color inactiveColor;
  final double dotWidth;
  final double? activeDotWidth;
  final double dotHeight;
  final double spacing;
  final double borderRadius;
  final Duration animationDuration;
  final Curve animationCurve;
  final ValueChanged<int>? onDotTapped;

  const AppAnimatedDotsIndicator({
    super.key,
    required this.count,
    required this.currentIndex,
    this.activeColor = AppColors.accent,
    this.inactiveColor = AppColors.borderLight,
    this.dotWidth = 8.0,
    this.activeDotWidth,
    this.dotHeight = 8.0,
    this.spacing = 6.0,
    this.borderRadius = 4.0,
    this.animationDuration = const Duration(milliseconds: AppConstants.duration300),
    this.animationCurve = Curves.easeOutCubic,
    this.onDotTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final bool isActive = index == currentIndex;
        final double width = (isActive ? (activeDotWidth ?? dotWidth) : dotWidth).w;
        final double height = dotHeight.w;
        final double space = (index == count - 1 ? 0 : spacing).w;

        return GestureDetector(
          onTap: onDotTapped != null ? () => onDotTapped!(index) : null,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: EdgeInsetsDirectional.only(end: space),
            child: AnimatedContainer(
              duration: animationDuration,
              curve: animationCurve,
              width: width,
              height: height,
              decoration: BoxDecoration(
                color: isActive ? activeColor : inactiveColor,
                borderRadius: BorderRadius.circular(borderRadius.r),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: activeColor.withValues(alpha: AppConstants.opacity0_3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
            ),
          ),
        );
      }),
    );
  }
}
