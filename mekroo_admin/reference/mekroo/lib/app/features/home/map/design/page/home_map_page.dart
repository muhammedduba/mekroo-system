import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/layouts/app_controller_scope_layout.dart';
import 'package:mekroo/app/features/home/map/design/controller/home_map_controller.dart';
import 'package:mekroo/app/features/home/map/design/controller/home_map_event.dart';

import 'views/home_map_direction_header_view.dart';
import 'views/home_map_header_view.dart';
import 'views/home_map_route_sheet_view.dart';
import 'views/home_map_view.dart';

@RoutePage()
class HomeMapPage extends GetView<HomeMapController> implements AutoRouteWrapper {
  const HomeMapPage({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return AppControllerScopeLayout<HomeMapController>(child: this);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final state = controller.state.value;
      final directionQuery = state.isDirections ? state.directionQuery : null;

      return PopScope(
        canPop: !state.isDirections,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) controller.on(event: HomeMapEvent.backPressed());
        },
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          body: Stack(
            fit: StackFit.expand,
            children: [
              // Map with the direction & location buttons
              const HomeMapView(),

              // Route details sheet (directions)
              const HomeMapRouteSheetView(),

              // Search bar (explore) or origin & destination fields (directions)
              AnimatedSwitcher(
                duration: const Duration(milliseconds: AppConstants.duration300),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.topCenter,
                  children: [...previous, ?current],
                ),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, -0.2), end: Offset.zero).animate(animation),
                    child: child,
                  ),
                ),
                child: directionQuery != null
                    ? HomeMapDirectionHeaderView(query: directionQuery)
                    : const HomeMapHeaderView(),
              ),
            ],
          ),
        ),
      );
    });
  }
}
