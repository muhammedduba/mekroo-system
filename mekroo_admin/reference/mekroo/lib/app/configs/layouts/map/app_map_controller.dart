import 'package:flutter/painting.dart';
import 'package:latlong2/latlong.dart';
import 'package:maplibre_gl/maplibre_gl.dart' as maplibre;
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/enums/app_map_marker_style_enum.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';

import 'app_map_marker_images.dart';
import 'app_map_projection.dart';
import 'app_map_scene.dart';

/// The app side of a map: camera moves and what is drawn, free of map SDK types.
///
/// A feature controller owns one, hands it to `AppMapLayout` and disposes it.
/// Calls made before the map is ready are safe: camera moves are ignored and
/// the last [show]n scene is drawn as soon as the style is loaded.
class AppMapController {
  static const String _linesSource = 'app-lines-source';
  static const String _markersSource = 'app-markers-source';

  maplibre.MapLibreMapController? _map;
  bool _isStyleLoaded = false;
  final Set<String> _images = {};

  AppMapScene _scene = AppMapScene.empty;
  int _sceneVersion = 0;

  Size _viewport = Size.zero;
  double _pixelRatio = 1;

  /// Current zoom, null until the map reports its camera.
  double? get zoom => _map?.cameraPosition?.zoom;

  //region Camera
  Future<void> flyTo(LatLng center, {required double zoom}) async {
    final map = _map;
    if (map == null) return;

    await _guard(() => map.animateCamera(
          maplibre.CameraUpdate.newLatLngZoom(maplibre.LatLng(center.latitude, center.longitude), zoom),
          duration: const Duration(milliseconds: AppConstants.mapCameraDuration),
        ));
  }

  /// Flies to the closest camera showing all [points], clear of [padding].
  Future<void> fitPoints(
    List<LatLng> points, {
    EdgeInsets padding = EdgeInsets.zero,
    double maxZoom = AppConstants.mapMaxZoom,
  }) async {
    if (points.isEmpty || _viewport.isEmpty) return;

    final camera = AppMapProjection.fit(points, _viewport, padding: padding, maxZoom: maxZoom);
    await flyTo(camera.center, zoom: camera.zoom);
  }

  /// The point under the center of the map.
  Future<LatLng?> center() async {
    final position = await _guard(() async => _map?.queryCameraPosition());
    final target = position?.target;
    return target == null ? null : LatLng(target.latitude, target.longitude);
  }

  //endregion Camera

  //region Drawing
  /// Replaces everything drawn on the map.
  void show(AppMapScene scene) {
    if (scene == _scene) return;

    _scene = scene;
    _sceneVersion++;
    _draw();
  }

  Future<void> _draw() async {
    final map = _map;
    if (map == null || !_isStyleLoaded) return;

    final version = _sceneVersion;
    final scene = _scene;

    await _guard(() async {
      for (final marker in scene.markers) {
        if (marker.style == AppMapMarkerStyleEnum.userLocation) continue;

        final name = AppMapMarkerImages.nameOf(marker);
        if (_images.add(name)) {
          await map.addImage(name, await AppMapMarkerImages.paint(marker, _pixelRatio));
        }
      }

      // A newer scene arrived while painting: it draws itself.
      if (version != _sceneVersion || !identical(map, _map)) return;

      await map.setGeoJsonSource(_linesSource, _linesGeoJson(scene.lines));
      await map.setGeoJsonSource(_markersSource, _markersGeoJson(scene.markers));
    });
  }

