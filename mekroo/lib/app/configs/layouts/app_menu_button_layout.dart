import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/layouts/app_pressable_scale_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';

/// Grey rounded row with a label and a chevron (menus of the sheets).
class AppMenuButtonLayout extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const AppMenuButtonLayout({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: AppPressableLayout(
        onTap: onTap,
        effect: AppPressEffect.scale,
        scale: 0.98,
        child: Container(
          height: AppDimensions.menuButtonHeight.h,
          padding: EdgeInsets.symmetric(horizontal: AppDimensions.paddingOrMargin16.w),
          decoration: BoxDecoration(
            color: AppColors.fieldFill,
            borderRadius: BorderRadius.circular(AppDimensions.radius12.r),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: AppConstants.maxLines01,
                  overflow: TextOverflow.ellipsis,
                  style: context.bodyMedium.copyWith(
                    fontSize: AppDimensions.fontSize13.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
              ),
              // Points right in both directions, like the design.
              Icon(
                Icons.chevron_right_rounded,
                size: AppDimensions.iconSize18.w,
                color: AppColors.hint,
                textDirection: TextDirection.ltr,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
