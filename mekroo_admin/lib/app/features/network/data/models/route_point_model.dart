import 'package:equatable/equatable.dart';
import 'package:mekroo_admin/app/configs/extensions/app_json_number_extension.dart';

/// A point of a route; its position in `nodes` is its role (first = origin, last = destination).
class RoutePointModel extends Equatable {
  final String id;
  final String name;
  final double lat;
  final double lng;

  /// Stop time in minutes (fractions allowed).
  final double stop;

  const RoutePointModel({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.stop,
  });

  factory RoutePointModel.fromJson(Map<String, dynamic> json) {
    return RoutePointModel(
      id: json['id'] as String,
      name: json['name'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      stop: (json['stop'] as num).toDouble(),
    );
  }

  /// Keys in the original order.
  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'lat': lat.toJsonNumber(),
    'lng': lng.toJsonNumber(),
    'stop': stop.toJsonNumber(),
  };

  RoutePointModel copyWith({String? name, double? lat, double? lng, double? stop}) {
    return RoutePointModel(
      id: id,
      name: name ?? this.name,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      stop: stop ?? this.stop,
    );
  }

  @override
  List<Object?> get props => [id, name, lat, lng, stop];
}
