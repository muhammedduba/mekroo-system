import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';

/// Form field with its label above: a grey pill, or a rounded box when
/// [isMultiline]; white with a navy border while focused.
class AppTextFieldLayout extends StatefulWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool isMultiline;

  /// Shown in red under the field.
  final String? errorText;

  const AppTextFieldLayout({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.onChanged,
    this.keyboardType,
    this.textInputAction,
    this.isMultiline = false,
    this.errorText,
  });

  @override
  State<AppTextFieldLayout> createState() => _AppTextFieldLayoutState();
}

class _AppTextFieldLayoutState extends State<AppTextFieldLayout> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = (widget.isMultiline ? AppDimensions.formMessageHeight : AppDimensions.formFieldHeight).h;
    final radius = widget.isMultiline ? AppDimensions.radius16.r : height / 2;
    final hasError = widget.errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label,
          style: context.bodyMedium.copyWith(
            fontSize: AppDimensions.fontSize13.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimaryLight,
          ),
        ),
        SizedBox(height: AppDimensions.paddingOrMargin8.h),
        ListenableBuilder(
          listenable: _focusNode,
          builder: (context, child) {
            final isFocused = _focusNode.hasFocus;

            return AnimatedContainer(
              duration: const Duration(milliseconds: AppConstants.duration200),
              height: height,
              padding: EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingOrMargin16.w,
                vertical: (widget.isMultiline ? AppDimensions.paddingOrMargin12 : AppDimensions.zero).h,
              ),
              alignment: widget.isMultiline ? AlignmentDirectional.topStart : AlignmentDirectional.centerStart,
              decoration: BoxDecoration(
                color: isFocused ? AppColors.surfaceLight : AppColors.fieldFill,
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(
                  color: hasError
                      ? AppColors.error
                      : (isFocused ? AppColors.fieldFocus : AppColors.fieldBorder),
                  width: isFocused ? AppConstants.border1_5 : AppDimensions.thickness01,
                ),
              ),
              child: child,
            );
          },
          child: TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            onChanged: widget.onChanged,
            keyboardType: widget.isMultiline ? TextInputType.multiline : widget.keyboardType,
            textInputAction: widget.isMultiline ? TextInputAction.newline : widget.textInputAction,
            maxLines: widget.isMultiline ? null : AppConstants.maxLines01,
            expands: widget.isMultiline,
            textAlignVertical: widget.isMultiline ? TextAlignVertical.top : TextAlignVertical.center,
            cursorColor: AppColors.fieldFocus,
            style: context.bodyMedium.copyWith(
              fontSize: AppDimensions.fontSize13.sp,
              color: AppColors.textPrimaryLight,
            ),
            decoration: InputDecoration(
              isCollapsed: true,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              hintText: widget.hint,
              hintStyle: context.bodyMedium.copyWith(
                fontSize: AppDimensions.fontSize12.sp,
                color: AppColors.hint,
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: AppConstants.duration200),
          alignment: AlignmentDirectional.topStart,
          child: hasError
              ? Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: AppDimensions.paddingOrMargin12.w,
                    top: AppDimensions.paddingOrMargin4.h,
                  ),
                  child: Text(
                    widget.errorText!,
                    style: context.labelSmall.copyWith(
                      fontSize: AppDimensions.fontSize11.sp,
                      color: AppColors.error,
                    ),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
