import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/configs/layouts/app_css_line_layout.dart';

/// `.info-box`: "كيف يُحسب الوقت؟" and its two paragraphs (their 12px bottom margins stay inside the padding).
class SettingsInfoBoxView extends StatelessWidget {
  const SettingsInfoBoxView({super.key});

  @override
  Widget build(BuildContext context) {
    final paragraph = AppTextStyle.paragraph(AppDimensions.fontSize12);

    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingOrMargin20),
      decoration: BoxDecoration(
        color: AppColors.infoBoxBackground,
        borderRadius: BorderRadius.circular(AppDimensions.radius10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(AppStrings.infoTitle.tr, style: AppTextStyle.bold(AppDimensions.fontSize14)),
          ),
          const SizedBox(height: AppDimensions.paddingOrMargin14),
          AppCssLineLayout(
            style: paragraph,
            child: Text(AppStrings.infoFormula.tr, style: paragraph),
          ),
          const SizedBox(height: AppDimensions.paddingOrMargin12),
          AppCssLineLayout(
            style: paragraph,
            child: Text(AppStrings.infoTransfer.tr, style: paragraph),
          ),
          const SizedBox(height: AppDimensions.paddingOrMargin12),
        ],
      ),
    );
  }
}
