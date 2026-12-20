import 'package:flutter/material.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/layouts/app_pressable_scale_layout.dart';
import 'package:mekroo/app/configs/layouts/app_status/app_loading_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_shadows.dart';

/// Round icon button, used over the map (details, location, directions) and in headers.
class AppCircleButtonLayout extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String semanticLabel;
  final double size;
  final double? iconSize;
  final Color backgroundColor;
  final Color iconColor;
  final bool elevated;

  /// Shows a spinner instead of the icon and ignores taps.
  final bool isLoading;

  const AppCircleButtonLayout({
    super.key,
    required this.icon,
    required this.onTap,
    required this.semanticLabel,
    required this.size,
    this.iconSize,
    this.backgroundColor = AppColors.surfaceLight,
    this.iconColor = AppColors.primary,
    this.elevated = true,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final glyphSize = iconSize ?? size * 0.46;

    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: AppPressableLayout(
        onTap: isLoading ? () {} : onTap,
        effect: AppPressEffect.scale,
        scale: 0.92,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: AppConstants.duration200),
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
            boxShadow: elevated ? AppShadows.floating : null,
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: AppConstants.duration200),
            child: isLoading
                ? AppLoadingLayout(key: const ValueKey(true), size: glyphSize, color: iconColor)
                : Icon(icon, key: const ValueKey(false), size: glyphSize, color: iconColor),
          ),
        ),
      ),
    );
  }
}