  /// Sources and layers, from bottom to top: route casing, route, walking dots,
  /// user halo and dot, then the markers images.
  Future<void> _addLayers(maplibre.MapLibreMapController map) async {
    const empty = {'type': 'FeatureCollection', 'features': []};
    const solid = ['==', ['get', 'dotted'], false];
    const dotted = ['==', ['get', 'dotted'], true];
    final userLocation = ['==', ['get', 'style'], AppMapMarkerStyleEnum.userLocation.name];
    final markers = ['!=', ['get', 'style'], AppMapMarkerStyleEnum.userLocation.name];
    final white = AppColors.white.toHexStringRGB();
    final blue = AppColors.mapBlue.toHexStringRGB();

    await map.addGeoJsonSource(_linesSource, empty);
    await map.addGeoJsonSource(_markersSource, empty);

    await map.addLineLayer(
      _linesSource,
      'app-lines-casing',
      maplibre.LineLayerProperties(
        lineColor: white,
        lineWidth: AppDimensions.mapRouteCasingWidth,
        lineCap: 'round',
        lineJoin: 'round',
      ),
      filter: solid,
    );
    await map.addLineLayer(
      _linesSource,
      'app-lines-solid',
      maplibre.LineLayerProperties(
        lineColor: ['get', 'color'],
        lineWidth: AppDimensions.mapRouteStrokeWidth,
        lineCap: 'round',
        lineJoin: 'round',
      ),
      filter: solid,
    );
    // Zero-length dashes with round caps draw as dots.
    await map.addLineLayer(
      _linesSource,
      'app-lines-dotted',
      maplibre.LineLayerProperties(
        lineColor: ['get', 'color'],
        lineWidth: AppDimensions.mapRouteWalkWidth,
        lineCap: 'round',
        lineJoin: 'round',
        lineDasharray: [0, 2],
      ),
      filter: dotted,
    );
    await map.addCircleLayer(
      _markersSource,
      'app-user-halo',
      maplibre.CircleLayerProperties(
        circleRadius: AppDimensions.mapUserHaloRadius,
        circleColor: blue,
        circleOpacity: AppConstants.opacity0_2,
      ),
      filter: userLocation,
    );
    await map.addCircleLayer(
      _markersSource,
      'app-user-dot',
      maplibre.CircleLayerProperties(
        circleRadius: AppDimensions.mapUserDotRadius,
        circleColor: blue,
        circleStrokeWidth: AppDimensions.mapUserDotBorder,
        circleStrokeColor: white,
      ),
      filter: userLocation,
    );
    await map.addSymbolLayer(
      _markersSource,
      'app-markers',
      const maplibre.SymbolLayerProperties(
        iconImage: ['get', 'icon'],
        iconAnchor: ['get', 'anchor'],
        iconAllowOverlap: true,
        iconIgnorePlacement: true,
      ),
      filter: markers,
    );
  }

  Map<String, dynamic> _linesGeoJson(List<AppMapLine> lines) => {
        'type': 'FeatureCollection',
        'features': [
          for (final line in lines)
            {
              'type': 'Feature',
              'properties': {'color': line.color.toHexStringRGB(), 'dotted': line.isDotted},
              'geometry': {
                'type': 'LineString',
                'coordinates': [
                  for (final point in line.points) [point.longitude, point.latitude],
                ],
              },
            },
        ],
      };

  Map<String, dynamic> _markersGeoJson(List<AppMapMarker> markers) => {
        'type': 'FeatureCollection',
        'features': [
          for (final marker in markers)
            {
              'type': 'Feature',
              'properties': {
                'style': marker.style.name,
                'icon': AppMapMarkerImages.nameOf(marker),
                'anchor': AppMapMarkerImages.anchorOf(marker),
              },
              'geometry': {
                'type': 'Point',
                'coordinates': [marker.point.longitude, marker.point.latitude],
              },
            },
        ],
      };

  //endregion Drawing

  //region Called by AppMapLayout
  void attach(maplibre.MapLibreMapController map) {
    _map = map;
    _isStyleLoaded = false;
    _images.clear();
  }

  void updateViewport(Size viewport, double pixelRatio) {
    _viewport = viewport;
    _pixelRatio = pixelRatio;
  }

  Future<void> onStyleLoaded() async {
    final map = _map;
    if (map == null) return;

    await _guard(() => _addLayers(map));
    if (!identical(map, _map)) return;

    _isStyleLoaded = true;
    await _draw();
  }

  //endregion Called by AppMapLayout

  void dispose() {
    _map = null;
    _isStyleLoaded = false;
    _images.clear();
  }

  /// Platform calls fail once the map view is gone (page closed meanwhile): nothing to do then.
  Future<T?> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } catch (_) {
      return null;
    }
  }
}
