import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/enums/route_leg_type_enum.dart';

/// A piece of a route: a walk, or a ride on one microbus line.
class RouteLegModel extends Equatable {
  final RouteLegTypeEnum type;

  /// Line name ("باص القلعة"), empty when walking.
  final String name;

  /// Line code ("A/6"), null when walking.
  final String? lineCode;
  final int distanceMeters;
  final int durationMinutes;

  /// Stations the line passes through, in order.
  final List<String> stops;

  /// Order of the line in the route (its color), -1 when walking.
  final int lineIndex;

  /// Path drawn on the map.
  final List<LatLng> points;

  const RouteLegModel({
    required this.type,
    required this.distanceMeters,
    required this.durationMinutes,
    required this.points,
    this.name = AppConstants.emptyText,
    this.lineCode,
    this.stops = const [],
    this.lineIndex = -1,
  });

  bool get isWalk => type == RouteLegTypeEnum.walk;

  @override
  List<Object?> get props => [type, name, lineCode, distanceMeters, durationMinutes, stops, lineIndex, points];
}
