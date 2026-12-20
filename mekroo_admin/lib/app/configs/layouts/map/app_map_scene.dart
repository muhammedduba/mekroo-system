import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

/// What a screen asks the route map to draw: its city and, when a route is selected, the route.
///
/// Screens describe *what* to show; `AppMapLayout` draws it and handles the pointer.
class AppMapScene extends Equatable {
  /// Re-centering watches it (`[city.id, focus]`).
  final String cityId;
  final String cityName;
  final LatLng cityCenter;

  /// The route color, null without a selected route.
  final Color? color;

  /// The route points in travel order (`nodes[0]` is the origin, pin 1).
  final List<AppMapPoint> points;

  const AppMapScene({
    required this.cityId,
    required this.cityName,
    required this.cityCenter,
    this.color,
    this.points = const [],
  });

  @override
  List<Object?> get props => [cityId, cityName, cityCenter, color, points];
}

class AppMapPoint extends Equatable {
  final String id;
  final String name;
  final LatLng point;

  const AppMapPoint({required this.id, required this.name, required this.point});

  @override
  List<Object?> get props => [id, name, point];
}
