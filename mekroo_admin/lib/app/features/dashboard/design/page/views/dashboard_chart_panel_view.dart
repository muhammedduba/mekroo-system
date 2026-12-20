import 'package:flutter/material.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/configs/layouts/app_css_line_layout.dart';

/// `.chart-panel` with its `.chart-heading`: the title and subtitle on the right, the icon on the left.
class DashboardChartPanelView extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Widget> children;

  const DashboardChartPanelView({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    // Its own group for assistive technology, like the `<section>` of the original
    return Semantics(container: true, child: _panel(context));
  }

  Widget _panel(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: AppDimensions.height310),
      // `padding:24px`, 20px at ≤1200
      padding: EdgeInsets.all(context.isLaptopDown ? AppDimensions.paddingOrMargin20 : AppDimensions.paddingOrMargin24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radius13),
        border: Border.all(color: AppColors.chartBorder, width: AppDimensions.border1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.paddingOrMargin28),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppDimensions.paddingOrMargin8),
                        child: Semantics(
                          container: true,
                          header: true,
                          child: Text(title, style: AppTextStyle.bold(AppDimensions.fontSize15)),
                        ),
                      ),
                      Text(subtitle, style: AppTextStyle.paragraph(AppDimensions.fontSize10)),
                    ],
                  ),
                ),
                Icon(icon, size: AppDimensions.iconSize20, color: AppColors.chartIcon),
              ],
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

/// `.chart-caption`: the note under a chart, after a thin line.
class DashboardChartCaptionView extends StatelessWidget {
  final String text;

  const DashboardChartCaptionView({super.key, required this.text});

  static final TextStyle _style = AppTextStyle.regular(AppDimensions.fontSize09)
      .copyWith(color: AppColors.chartCaption, height: AppDimensions.lineHeight1_8);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: AppDimensions.paddingOrMargin20),
      padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin15),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.chartDivider, width: AppDimensions.border1),
        ),
      ),
      child: AppCssLineLayout(
        style: _style,
        child: Text(text, style: _style),
      ),
    );
  }
}
