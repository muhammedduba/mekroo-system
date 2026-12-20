import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/animations/app_fade_slide_in.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_empty_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_live_dot_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';
import 'package:mekroo_admin/app/features/routes/list/design/controller/routes_controller.dart';
import 'package:mekroo_admin/app/features/routes/list/design/controller/routes_event.dart';

import 'route_card_view.dart';

/// `.route-list`: "مسارات {city}" with its count, the route cards, and the footer; at ≤650 a strip of
/// cards scrolling sideways, without heading or footer.
class RouteListView extends GetView<RoutesController> {
  const RouteListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final state = controller.state.value;
      final city = state.city;
      if (city == null) return const SizedBox.shrink();

      return context.isMobile
          ? _Strip(routes: state.routes, selectedId: state.route?.id, onSelected: _select)
          : _Column(cityName: city.name, routes: state.routes, selectedId: state.route?.id, onSelected: _select);
    });
  }

  void _select(String routeId) => controller.on(event: RoutesEvent.routeSelected(routeId));
}

class _Column extends StatelessWidget {
  final String cityName;
  final List<RouteLineModel> routes;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  const _Column({required this.cityName, required this.routes, required this.selectedId, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
          left: BorderSide(color: AppColors.sidebarBorder, width: AppDimensions.border1),
        ),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.paddingOrMargin12,
              AppDimensions.paddingOrMargin0,
              AppDimensions.paddingOrMargin12,
              AppDimensions.paddingOrMargin50,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // `.list-heading`
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.paddingOrMargin20,
                    horizontal: AppDimensions.paddingOrMargin4,
                  ),
                  // `display:flex` with the default `align-items:stretch`: the 9px count sits at the top
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Flexible(
                        child: Text(
                          AppStrings.listHeading.trParams({'city': cityName}),
                          style: AppTextStyle.medium(AppDimensions.fontSize11),
                        ),
                      ),
                      Text(
                        '${routes.length}',
                        style: AppTextStyle.regular(AppDimensions.fontSize09).copyWith(color: AppColors.listCount),
                      ),
                    ],
                  ),
                ),
                for (var i = 0; i < routes.length; i++)
                  Padding(
                    key: ValueKey(routes[i].id),
                    padding: const EdgeInsets.only(bottom: AppDimensions.paddingOrMargin8),
                    child: AppFadeSlideIn(
                      index: i,
                      child: RouteCardView(
                        route: routes[i],
                        isSelected: routes[i].id == selectedId,
                        onPressed: () => onSelected(routes[i].id),
                      ),
                    ),
                  ),
                if (routes.isEmpty) AppEmptyLayout(text: AppStrings.routesEmpty.tr),
              ],
            ),
          ),
          // `.list-footer`: bottom 17, right 17
          Positioned(
            bottom: AppDimensions.position17,
            right: AppDimensions.position17,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppDimensions.gap7,
              children: [
                const AppLiveDotLayout(),
                Text(
                  AppStrings.listFooter.tr,
                  style: AppTextStyle.regular(AppDimensions.fontSize08).copyWith(color: AppColors.listFooter),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// `@media(max-width:650px) .route-list`: a row of cards, each `width:100%` shrinking to `min-width:180px`.
class _Strip extends StatelessWidget {
  final List<RouteLineModel> routes;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  const _Strip({required this.routes, required this.selectedId, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.all(AppDimensions.paddingOrMargin10),
      child: routes.isEmpty
          ? AppEmptyLayout(text: AppStrings.routesEmpty.tr)
          : LayoutBuilder(
              builder: (context, constraints) {
                final count = routes.length;
                final shared = (constraints.maxWidth - (count - 1) * AppDimensions.gap8) / count;
                final width = math.max(AppDimensions.width180, shared);

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppDimensions.gap8,
                      children: [
                        for (var i = 0; i < count; i++)
                          SizedBox(
                            key: ValueKey(routes[i].id),
                            width: width,
                            child: AppFadeSlideIn(
                              index: i,
                              child: RouteCardView(
                                route: routes[i],
                                isSelected: routes[i].id == selectedId,
                                onPressed: () => onSelected(routes[i].id),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
