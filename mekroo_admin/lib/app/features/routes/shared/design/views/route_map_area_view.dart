import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/app_map_mode_enum.dart';
import 'package:mekroo_admin/app/configs/extensions/app_color_extension.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_fill_column_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/configs/utils/app_geo_util.dart';
import 'package:mekroo_admin/app/features/network/data/models/city_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';

import 'route_bus_view.dart';
import 'route_map_scene.dart';

/// `.map-area`: the route map filling the pane, and under it the selected route bar (`.map-bottom`).
///
/// Shared by the routes screen (read only) and the editor (editable, adding).
class RouteMapAreaView extends StatelessWidget {
  final CityModel city;
  final RouteLineModel? route;
  final AppMapModeEnum mode;

  /// The view kept from the other route screen, if any.
  final ({LatLng center, double zoom})? initialCamera;

  /// The kept view to take again when the screen comes back (see [AppMapLayout.cameraOnShow]).
  final ({LatLng center, double zoom})? Function()? cameraOnShow;

  final VoidCallback onPreview;
  final void Function(LatLng center, double zoom)? onCameraChanged;
  final ValueChanged<LatLng>? onAdd;
  final void Function(String pointId, LatLng point)? onMove;

  /// The map minimum height (`.edit-screen .map`); the map's own per-width minimum when null.
  final double? mapMinHeight;

  /// The area height at ≤650 (`.map-area` 500px, `.edit-screen .map-area` 520px).
  final double mobileMinHeight;

  const RouteMapAreaView({
    super.key,
    required this.city,
    required this.route,
    required this.onPreview,
    this.mode = AppMapModeEnum.readOnly,
    this.initialCamera,
    this.cameraOnShow,
    this.onCameraChanged,
    this.onAdd,
    this.onMove,
    this.mapMinHeight,
    this.mobileMinHeight = AppDimensions.height500,
  });

  @override
  Widget build(BuildContext context) {
    final route = this.route;
    final area = ColoredBox(
      color: AppColors.mapAreaBackground,
      child: AppFillColumnLayout(
        body: AppMapLayout(
          scene: routeMapScene(city, route),
          mode: mode,
          minHeight: mapMinHeight,
          initialCenter: initialCamera?.center,
          initialZoom: initialCamera?.zoom,
          cameraOnShow: cameraOnShow,
          onCameraChanged: onCameraChanged,
          onAdd: onAdd,
          onMove: onMove,
        ),
        footer: route == null ? null : _MapBottomBar(route: route, onPreview: onPreview),
      ),
    );

    // `.map-area {height:500px}` at ≤650 (520px in the editor), grown to fit the map minimum and the bar
    // (deviation D4 of 006)
    if (!context.isMobile) return area;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: mobileMinHeight),
      child: area,
    );
  }
}

/// `.map-bottom`: the route, its time and length (hidden at ≤1200), and "معاينة".
class _MapBottomBar extends StatelessWidget {
  final RouteLineModel route;
  final VoidCallback onPreview;

  const _MapBottomBar({required this.route, required this.onPreview});

  @override
  Widget build(BuildContext context) {
    final color = route.color.hexColor;
    final meta = AppTextStyle.regular(AppDimensions.fontSize09).copyWith(color: AppColors.mapBottomMeta);

    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingOrMargin15),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
          top: BorderSide(color: AppColors.mapBottomBorder, width: AppDimensions.border1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: AppDimensions.gap8,
        children: [
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppDimensions.gap9,
              children: [
                RouteBusView(color: color, iconSize: AppDimensions.iconSize21, isStrongTint: true),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(route.name, style: AppTextStyle.bold(AppDimensions.fontSize11)),
                      Padding(
                        padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin6),
                        child: Text(
                          AppStrings.mapBottomMeta.trParams({'code': route.code, 'count': '${route.pointsCount}'}),
                          style: AppTextStyle.regular(AppDimensions.fontSize09).copyWith(color: AppColors.statCaption),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // `.map-bottom>div:nth-child(2) {display:none}` at ≤1200
          if (!context.isLaptopDown)
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppDimensions.gap9,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppDimensions.gap5,
                  children: [
                    const Icon(LucideIcons.clock, size: AppDimensions.iconSize16, color: AppColors.mapBottomMeta),
                    Text(AppStrings.minutes.trParams({'minutes': '${route.minutes}'}), style: meta),
                  ],
                ),
                Text(AppStrings.km.trParams({'km': AppGeoUtil.formatKm(route.distanceKm)}), style: meta),
              ],
            ),
          AppButtonLayout(
            label: AppStrings.preview.tr,
            icon: LucideIcons.eye,
            iconSize: AppDimensions.iconSize16,
            onPressed: onPreview,
          ),
        ],
      ),
    );
  }
}
