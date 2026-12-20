import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';

/// Grab bar on top of a bottom sheet, in a touch area of [height].
class AppSheetHandleLayout extends StatelessWidget {
  final double height;
  final VoidCallback? onTap;
  final GestureDragUpdateCallback? onVerticalDragUpdate;
  final GestureDragEndCallback? onVerticalDragEnd;

  const AppSheetHandleLayout({
    super.key,
    required this.height,
    this.onTap,
    this.onVerticalDragUpdate,
    this.onVerticalDragEnd,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onVerticalDragUpdate: onVerticalDragUpdate,
      onVerticalDragEnd: onVerticalDragEnd,
      child: SizedBox(
        height: height,
        child: Center(
          child: Container(
            width: AppDimensions.routeSheetHandleWidth.w,
            height: AppDimensions.routeSheetHandleHeight.h,
            decoration: BoxDecoration(
              color: AppColors.grey.withValues(alpha: AppConstants.opacity0_4),
              borderRadius: BorderRadius.circular(AppDimensions.radius02.r),
            ),
          ),
        ),
      ),
    );
  }
}
