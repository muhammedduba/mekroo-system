import 'package:flutter/material.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

/// `.live-dot` and `.save-state i`: a 6px dot (#39aa65, or #d99936 for unsaved changes).
class AppLiveDotLayout extends StatelessWidget {
  final Color color;
  final double size;

  const AppLiveDotLayout({super.key, this.color = AppColors.live, this.size = AppDimensions.width6});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      // The saved → unsaved color change fades instead of jumping
      duration: context.fade(AppConstants.hoverDuration),
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
