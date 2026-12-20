import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/enums/suggestion_field_enum.dart';
import 'package:mekroo/app/configs/layouts/app_text_field_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';
import 'package:mekroo/app/features/info/suggestion/design/controller/info_suggestion_controller.dart';
import 'package:mekroo/app/features/info/suggestion/design/controller/info_suggestion_event.dart';

/// Reply time note, then name, email, title and message.
class InfoSuggestionFormView extends GetView<InfoSuggestionController> {
  const InfoSuggestionFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(height: AppDimensions.paddingOrMargin16.h);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _ReplyNote(),
        SizedBox(height: AppDimensions.paddingOrMargin20.h),
        _field(
          SuggestionFieldEnum.name,
          label: AppStrings.name.tr,
          hint: AppStrings.nameHint.tr,
          keyboardType: TextInputType.name,
        ),
        gap,
        Obx(
          () => _field(
            SuggestionFieldEnum.email,
            label: AppStrings.email.tr,
            hint: AppStrings.emailHint.tr,
            keyboardType: TextInputType.emailAddress,
            errorText: controller.state.value.hasEmailError ? AppStrings.invalidEmail.tr : null,
          ),
        ),
        gap,
        _field(
          SuggestionFieldEnum.title,
          label: AppStrings.suggestionTitle.tr,
          hint: AppStrings.suggestionTitleHint.tr,
        ),
        gap,
        _field(
          SuggestionFieldEnum.message,
          label: AppStrings.message.tr,
          hint: AppStrings.messageHint.tr,
          isMultiline: true,
        ),
      ],
    );
  }

  Widget _field(
    SuggestionFieldEnum field, {
    required String label,
    required String hint,
    TextInputType? keyboardType,
    bool isMultiline = false,
    String? errorText,
  }) {
    return AppTextFieldLayout(
      label: label,
      hint: hint,
      controller: controller.textControllers[field]!,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.next,
      isMultiline: isMultiline,
      errorText: errorText,
      onChanged: (value) => controller.on(event: InfoSuggestionEvent.fieldChanged(field, value)),
    );
  }
}

class _ReplyNote extends StatelessWidget {
  const _ReplyNote();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: AppDimensions.paddingOrMargin2.h),
          child: Icon(Icons.info_outline_rounded, size: AppDimensions.iconSize16.w, color: AppColors.textSecondaryLight),
        ),
        SizedBox(width: AppDimensions.paddingOrMargin6.w),
        Expanded(
          child: Text(
            AppStrings.suggestionNote.tr,
            style: context.bodyMedium.copyWith(
              fontSize: AppDimensions.fontSize11.sp,
              color: AppColors.textSecondaryLight,
              height: 1.7,
            ),
          ),
        ),
      ],
    );
  }
}
