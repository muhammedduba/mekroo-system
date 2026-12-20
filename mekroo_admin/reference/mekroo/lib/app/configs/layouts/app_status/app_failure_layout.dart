import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';

class AppErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final IconData icon;
  final String? title;
  final String? buttonText;

  const AppErrorWidget({
    super.key,
    required this.message,
    required this.onRetry,
    this.icon = Icons.error_outline_rounded,
    this.title,
    this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingOrMargin24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingOrMargin24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.error.withValues(alpha: AppConstants.opacity0_2),
                    AppColors.error.withValues(alpha: 0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.error.withValues(alpha: AppConstants.opacity0_1),
                    blurRadius: AppDimensions.radius30,
                    spreadRadius: AppDimensions.radius05,
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: AppColors.error,
                size: AppDimensions.iconSize45,
              ),
            )
                .animate(onPlay: (controller) => controller.repeat(reverse: true))
                .scale(
                  duration: const Duration(seconds: 2),
                  begin: const Offset(1, 1),
                  end: const Offset(1.1, 1.1),
                  curve: Curves.easeInOut,
                )
                .shimmer(
                  duration: const Duration(seconds: 3),
                  color: Colors.white.withValues(alpha: 0.2),
                ),

            const SizedBox(height: AppDimensions.paddingOrMargin32),

            if (title != null)
              Text(
                title!,
                textAlign: TextAlign.center,
                style: context.titleLarge.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: AppDimensions.fontSize22,
                  letterSpacing: -0.5,
                ),
              ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.3, end: 0),

            Text(
              message,
              textAlign: TextAlign.center,
              style: context.titleMedium.copyWith(
                color: AppColors.textSecondaryLight,
                height: 1.6,
                fontSize: AppDimensions.fontSize14,
              ),
            )
                .animate()
                .fadeIn(delay: 200.ms, duration: 600.ms)
                .slideY(begin: 0.3, end: 0),

            const SizedBox(height: AppDimensions.paddingOrMargin16),

            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onRetry,
                borderRadius: BorderRadius.circular(AppDimensions.radius20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.paddingOrMargin40,
                    vertical: AppDimensions.paddingOrMargin16,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryLight, Color(0xFF818CF8)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(AppDimensions.radius20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryLight.withValues(alpha: AppConstants.opacity0_4),
                        blurRadius: AppDimensions.radius20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon == Icons.lock_outline_rounded
                            ? Icons.login_rounded
                            : Icons.refresh_rounded,
                        color: Colors.white,
                        size: AppDimensions.iconSize20,
                      ),
                      const SizedBox(width: AppDimensions.paddingOrMargin8),
                      Text(
                        buttonText ?? AppStrings.retry.tr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: AppDimensions.fontSize16,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ).animate().scale(
                  delay: 400.ms,
                  duration: 500.ms,
                  curve: Curves.decelerate,
                ),
          ],
        ),
      ),
    );
  }
}
