import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_live_dot_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/configs/layouts/app_css_line_layout.dart';

/// `.dashboard-note`: the stats include unsaved edits.
class DashboardNoteView extends StatelessWidget {
  const DashboardNoteView({super.key});

  static final TextStyle _style = AppTextStyle.regular(AppDimensions.fontSize10)
      .copyWith(color: AppColors.dashboardNote, height: AppDimensions.lineHeight1_8);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin20),
      child: Row(
        spacing: AppDimensions.gap8,
        children: [
          const AppLiveDotLayout(),
          Flexible(
            child: AppCssLineLayout(
              style: _style,
              child: Text(AppStrings.dashboardNote.tr, style: _style),
            ),
          ),
        ],
      ),
    );
  }
}
