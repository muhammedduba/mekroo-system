import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';

/// Small grey title above a list section (e.g. "Recent").
class AppSectionTitleLayout extends StatelessWidget {
  final String title;

  const AppSectionTitleLayout({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppDimensions.paddingOrMargin16.w,
        AppDimensions.paddingOrMargin16.h,
        AppDimensions.paddingOrMargin16.w,
        AppDimensions.paddingOrMargin4.h,
      ),
      child: Text(
        title,
        style: context.labelSmall.copyWith(
          fontSize: AppDimensions.fontSize13.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondaryLight,
        ),
      ),
    );
  }
}
