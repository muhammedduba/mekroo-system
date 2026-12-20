import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/enums/app_map_mode_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/app_controller_scope_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_equal_height_row_layout.dart';
import 'package:mekroo_admin/app/features/routes/edit/design/controller/route_edit_controller.dart';
import 'package:mekroo_admin/app/features/routes/edit/design/controller/route_edit_event.dart';
import 'package:mekroo_admin/app/features/routes/shared/design/views/route_details_pane_view.dart';
import 'package:mekroo_admin/app/features/routes/shared/design/views/route_editor_frame_view.dart';
import 'package:mekroo_admin/app/features/routes/shared/design/views/route_map_area_view.dart';
import 'package:mekroo_admin/app/features/routes/shared/design/views/route_preview_view.dart';

import 'views/route_details_form_view.dart';
import 'views/route_edit_toolbar_view.dart';

/// "تعديل المسار" screen body (`tab === 'edit'`): the toolbar, then the editable map area and the
/// details form in one frame (`.editor.edit-screen`).
@RoutePage()
class RouteEditPage extends GetView<RouteEditController> implements AutoRouteWrapper {
  const RouteEditPage({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return AppControllerScopeLayout<RouteEditController>(child: this);
  }

  @override
  Widget build(BuildContext context) {
    // `city && …`: nothing without a city
    return Obx(() {
      if (controller.state.value.city == null) return const SizedBox.shrink();

      return const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [RouteEditToolbarView(), _EditorFrame()],
      );
    });
  }
}

/// `.editor.edit-screen` columns: `minmax(350px,1fr) 360px` (this rule wins at ≥1550 too),
/// `minmax(280px,1fr) 300px` at ≤1200, one column with the details below at ≤1000.
class _EditorFrame extends StatelessWidget {
  const _EditorFrame();

  @override
  Widget build(BuildContext context) {
    const map = _MapArea();
    // `.edit-screen .details {max-height:850px}` wins over the ≥1550 `.details` 800px
    const details = RouteDetailsPaneView(maxHeight: AppDimensions.height850, child: RouteDetailsFormView());

    final Widget content;
    if (context.isTabletDown) {
      content = const Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [map, details]);
    } else {
      final isLaptopDown = context.isLaptopDown;
      content = AppEqualHeightRowLayout(
        tracks: [
          AppGridTrack.fr(1, min: isLaptopDown ? AppDimensions.width280 : AppDimensions.width350),
          AppGridTrack.fixed(isLaptopDown ? AppDimensions.width300 : AppDimensions.width360),
        ],
        gap: AppDimensions.gap0,
        minHeight: RouteEditorFrameView.rowMinHeightOf(context),
        children: const [map, details],
      );
    }

    return RouteEditorFrameView(child: content);
  }
}

/// The shared map area, editable (adding while "إضافة نقطة" is on), starting from the view kept from
/// the routes screen.
class _MapArea extends GetView<RouteEditController> {
  const _MapArea();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final state = controller.state.value;
      final city = state.city!;
      final route = state.route;

      return RouteMapAreaView(
        city: city,
        route: route,
        mode: state.isAdding ? AppMapModeEnum.adding : AppMapModeEnum.editable,
        // `.edit-screen .map {min-height:650px}` (450px at ≤650) and `.edit-screen .map-area {height:520px}`
        mapMinHeight: context.isMobile ? AppDimensions.height450 : AppDimensions.height650,
        mobileMinHeight: AppDimensions.height520,
        initialCamera: controller.keptCamera,
        cameraOnShow: () => controller.keptCamera,
        onCameraChanged: (center, zoom) => controller.on(
          event: RouteEditEvent.cameraChanged(center: center, zoom: zoom),
        ),
        onAdd: (point) => controller.on(event: RouteEditEvent.pointAdded(point)),
        onMove: (pointId, point) => controller.on(
          event: RouteEditEvent.pointMoved(pointId: pointId, point: point),
        ),
        onPreview: () {
          if (route != null) showRoutePreview(context, city: city, route: route);
        },
      );
    });
  }
}
