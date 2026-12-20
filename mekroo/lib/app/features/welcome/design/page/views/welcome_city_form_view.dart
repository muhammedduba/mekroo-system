import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/animations/app_blur_reveal.dart';
import 'package:mekroo/app/configs/animations/app_fade_slide_in.dart';
import 'package:mekroo/app/configs/animations/app_spring_in.dart';
import 'package:mekroo/app/configs/animations/app_text_swap.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/layouts/app_pressable_scale_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';
import 'package:mekroo/app/features/welcome/design/controller/welcome_controller.dart';
import 'package:mekroo/app/features/welcome/design/controller/welcome_event.dart';

/// Form section of Welcome screen with Syrian governorate selector, continue button, and support link.
class WelcomeCityFormView extends GetView<WelcomeController> {
  const WelcomeCityFormView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // "المدينة" Label
        AppBlurReveal(
          delay: const Duration(milliseconds: 1050),
          child: Text(
            AppStrings.city.tr,
            style: context.labelSmall.copyWith(
              color: AppColors.textSecondaryLight,
              fontSize: AppDimensions.fontSize12.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        SizedBox(height: AppDimensions.paddingOrMargin8.h),

        // City Selector Dropdown Card (Radius matches the button radius: 28.r)
        AppBlurReveal(
          delay: const Duration(milliseconds: 1120),
          child: Obx(
            () => AppPressableLayout(
              onTap: () => _showCityPickerBottomSheet(context),
              effect: AppPressEffect.scale,
              scale: 0.98,
              child: Container(
                height: 52.h,
                padding: EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingOrMargin20.w,
                ),
                decoration: BoxDecoration(
                  color: AppColors.dividerLight,
                  borderRadius: BorderRadius.circular(AppDimensions.paddingOrMargin28.r),
                  border: Border.all(
                    color: AppColors.borderLight,
                    width: AppConstants.border1_2,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // The new city rolls in when it changes
                    AppTextSwap(
                      child: Text(
                        controller.state.value.selectedCityKey.tr,
                        key: ValueKey(controller.state.value.selectedCityKey),
                        style: context.titleMedium.copyWith(
                          color: AppColors.primary,
                          fontSize: AppDimensions.fontSize15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.textSecondaryLight,
                      size: AppDimensions.iconSize22.w,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        SizedBox(height: AppDimensions.paddingOrMargin24.h),

        // "متابعة" Primary Continue Button
        AppBlurReveal(
          delay: const Duration(milliseconds: 1190),
          from: const Offset(0, 22),
          child: AppPressableLayout(
            onTap: () => controller.on(event: WelcomeEvent.continueToHome()),
            effect: AppPressEffect.scale,
            scale: 0.97,
            child: Container(
              height: 54.h,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(AppDimensions.paddingOrMargin28.r),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: AppConstants.opacity0_3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                AppStrings.continueText.tr,
                style: context.titleMedium.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: AppDimensions.fontSize16.sp,
                ),
              ),
            ),
          ),
        ),

        SizedBox(height: AppDimensions.paddingOrMargin14.h),

        // "تواصل مع الدعم" Contact Support Action Link
        AppBlurReveal(
          delay: const Duration(milliseconds: 1260),
          child: AppPressableLayout(
            onTap: () => controller.on(event: WelcomeEvent.contactSupport()),
            effect: AppPressEffect.scale,
            scale: 0.96,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: AppDimensions.paddingOrMargin6.h),
              child: Text(
                AppStrings.contactSupport.tr,
                textAlign: TextAlign.center,
                style: context.bodyMedium.copyWith(
                  color: AppColors.textSecondaryLight,
                  fontSize: AppDimensions.fontSize13.sp,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.textSecondaryLight.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
        ),

        SizedBox(height: AppDimensions.paddingOrMargin20.h),
      ],
    );
  }

  void _showCityPickerBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceLight,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.paddingOrMargin24.r),
        ),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppDimensions.paddingOrMargin20.w,
              vertical: AppDimensions.paddingOrMargin16.h,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Modal Handle
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColors.borderLight,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                SizedBox(height: AppDimensions.paddingOrMargin16.h),

                // Modal Title
                Text(
                  AppStrings.selectCity.tr,
                  textAlign: TextAlign.center,
                  style: context.headlineMedium.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: AppDimensions.fontSize18.sp,
                  ),
                ),
                SizedBox(height: AppDimensions.paddingOrMargin16.h),

                // Governorates List
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.5,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: controller.state.value.cities.length,
                    separatorBuilder: (context, index) => const Divider(
                      height: 1,
                      color: AppColors.dividerLight,
                    ),
                    itemBuilder: (context, index) {
                      final cityKey = controller.state.value.cities[index];
                      final isSelected =
                          cityKey == controller.state.value.selectedCityKey;

                      return AppFadeSlideIn(
                        index: index,
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: AppDimensions.paddingOrMargin12.w,
                            vertical: AppDimensions.paddingOrMargin4.h,
                          ),
                          title: Text(
                            cityKey.tr,
                            style: context.titleMedium.copyWith(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textPrimaryLight,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              fontSize: AppDimensions.fontSize15.sp,
                            ),
                          ),
                          trailing: isSelected
                              ? AppSpringIn(
                                  delay: const Duration(milliseconds: 250),
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.primary,
                                    size: AppDimensions.iconSize22.w,
                                  ),
                                )
                              : null,
                          onTap: () {
                            controller.on(event: WelcomeEvent.citySelected(cityKey));
                            Navigator.pop(ctx);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
