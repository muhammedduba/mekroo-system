import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/layouts/app_controller_scope_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_equal_height_row_layout.dart';
import 'package:mekroo_admin/app/features/routes/list/design/controller/routes_controller.dart';
import 'package:mekroo_admin/app/features/routes/list/design/controller/routes_event.dart';
import 'package:mekroo_admin/app/features/routes/shared/design/views/route_editor_frame_view.dart';
import 'package:mekroo_admin/app/features/routes/shared/design/views/route_map_area_view.dart';
import 'package:mekroo_admin/app/features/routes/shared/design/views/route_preview_view.dart';

import 'views/new_route_dialog_view.dart';
import 'views/route_list_view.dart';
import 'views/route_summary_view.dart';
import 'views/routes_toolbar_view.dart';

/// "المسارات" screen body (`tab === 'routes'`): the toolbar, then the route list, the map area and the
/// summary in one frame (`.editor.view-screen`).
@RoutePage()
class RoutesPage extends GetView<RoutesController> implements AutoRouteWrapper {
  const RoutesPage({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return AppControllerScopeLayout<RoutesController>(child: this);
  }

  @override
  Widget build(BuildContext context) {
    // `city && …`: nothing without a city
    return Obx(() {
      if (controller.state.value.city == null) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RoutesToolbarView(onNewRoute: () => _newRoute(context)),
          const _EditorFrame(),
        ],
      );
    });
  }

  /// "مسار جديد": the modal, then the workspace creates the route and opens the editor.
  Future<void> _newRoute(BuildContext context) async {
    final result = await showNewRouteDialog(context);
    if (result == null) return;

    controller.on(
      event: RoutesEvent.routeCreated(name: result.name, code: result.code),
    );
  }
}

/// `.editor.view-screen` columns: `220px minmax(280px,1fr) 286px` (this rule wins at ≥1550 too),
/// `180px minmax(240px,1fr) 250px` at ≤1200, `170px 1fr` with the summary below at ≤1000, one column at
/// ≤650.
class _EditorFrame extends GetView<RoutesController> {
  const _EditorFrame();

  @override
  Widget build(BuildContext context) {
    const list = RouteListView();
    final map = _MapArea();
    const summary = RouteSummaryView();

    final Widget content;
    if (context.isMobile) {
      content = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [list, map, summary]);
    } else if (context.isTabletDown) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppEqualHeightRowLayout(
            tracks: const [AppGridTrack.fixed(AppDimensions.width170), AppGridTrack.fr(1)],
            gap: AppDimensions.gap0,
            children: [list, map],
          ),
          summary,
        ],
      );
    } else {
      final isLaptopDown = context.isLaptopDown;
      content = AppEqualHeightRowLayout(
        tracks: [
          AppGridTrack.fixed(isLaptopDown ? AppDimensions.width180 : AppDimensions.width220),
          AppGridTrack.fr(1, min: isLaptopDown ? AppDimensions.width240 : AppDimensions.width280),
          AppGridTrack.fixed(isLaptopDown ? AppDimensions.width250 : AppDimensions.width286),
        ],
        gap: AppDimensions.gap0,
        minHeight: RouteEditorFrameView.rowMinHeightOf(context),
        children: [list, map, summary],
      );
    }

    return RouteEditorFrameView(child: content);
  }
}

/// The shared map area of the selected route, read only, starting from the view kept from the editor.
class _MapArea extends GetView<RoutesController> {
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final state = controller.state.value;
      final city = state.city!;
      final route = state.route;

      return RouteMapAreaView(
        city: city,
        route: route,
        initialCamera: controller.keptCamera,
        cameraOnShow: () => controller.keptCamera,
        onCameraChanged: (center, zoom) => controller.on(
          event: RoutesEvent.cameraChanged(center: center, zoom: zoom),
        ),
        onPreview: () {
          if (route != null) showRoutePreview(context, city: city, route: route);
        },
      );
    });
  }
}
