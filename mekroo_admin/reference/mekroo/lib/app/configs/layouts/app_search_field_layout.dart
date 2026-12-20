import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/layouts/app_pressable_scale_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';

/// Pill shaped search / location field: grey at rest, white with a navy
/// border while focused.
///
/// * Editable when a [controller] is given (search screens).
/// * Otherwise a read-only box showing [text] (or the [hint]) that reacts to
///   [onTap] (map header, directions header).
class AppSearchFieldLayout extends StatelessWidget {
  final String hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? text;
  final Color? textColor;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? leading;
  final Widget? trailing;
  final double? height;

  const AppSearchFieldLayout({
    super.key,
    required this.hint,
    this.controller,
    this.focusNode,
    this.text,
    this.textColor,
    this.onTap,
    this.onChanged,
    this.onSubmitted,
    this.leading,
    this.trailing,
    this.height,
  });

  bool get _isEditable => controller != null;

  @override
  Widget build(BuildContext context) {
    final field = _isEditable ? _buildTextField(context) : _buildText(context);
    final node = focusNode;

    final box = node == null
        ? _buildBox(isFocused: false, child: field)
        : ListenableBuilder(
            listenable: node,
            builder: (context, _) => _buildBox(isFocused: node.hasFocus, child: field),
          );

    if (_isEditable || onTap == null) return box;
    return AppPressableLayout(onTap: onTap!, effect: AppPressEffect.scale, scale: 0.98, child: box);
  }

  Widget _buildBox({required bool isFocused, required Widget child}) {
    final boxHeight = height ?? AppDimensions.mapFieldHeight.h;

    return AnimatedContainer(
      duration: const Duration(milliseconds: AppConstants.duration200),
      height: boxHeight,
      padding: EdgeInsets.symmetric(horizontal: AppDimensions.paddingOrMargin16.w),
      decoration: BoxDecoration(
        color: isFocused ? AppColors.surfaceLight : AppColors.fieldFill,
        borderRadius: BorderRadius.circular(boxHeight / 2),
        border: Border.all(
          color: isFocused ? AppColors.fieldFocus : AppColors.fieldBorder,
          width: isFocused ? AppConstants.border1_5 : AppDimensions.thickness01,
        ),
      ),
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            SizedBox(width: AppDimensions.paddingOrMargin8.w),
          ],
          Expanded(child: child),
          if (trailing != null) ...[
            SizedBox(width: AppDimensions.paddingOrMargin8.w),
            trailing!,
          ],
        ],
      ),
    );
  }

  Widget _buildTextField(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      maxLines: AppConstants.maxLines01,
      cursorColor: AppColors.fieldFocus,
      style: _textStyle(context),
      decoration: InputDecoration(
        isCollapsed: true,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        hintText: hint,
        hintStyle: _hintStyle(context),
      ),
    );
  }

  Widget _buildText(BuildContext context) {
    final value = text ?? AppConstants.emptyText;
    final hasText = value.isNotEmpty;

    return Text(
      hasText ? value : hint,
      maxLines: AppConstants.maxLines01,
      overflow: TextOverflow.ellipsis,
      style: hasText ? _textStyle(context) : _hintStyle(context),
    );
  }

  TextStyle _textStyle(BuildContext context) => context.bodyMedium.copyWith(
        fontSize: AppDimensions.fontSize13.sp,
        fontWeight: FontWeight.w500,
        color: textColor ?? AppColors.textPrimaryLight,
      );

  TextStyle _hintStyle(BuildContext context) => context.bodyMedium.copyWith(
        fontSize: AppDimensions.fontSize13.sp,
        color: AppColors.hint,
      );
}
