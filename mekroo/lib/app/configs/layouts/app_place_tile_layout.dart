import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/layouts/app_pressable_scale_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';

/// A row of the search lists: icon, title, optional subtitle and a chevron.
class AppPlaceTileLayout extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final Color iconColor;
  final Color titleColor;

  /// Flips the icon in RTL (for arrows that point in the reading direction).
  final bool mirrorIcon;

  /// Replaces the chevron, e.g. with a loader.
  final Widget? trailing;

  const AppPlaceTileLayout({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.iconColor = AppColors.textPrimaryLight,
    this.titleColor = AppColors.textPrimaryLight,
    this.mirrorIcon = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final hasSubtitle = subtitle != null && subtitle!.isNotEmpty;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return AppPressableLayout(
      onTap: onTap,
      effect: AppPressEffect.containerColor,
      backgroundColor: AppColors.transparent,
      pressedBackgroundColor: AppColors.fieldFill,
      radius: AppDimensions.zero,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingOrMargin16.w,
          vertical: AppDimensions.paddingOrMargin14.h,
        ),
        child: Row(
          children: [
            Transform.flip(
              flipX: mirrorIcon && isRtl,
              child: Icon(icon, size: AppDimensions.iconSize20.w, color: iconColor),
            ),
            SizedBox(width: AppDimensions.paddingOrMargin12.w),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: AppConstants.maxLines01,
                    overflow: TextOverflow.ellipsis,
                    style: context.bodyMedium.copyWith(
                      fontSize: AppDimensions.fontSize13.sp,
                      fontWeight: FontWeight.w500,
                      color: titleColor,
                    ),
                  ),
                  if (hasSubtitle)
                    Text(
                      subtitle!,
                      maxLines: AppConstants.maxLines01,
                      overflow: TextOverflow.ellipsis,
                      style: context.labelSmall.copyWith(
                        fontSize: AppDimensions.fontSize11.sp,
                        fontWeight: FontWeight.w400,
                        color: AppColors.hint,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(width: AppDimensions.paddingOrMargin8.w),
            trailing ??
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
    );
  }
}
