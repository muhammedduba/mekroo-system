import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:maplibre_gl/maplibre_gl.dart' as maplibre;
import 'package:mekroo/app/configs/constant/app_assets.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_map_region.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';

import 'app_map_controller.dart';

/// The base map of the app: MapLibre native rendering of OpenFreeMap vector
/// tiles (no API key), locked to Syria.
///
/// * GPU rendered vector map: smooth panning, pinch zoom and fling, sharp at every zoom.
/// * Zooming out stops once the whole country fits the screen, the camera
///   center can never leave Syria, zooming in goes down to street level.
/// * Rotation and tilt are off, the map stays north-up like the design.
///
/// Features talk to it through [controller] only.
class AppMapLayout extends StatelessWidget {
  final AppMapController controller;
  final LatLng initialCenter;
  final double initialZoom;

  const AppMapLayout({
    super.key,
    required this.controller,
    required this.initialCenter,
    this.initialZoom = AppConstants.mapCityZoom,
  });

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.biggest;
        controller.updateViewport(
          viewport,
          pixelRatio,
          reduceMotion: MediaQuery.maybeDisableAnimationsOf(context) ?? false,
        );

        return maplibre.MapLibreMap(
          styleString: AppAssets.mapStyle,
          initialCameraPosition: maplibre.CameraPosition(
            target: maplibre.LatLng(initialCenter.latitude, initialCenter.longitude),
            zoom: initialZoom,
          ),
          onMapCreated: controller.attach,
          onStyleLoadedCallback: controller.onStyleLoaded,
          cameraTargetBounds: maplibre.CameraTargetBounds(
            maplibre.LatLngBounds(
              southwest: maplibre.LatLng(AppMapRegion.southWest.latitude, AppMapRegion.southWest.longitude),
              northeast: maplibre.LatLng(AppMapRegion.northEast.latitude, AppMapRegion.northEast.longitude),
            ),
          ),
          minMaxZoomPreference: maplibre.MinMaxZoomPreference(
            AppMapRegion.fitZoom(viewport),
            AppConstants.mapMaxZoom,
          ),
          rotateGesturesEnabled: false,
          tiltGesturesEnabled: false,
          compassEnabled: false,
          trackCameraPosition: true,
          // Everything is drawn with style layers, no annotation managers: faster on Android.
          annotationOrder: const [],
          attributionButtonPosition: isRtl
              ? maplibre.AttributionButtonPosition.bottomLeft
              : maplibre.AttributionButtonPosition.bottomRight,
          // Above the system navigation bar (logical pixels).
          attributionButtonMargins: math.Point(
            AppDimensions.paddingOrMargin12,
            bottomInset + AppDimensions.paddingOrMargin8,
          ),
          foregroundLoadColor: AppColors.mapBackground,
        );
      },
    );
  }
}
