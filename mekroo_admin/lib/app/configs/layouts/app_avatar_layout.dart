import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_shadows.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';

/// `.avatar` and `.profile>span:first-child`: a 34px circle with a white border and a thin ring, showing "م"
/// in the font size around it ([fontSize]: 13px in the header, 11px in `.profile`).
class AppAvatarLayout extends StatelessWidget {
  final double fontSize;

  const AppAvatarLayout({super.key, this.fontSize = AppDimensions.fontSize13});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimensions.width34,
      height: AppDimensions.height34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.avatarBackground,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.white, width: AppDimensions.border3),
        boxShadow: AppShadows.avatarRing,
      ),
      child: Text(
        AppStrings.avatarInitial.tr,
        style: AppTextStyle.regular(fontSize).copyWith(color: AppColors.avatarText),
      ),
    );
  }
}
