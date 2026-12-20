import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/enums/app_map_mode_enum.dart';
import 'package:mekroo_admin/app/configs/extensions/app_color_extension.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_scene.dart';
import 'package:mekroo_admin/app/core/services/browser/app_browser_service.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_demo_data.dart';

import 'fake_browser_service.dart';
import 'pump_app.dart';

/// Tiles that never finish loading: no network and no decoding in widget tests.
class PendingTileProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) => const _TileImage(fails: false);
}

/// Tiles that fail to load, like an offline browser.
class FailingTileProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) => const _TileImage(fails: true);
}

class _TileImage extends ImageProvider<_TileImage> {
  final bool fails;

  const _TileImage({required this.fails});

  @override
  Future<_TileImage> obtainKey(ImageConfiguration configuration) async => this;

  @override
  ImageStreamCompleter loadImage(_TileImage key, ImageDecoderCallback decode) {
    return OneFrameImageStreamCompleter(
      fails ? Future<ImageInfo>.error(StateError('offline')) : Completer<ImageInfo>().future,
    );
  }
}

/// The demo city and route "دائري شمالي" (7 points) as a map scene.
AppMapScene demoScene({int points = 7, String? cityId, LatLng? center}) {
  final city = NetworkDemoData.network.cities.first;
  final route = NetworkDemoData.network.routes.first;
  return AppMapScene(
    cityId: cityId ?? city.id,
    cityName: city.name,
    cityCenter: center ?? LatLng(city.lat, city.lng),
    color: route.color.hexColor,
    points: [
      for (final node in route.nodes.take(points))
        AppMapPoint(id: node.id, name: node.name, point: LatLng(node.lat, node.lng)),
    ],
  );
}

/// What the map reported.
class MapEvents {
  final adds = <LatLng>[];
  final moves = <(String, LatLng)>[];
  final cameras = <(LatLng, double)>[];
}

/// Pumps the map at 800×600 (or inside [wrap]) in the app chrome, with a fake browser and offline tiles.
Future<(FakeBrowserService, MapEvents)> pumpMap(
  WidgetTester tester, {
  AppMapScene? scene,
  AppMapModeEnum mode = AppMapModeEnum.readOnly,
  bool isPreview = false,
  int focus = 0,
  double? initialZoom,
  TileProvider? tileProvider,
  bool disableAnimations = false,
  double width = 1550,
  Widget Function(Widget map)? wrap,
}) async {
  final browser = FakeBrowserService();
  Get.put<AppBrowserService>(browser);
  final events = MapEvents();

  final map = AppMapLayout(
    scene: scene ?? demoScene(),
    mode: mode,
    isPreview: isPreview,
    focus: focus,
    initialZoom: initialZoom,
    tileProvider: tileProvider ?? PendingTileProvider(),
    onAdd: events.adds.add,
    onMove: (id, point) => events.moves.add((id, point)),
    onCameraChanged: (center, zoom) => events.cameras.add((center, zoom)),
  );

  await pumpAtWidth(
    tester,
    wrap?.call(map) ?? SizedBox(width: 800, height: 600, child: map),
    width: width,
    disableAnimations: disableAnimations,
  );
  // The route reveal (comet, springing pins) ends before the map is checked at rest
  await tester.pumpAndSettle();
  return (browser, events);
}

/// The live camera of the (only) map.
MapCamera mapCamera(WidgetTester tester) => tester.widget<FlutterMap>(find.byType(FlutterMap)).mapController!.camera;

/// The original `project(lat, lng, z)`: Web Mercator pixels at zoom [z].
Offset project(LatLng point, double z) {
  final scale = 256 * math.pow(2, z);
  final lat = point.latitude.clamp(-85.0, 85.0) * math.pi / 180;
  final tan = math.tan(lat);
  final asinh = math.log(tan + math.sqrt(tan * tan + 1));
  return Offset((point.longitude + 180) / 360 * scale, (1 - asinh / math.pi) / 2 * scale);
}

/// Re-exported so the tests read the constants they assert against.
const double mapDefaultZoom = AppConstants.mapZoomDefault;
