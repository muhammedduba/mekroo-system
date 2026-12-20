import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:latlong2/latlong.dart';

/// A camera position: where the map is centered and how close it is.
class AppMapCamera {
  final LatLng center;
  final double zoom;

  const AppMapCamera({required this.center, required this.zoom});
}

/// Web Mercator math used to place the camera.
///
/// Zoom levels follow MapLibre: the whole world is [tileSize] pixels wide at
/// zoom 0 and doubles at every level.
abstract class AppMapProjection {
  static const double tileSize = 512;

  /// World pixel of [point] at [zoom].
  static Offset project(LatLng point, double zoom) {
    final scale = tileSize * math.pow(2, zoom);
    final sinLatitude = math.sin(point.latitude * math.pi / 180).clamp(-0.9999, 0.9999);

    return Offset(
      (point.longitude + 180) / 360 * scale,
      (0.5 - math.log((1 + sinLatitude) / (1 - sinLatitude)) / (4 * math.pi)) * scale,
    );
  }

  static LatLng unproject(Offset pixel, double zoom) {
    final scale = tileSize * math.pow(2, zoom);
    final n = math.pi - 2 * math.pi * pixel.dy / scale;

    return LatLng(
      180 / math.pi * math.atan((math.exp(n) - math.exp(-n)) / 2),
      pixel.dx / scale * 360 - 180,
    );
  }

  /// The closest camera showing every point of [points] inside [viewport],
  /// kept clear of [padding] (e.g. a header on top and a sheet at the bottom).
  static AppMapCamera fit(
    List<LatLng> points,
    Size viewport, {
    EdgeInsets padding = EdgeInsets.zero,
    double minZoom = 0,
    double maxZoom = 22,
  }) {
    assert(points.isNotEmpty);

    var north = -90.0, south = 90.0, east = -180.0, west = 180.0;
    for (final point in points) {
      north = math.max(north, point.latitude);
      south = math.min(south, point.latitude);
      east = math.max(east, point.longitude);
      west = math.min(west, point.longitude);
    }
    final northWest = LatLng(north, west);
    final southEast = LatLng(south, east);

    // Size of the points at zoom 0, then how many times it fits the free space.
    final span = project(southEast, 0) - project(northWest, 0);
    final freeWidth = math.max(viewport.width - padding.horizontal, 1.0);
    final freeHeight = math.max(viewport.height - padding.vertical, 1.0);
    final ratio = math.min(
      span.dx > 0 ? freeWidth / span.dx : double.infinity,
      span.dy > 0 ? freeHeight / span.dy : double.infinity,
    );
    final zoom = (ratio.isFinite ? math.log(ratio) / math.ln2 : maxZoom).clamp(minZoom, maxZoom);

    // Center the points in the free space, not in the whole viewport.
    final pointsCenter = (project(northWest, zoom) + project(southEast, zoom)) / 2;
    final paddingShift = Offset(
      (padding.left - padding.right) / 2,
      (padding.top - padding.bottom) / 2,
    );

    return AppMapCamera(center: unproject(pointsCenter - paddingShift, zoom), zoom: zoom);
  }
}
