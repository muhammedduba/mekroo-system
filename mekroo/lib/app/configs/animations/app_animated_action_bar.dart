import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/layouts/app_pressable_scale_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';

/// A generic, reusable animated action bar that smoothly transitions between
/// a single primary action button and a split action bar (e.g. Primary + Secondary Back/Action button).
class AppAnimatedActionBar extends StatelessWidget {
  final String primaryLabel;
  final Widget? primaryIcon;
  final VoidCallback onPrimaryPressed;
  final bool showSecondary;
  final Widget? secondaryIcon;
  final VoidCallback? onSecondaryPressed;
  final Color primaryBackgroundColor;
  final Color primaryForegroundColor;
  final Color secondaryBackgroundColor;
  final Color secondaryForegroundColor;
  final double height;
  final double secondaryButtonSize;
  final Duration animationDuration;
  final Curve animationCurve;

  const AppAnimatedActionBar({
    super.key,
    required this.primaryLabel,
    this.primaryIcon,
    required this.onPrimaryPressed,
    this.showSecondary = false,
    this.secondaryIcon,
    this.onSecondaryPressed,
    this.primaryBackgroundColor = AppColors.primary,
    this.primaryForegroundColor = AppColors.white,
    this.secondaryBackgroundColor = AppColors.surfaceLight,
    this.secondaryForegroundColor = AppColors.primary,
    this.height = 56.0,
    this.secondaryButtonSize = 56.0,
    this.animationDuration = const Duration(milliseconds: AppConstants.duration300),
    this.animationCurve = Curves.easeInOutCubicEmphasized,
  });

  @override
  Widget build(BuildContext context) {
    final double buttonHeight = height.h;
    final double secSize = secondaryButtonSize.w;
    final double spacing = AppDimensions.paddingOrMargin12.w;

    return SizedBox(
      height: buttonHeight,
      child: Row(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Animated secondary button container
          AnimatedSize(
            duration: animationDuration,
            curve: animationCurve,
            alignment: AlignmentDirectional.centerStart,
            child: showSecondary
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildSecondaryButton(context, secSize),
                      SizedBox(width: spacing),
                    ],
                  )
                : const SizedBox.shrink(),
          ),

          // Primary button (expands to fill remaining space)
          Expanded(
            child: _buildPrimaryButton(context),
          ),
        ],
      ),
    );
  }

  Widget _buildPrimaryButton(BuildContext context) {
    return AppPressableLayout(
      onTap: onPrimaryPressed,
      effect: AppPressEffect.scale,
      scale: 0.97,
      child: Container(
        decoration: BoxDecoration(
          color: primaryBackgroundColor,
          borderRadius: BorderRadius.circular(AppDimensions.paddingOrMargin28.r),
          boxShadow: [
            BoxShadow(
              color: primaryBackgroundColor.withValues(alpha: AppConstants.opacity0_3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: AppDimensions.paddingOrMargin20.w),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: AppConstants.duration200),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.0, 0.15),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: Row(
            key: ValueKey<String>(primaryLabel),
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                primaryLabel,
                style: context.titleMedium.copyWith(
                  color: primaryForegroundColor,
                  fontWeight: FontWeight.w700,
                  fontSize: AppDimensions.fontSize16.sp,
                ),
              ),
              if (primaryIcon != null) ...[
                SizedBox(width: AppDimensions.paddingOrMargin8.w),
                primaryIcon!,
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryButton(BuildContext context, double size) {
    return AppPressableLayout(
      onTap: onSecondaryPressed ?? () {},
      effect: AppPressEffect.scale,
      scale: 0.92,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: secondaryBackgroundColor,
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.borderLight.withValues(alpha: AppConstants.opacity0_7),
            width: AppConstants.border1_2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: secondaryIcon ??
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: AppDimensions.iconSize18.w,
              color: secondaryForegroundColor,
            ),
      ),
    );
  }
}
