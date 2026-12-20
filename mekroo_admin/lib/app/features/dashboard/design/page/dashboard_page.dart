import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/animations/app_fade_slide_in.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/extensions/app_color_extension.dart';
import 'package:mekroo_admin/app/configs/layouts/app_empty_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_controller_scope_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_equal_height_row_layout.dart';
import 'package:mekroo_admin/app/features/dashboard/data/models/network_stats_model.dart';
import 'package:mekroo_admin/app/features/dashboard/design/controller/dashboard_controller.dart';

import 'views/dashboard_bar_chart_view.dart';
import 'views/dashboard_chart_panel_view.dart';
import 'views/dashboard_note_view.dart';
import 'views/dashboard_overview_view.dart';
import 'views/dashboard_readiness_view.dart';
import 'views/dashboard_stats_view.dart';

/// "الرئيسية" screen body (`tab === 'dashboard'`): the stat cards, `NetworkCharts` and the note.
@RoutePage()
class DashboardPage extends GetView<DashboardController> implements AutoRouteWrapper {
  const DashboardPage({super.key});

  /// Entrance order: the 4 cards come first, then the 4 panels, then the note.
  static const int _firstPanelIndex = 4;
  static const int _noteIndex = 8;

  @override
  Widget wrappedRoute(BuildContext context) {
    return AppControllerScopeLayout<DashboardController>(child: this);
  }

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DashboardStatsView(),
        _ChartsGrid(),
        AppFadeSlideIn(index: _noteIndex, child: DashboardNoteView()),
      ],
    );
  }
}

/// `.dashboard-grid`: `1.3fr 1fr` (the first column on the right), one column at ≤1000.
class _ChartsGrid extends GetView<DashboardController> {
  const _ChartsGrid();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final stats = controller.state.value.stats;
      final panels = [
        _citiesPanel(stats),
        DashboardChartPanelView(
          title: AppStrings.chartReadinessTitle.tr,
          subtitle: AppStrings.chartReadinessSubtitle.tr,
          icon: LucideIcons.check,
          children: [DashboardReadinessView(stats: stats)],
        ),
        _durationsPanel(stats),
        DashboardChartPanelView(
          title: AppStrings.overviewTitle.tr,
          subtitle: AppStrings.overviewSubtitle.tr,
          icon: LucideIcons.layers,
          children: [DashboardOverviewView(stats: stats)],
        ),
      ];
      final animated = [
        for (var i = 0; i < panels.length; i++)
          AppFadeSlideIn(
            index: DashboardPage._firstPanelIndex + i,
            offset: AppConstants.panelSlideOffset,
            child: panels[i],
          ),
      ];

      if (context.isTabletDown) {
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AppDimensions.gap20, children: animated);
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppDimensions.gap20,
        children: [
          for (var start = 0; start < animated.length; start += AppConstants.statsColumnsMobile)
            AppEqualHeightRowLayout(
              tracks: const [
                AppGridTrack.fr(AppConstants.chartPrimaryFlex),
                AppGridTrack.fr(AppConstants.chartSecondaryFlex),
              ],
              gap: AppDimensions.gap20,
              children: animated.sublist(start, start + AppConstants.statsColumnsMobile),
            ),
        ],
      );
    });
  }

  /// "توزيع المسارات على المدن": one bar per city, every status counted.
  Widget _citiesPanel(NetworkStatsModel stats) {
    return DashboardChartPanelView(
      title: AppStrings.chartCitiesTitle.tr,
      subtitle: AppStrings.chartCitiesSubtitle.tr,
      icon: LucideIcons.building2,
      children: [
        DashboardBarChartView(
          semanticsLabel: stats.cityCounts
              .map((city) => AppStrings.chartCitiesAria.trParams({'name': city.name, 'count': '${city.count}'}))
              .join(AppStrings.chartAriaSeparator.tr),
          rows: [
            for (final city in stats.cityCounts)
              DashboardBarRow(id: city.cityId, name: city.name, value: city.count, fraction: city.fraction),
          ],
        ),
        DashboardChartCaptionView(text: AppStrings.chartCitiesCaption.trParams({'count': '${stats.citiesCount}'})),
      ],
    );
  }

  /// "مدة المسارات التقديرية": the 6 longest routes, each bar in its route color.
  Widget _durationsPanel(NetworkStatsModel stats) {
    return DashboardChartPanelView(
      title: AppStrings.chartDurationsTitle.tr,
      subtitle: AppStrings.chartDurationsSubtitle.tr,
      icon: LucideIcons.clock,
      children: [
        DashboardBarChartView(
          nameWidth: AppDimensions.width100,
          valueWidth: AppDimensions.width30,
          semanticsLabel: stats.durations
              .map(
                (route) => AppStrings.chartDurationsAria.trParams({'name': route.name, 'minutes': '${route.minutes}'}),
              )
              .join(AppStrings.chartAriaSeparator.tr),
          rows: [
            for (final route in stats.durations)
              DashboardBarRow(
                id: route.routeId,
                name: route.name,
                code: route.code,
                value: route.minutes,
                fraction: route.fraction,
                color: route.color.hexColor,
              ),
          ],
        ),
        if (!stats.hasRoutes) AppEmptyLayout(text: AppStrings.chartDurationsEmpty.tr, hasBottomMargin: false),
        DashboardChartCaptionView(text: AppStrings.chartDurationsCaption.tr),
      ],
    );
  }
}
