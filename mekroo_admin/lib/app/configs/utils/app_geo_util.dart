import 'dart:math' as math;

import 'package:mekroo_admin/app/configs/constant/app_constants.dart';

/// Map math of the original `page.tsx`.
abstract class AppGeoUtil {
  static const double _degrees = math.pi / 180;

  /// Great-circle distance in km between two points (the `km()` Haversine, R = 6371).
  static double haversineKm(double lat1, double lng1, double lat2, double lng2) {
    final dLat = (lat2 - lat1) * _degrees;
    final dLng = (lng2 - lng1) * _degrees;
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(lat1 * _degrees) * math.cos(lat2 * _degrees) * math.pow(math.sin(dLng / 2), 2);
    return AppConstants.earthRadiusKm * 2 * math.asin(math.sqrt(a));
  }

  /// `km.toFixed(1)`: Dart and V8 round the same way.
  static String formatKm(double km) => km.toStringAsFixed(1);
}
