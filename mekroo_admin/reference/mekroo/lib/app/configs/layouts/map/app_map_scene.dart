import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo/app/configs/enums/app_map_marker_style_enum.dart';

/// Everything a feature draws on the map: lines under markers.
///
/// Features describe *what* to show; `AppMapController` turns it into map layers.
class AppMapScene extends Equatable {
  final List<AppMapLine> lines;
  final List<AppMapMarker> markers;

  const AppMapScene({this.lines = const [], this.markers = const []});

  static const AppMapScene empty = AppMapScene();

  @override
  List<Object?> get props => [lines, markers];
}

class AppMapLine extends Equatable {
  final List<LatLng> points;
  final Color color;

  /// Dotted (walking) instead of a solid line with a white casing.
  final bool isDotted;

  const AppMapLine({required this.points, required this.color, this.isDotted = false});

  @override
  List<Object?> get props => [points, color, isDotted];
}

class AppMapMarker extends Equatable {
  final LatLng point;
  final AppMapMarkerStyleEnum style;
  final Color color;

  const AppMapMarker({required this.point, required this.style, required this.color});

  @override
  List<Object?> get props => [point, style, color];
}
