import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/layouts/app_circle_button_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';

/// Top row of a sheet: optional back button and the title at the start, close at the end.
class AppSheetHeaderLayout extends StatelessWidget {
  final String title;
  final VoidCallback onClose;
  final VoidCallback? onBack;

  const AppSheetHeaderLayout({super.key, required this.title, required this.onClose, this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppDimensions.paddingOrMargin16.w),
      child: Row(
        children: [
          if (onBack != null) ...[
            AppSheetCircleButton(icon: Icons.arrow_back_rounded, semanticLabel: AppStrings.back.tr, onTap: onBack!),
            SizedBox(width: AppDimensions.paddingOrMargin10.w),
          ],
          Expanded(
            child: Text(
              title,
              style: context.titleMedium.copyWith(
                fontSize: AppDimensions.fontSize16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          AppSheetCircleButton(icon: Icons.close_rounded, semanticLabel: AppStrings.close.tr, onTap: onClose),
        ],
      ),
    );
  }
}

/// Small grey round button of the sheets headers (back, close).
class AppSheetCircleButton extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;

  const AppSheetCircleButton({super.key, required this.icon, required this.semanticLabel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCircleButtonLayout(
      icon: icon,
      onTap: onTap,
      semanticLabel: semanticLabel,
      size: AppDimensions.sheetCloseSize.w,
      iconSize: AppDimensions.iconSize18.w,
      backgroundColor: AppColors.fieldFill,
      iconColor: AppColors.textSecondaryLight,
      elevated: false,
    );
  }
}
