import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/layouts/app_circle_button_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/features/info/suggestion/design/controller/info_suggestion_controller.dart';
import 'package:mekroo/app/features/info/suggestion/design/controller/info_suggestion_event.dart';

/// Round send button at the bottom end: grey until the form is complete, then navy.
class InfoSuggestionSendView extends GetView<InfoSuggestionController> {
  const InfoSuggestionSendView({super.key});

  @override
  Widget build(BuildContext context) {
    return PositionedDirectional(
      end: AppDimensions.paddingOrMargin16.w,
      bottom: MediaQuery.paddingOf(context).bottom + AppDimensions.paddingOrMargin16.h,
      child: Obx(() {
        final state = controller.state.value;
        final isActive = state.canSend || state.isSending;

        return AppCircleButtonLayout(
          icon: Icons.arrow_upward_rounded,
          onTap: () => controller.on(event: InfoSuggestionEvent.sendPressed()),
          semanticLabel: AppStrings.send.tr,
          size: AppDimensions.sendButtonSize.w,
          iconSize: AppDimensions.iconSize20.w,
          backgroundColor: isActive ? AppColors.primary : AppColors.fieldFill,
          iconColor: isActive ? AppColors.white : AppColors.hint,
          elevated: isActive,
          isLoading: state.isSending,
        );
      }),
    );
  }
}
