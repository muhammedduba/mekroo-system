import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/animations/app_count_up_text.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/app_button_variant_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/features/dashboard/data/models/network_stats_model.dart';
import 'package:mekroo_admin/app/features/dashboard/design/controller/dashboard_controller.dart';
import 'package:mekroo_admin/app/features/dashboard/design/controller/dashboard_event.dart';

/// `.network-overview`: total length, average points, routes needing points, and the routes button.
class DashboardOverviewView extends GetView<DashboardController> {
  final NetworkStatsModel stats;

  const DashboardOverviewView({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Metric(
          label: AppStrings.overviewTotalLength.tr,
          value: stats.totalKm,
          decimals: 1,
          unit: AppStrings.unitKm.tr,
        ),
        _Metric(
          label: AppStrings.overviewAveragePoints.tr,
          value: stats.averagePoints,
          decimals: stats.averagePointsDecimals,
          unit: AppStrings.unitPoint.tr,
        ),
        _Metric(label: AppStrings.overviewNeedPoints.tr, value: stats.needPointsCount, unit: AppStrings.unitRoute.tr),
        Padding(
          padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin22),
          child: AppButtonLayout(
            label: AppStrings.openRoutes.tr,
            variant: AppButtonVariantEnum.primary,
            expanded: true,
            trailing: const Icon(LucideIcons.chevronLeft, size: AppDimensions.iconSize16),
            onPressed: () => controller.on(event: DashboardEvent.routesPressed()),
          ),
        ),
      ],
    );
  }
}

/// `.overview-metric`: the label on the right, `<strong>{value} <small>{unit}</small></strong>` on the left.
class _Metric extends StatelessWidget {
  final String label;
  final num value;
  final int decimals;
  final String unit;

  const _Metric({required this.label, required this.value, this.decimals = 0, required this.unit});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingOrMargin15),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.chartDivider, width: AppDimensions.border1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: AppTextStyle.regular(AppDimensions.fontSize11).copyWith(color: AppColors.overviewLabel),
            ),
          ),
          AppCountUpText(
            value: value,
            decimals: decimals,
            style: AppTextStyle.medium(AppDimensions.fontSize21).copyWith(color: AppColors.overviewValue),
            separator: AppConstants.space,
            suffix: unit,
            suffixStyle: AppTextStyle.regular(AppDimensions.fontSize10).copyWith(color: AppColors.overviewUnit),
          ),
        ],
      ),
    );
  }
}
