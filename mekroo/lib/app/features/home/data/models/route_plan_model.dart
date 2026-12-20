import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

import 'route_leg_model.dart';

/// A trip between two places: walking and microbus legs, in order.
class RoutePlanModel extends Equatable {
  final List<RouteLegModel> legs;

  const RoutePlanModel({required this.legs});

  int get durationMinutes => legs.fold(0, (total, leg) => total + leg.durationMinutes);

  int get distanceMeters => legs.fold(0, (total, leg) => total + leg.distanceMeters);

  /// Microbus lines taken, the "transfer stations" of the design.
  int get ridesCount => legs.where((leg) => !leg.isWalk).length;

  List<LatLng> get allPoints => [for (final leg in legs) ...leg.points];

  @override
  List<Object?> get props => [legs];
}
