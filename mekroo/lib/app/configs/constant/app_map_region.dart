import 'dart:ui';

import 'package:latlong2/latlong.dart';
import 'package:mekroo/app/configs/layouts/map/app_map_projection.dart';

import 'app_constants.dart';

/// The geographic region the app map is locked to: Syria.
abstract class AppMapRegion {
  static const LatLng southWest = LatLng(AppConstants.mapSyriaSouth, AppConstants.mapSyriaWest);
  static const LatLng northEast = LatLng(AppConstants.mapSyriaNorth, AppConstants.mapSyriaEast);

  static bool contains(LatLng point) {
    return point.latitude >= southWest.latitude &&
        point.latitude <= northEast.latitude &&
        point.longitude >= southWest.longitude &&
        point.longitude <= northEast.longitude;
  }

  /// Lowest zoom a viewport of [size] may reach: the whole of Syria just fits.
  static double fitZoom(Size size) {
    if (size.isEmpty || !size.isFinite) return 0;
    return AppMapProjection.fit(const [southWest, northEast], size).zoom;
  }
}
