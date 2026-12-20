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

  /// A leg from the API, `points` as `[[lat, lng], ...]`.
  factory RouteLegModel.fromJson(Map<String, dynamic> json) => RouteLegModel(
        type: json['type'] == 'ride' ? RouteLegTypeEnum.ride : RouteLegTypeEnum.walk,
        name: json['name'] as String? ?? AppConstants.emptyText,
        lineCode: json['line_code'] as String?,
        distanceMeters: (json['distance_meters'] as num? ?? 0).toInt(),
        durationMinutes: (json['duration_minutes'] as num? ?? 0).toInt(),
        lineIndex: (json['line_index'] as num? ?? -1).toInt(),
        stops: [for (final stop in json['stops'] as List? ?? const []) '$stop'],
        points: [
          for (final point in json['points'] as List? ?? const [])
            LatLng(((point as List)[0] as num).toDouble(), (point[1] as num).toDouble()),
        ],
      );

  bool get isWalk => type == RouteLegTypeEnum.walk;

  @override
  List<Object?> get props => [type, name, lineCode, distanceMeters, durationMinutes, stops, lineIndex, points];
}
