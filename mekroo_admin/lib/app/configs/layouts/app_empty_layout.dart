import 'package:flutter/material.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/configs/layouts/app_css_line_layout.dart';

/// `.empty`: a centered message when there is nothing to show.
///
/// * `p.empty` (no [icon]): 11px `#97a69c` text, line height 2, and the paragraph's 1em (11px) bottom
///   margin, unless a following margin absorbs it ([hasBottomMargin] false).
/// * `div.empty` with an [icon] (the 24px Lucide icon in `#97a69c`) above a `p`, which keeps the
///   paragraph color and line height.
class AppEmptyLayout extends StatelessWidget {
  final String text;
  final IconData? icon;
  final bool hasBottomMargin;

  const AppEmptyLayout({super.key, required this.text, this.icon, this.hasBottomMargin = true});

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final textStyle = icon == null
        ? AppTextStyle.regular(AppDimensions.fontSize11)
              .copyWith(color: AppColors.empty, height: AppDimensions.lineHeight2)
        : AppTextStyle.paragraph(AppDimensions.fontSize11);
    final message = AppCssLineLayout(
      style: textStyle,
      child: Text(text, textAlign: TextAlign.center, style: textStyle),
    );

    return Padding(
      padding: EdgeInsets.only(
        bottom: icon == null && hasBottomMargin ? AppDimensions.paddingOrMargin11 : AppDimensions.paddingOrMargin0,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.paddingOrMargin35,
          horizontal: AppDimensions.paddingOrMargin15,
        ),
        child: icon == null
            ? message
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: AppDimensions.iconSize24, color: AppColors.empty),
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppDimensions.paddingOrMargin11),
                    child: message,
                  ),
                ],
              ),
      ),
    );
  }
}
