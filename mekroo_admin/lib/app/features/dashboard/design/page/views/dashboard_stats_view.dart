import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/animations/app_count_up_text.dart';
import 'package:mekroo_admin/app/configs/animations/app_fade_slide_in.dart';
import 'package:mekroo_admin/app/configs/animations/app_hover_spotlight.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_equal_height_row_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/features/dashboard/design/controller/dashboard_controller.dart';

/// `.stats`: four cards in one row, or two rows of two at ≤650.
class DashboardStatsView extends GetView<DashboardController> {
  const DashboardStatsView({super.key});

  @override
  Widget build(BuildContext context) {
    // `gap:16px`, 10px at ≤1000
    final gap = context.isTabletDown ? AppDimensions.gap10 : AppDimensions.gap16;
    final columns = context.isMobile ? AppConstants.statsColumnsMobile : AppConstants.statsColumns;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.paddingOrMargin25),
      child: Obx(() {
        final stats = controller.state.value.stats;
        final cards = [
          _StatCard(
            icon: LucideIcons.route,
            background: AppColors.statGreenBackground,
            color: AppColors.statGreen,
            label: AppStrings.statRoutesLabel.tr,
            value: stats.routesCount,
            caption: AppStrings.statRoutesCaption.tr,
          ),
          _StatCard(
            icon: LucideIcons.building2,
            background: AppColors.statBlueBackground,
            color: AppColors.statBlue,
            label: AppStrings.statCitiesLabel.tr,
            value: stats.citiesCount,
            caption: AppStrings.statCitiesCaption.tr,
          ),
          _StatCard(
            icon: LucideIcons.mapPin,
            background: AppColors.statPurpleBackground,
            color: AppColors.statPurple,
            label: AppStrings.statPointsLabel.tr,
            value: stats.pointsCount,
            caption: AppStrings.statPointsCaption.tr,
          ),
          _StatCard(
            icon: LucideIcons.check,
            background: AppColors.statAmberBackground,
            color: AppColors.statAmber,
            label: AppStrings.statActiveLabel.tr,
            value: stats.activeCount,
            caption: AppStrings.statActiveCaption.tr,
          ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            for (var start = 0; start < cards.length; start += columns)
              AppEqualHeightRowLayout(
                tracks: List.filled(columns, const AppGridTrack.fr(1)),
                gap: gap,
                children: [for (var i = start; i < start + columns; i++) AppFadeSlideIn(index: i, child: cards[i])],
              ),
          ],
        );
      }),
    );
  }
}

/// A `.stats>div`: the tinted icon, then the label above the number and its caption (hidden at ≤1200).
class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color background;
  final Color color;
  final String label;
  final int value;
  final String caption;

  const _StatCard({
    required this.icon,
    required this.background,
    required this.color,
    required this.label,
    required this.value,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    final isLaptopDown = context.isLaptopDown;
    final isTabletDown = context.isTabletDown;

    // Its own group for assistive technology (a `<div>` card of the original)
    // The light follows the pointer and the card leans toward it (same card at rest)
    return Semantics(
      container: true,
      child: AppHoverSpotlight(
        borderRadius: BorderRadius.circular(AppDimensions.radius12),
        color: color,
        child: _card(context, isLaptopDown, isTabletDown),
      ),
    );
  }

  Widget _card(BuildContext context, bool isLaptopDown, bool isTabletDown) {
    return Container(
      // `padding:20px; gap:14px`, 14px and 9px at ≤1200
      padding: EdgeInsets.all(isLaptopDown ? AppDimensions.paddingOrMargin14 : AppDimensions.paddingOrMargin20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radius12),
        border: Border.all(color: AppColors.statBorder, width: AppDimensions.border1),
      ),
      child: Row(
        spacing: isLaptopDown ? AppDimensions.gap9 : AppDimensions.gap14,
        children: [
          Container(
            width: AppDimensions.width43,
            height: AppDimensions.height43,
            decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppDimensions.radius11)),
            child: Icon(icon, size: AppDimensions.iconSize21, color: color),
          ),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // An inline `<small>`: its line keeps the height of the 13px body text
                Text(
                  label,
                  strutStyle: StrutStyle.fromTextStyle(AppTextStyle.body),
                  style: AppTextStyle.regular(isTabletDown ? AppDimensions.fontSize09 : AppDimensions.fontSize10)
                      .copyWith(color: AppColors.statLabel),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin9),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppDimensions.gap10,
                    children: [
                      AppCountUpText(
                        value: value,
                        style: AppTextStyle.medium(isTabletDown ? AppDimensions.fontSize23 : AppDimensions.fontSize25),
                      ),
                      if (!isLaptopDown)
                        Flexible(
                          child: Text(
                            caption,
                            style: AppTextStyle.regular(AppDimensions.fontSize09)
                                .copyWith(color: AppColors.statCaption),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
