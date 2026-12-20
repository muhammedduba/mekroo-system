import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';

/// `footer`: "مكروو — إدارة شبكة النقل" and, except at ≤650, the tagline at the other end.
class ShellFooterView extends StatelessWidget {
  const ShellFooterView({super.key});

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyle.regular(AppDimensions.fontSize09).copyWith(color: AppColors.footer);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingOrMargin25),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(AppStrings.footerText.tr, style: style)),
          if (!context.isMobile) Flexible(child: Text(AppStrings.footerTagline.tr, style: style)),
        ],
      ),
    );
  }
}
