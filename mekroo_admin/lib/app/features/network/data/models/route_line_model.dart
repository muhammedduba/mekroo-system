import 'package:equatable/equatable.dart';
import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';
import 'package:mekroo_admin/app/configs/extensions/app_json_number_extension.dart';
import 'package:mekroo_admin/app/configs/utils/app_geo_util.dart';

import 'route_point_model.dart';

/// A transport line of one city. `nodes` are in travel order: `nodes[0]` is the origin.
class RouteLineModel extends Equatable {
  final String id;
  final String cityId;
  final String name;
  final String code;

  /// `#rrggbb`
  final String color;
  final RouteStatusEnum status;

  /// Average speed in km/h.
  final double speed;
  final List<RoutePointModel> nodes;

  const RouteLineModel({
    required this.id,
    required this.cityId,
    required this.name,
    required this.code,
    required this.color,
    required this.status,
    required this.speed,
    required this.nodes,
  });

  factory RouteLineModel.fromJson(Map<String, dynamic> json) {
    return RouteLineModel(
      id: json['id'] as String,
      cityId: json['cityId'] as String,
      name: json['name'] as String,
      code: json['code'] as String,
      color: json['color'] as String,
      status: RouteStatusEnum.fromJson(json['status'] as String),
      speed: (json['speed'] as num).toDouble(),
      nodes: [for (final node in json['nodes'] as List) RoutePointModel.fromJson(node as Map<String, dynamic>)],
    );
  }

  /// Keys in the original order.
  Map<String, Object?> toJson() => {
    'id': id,
    'cityId': cityId,
    'name': name,
    'code': code,
    'color': color,
    'status': status.toJson(),
    'speed': speed.toJsonNumber(),
    'nodes': [for (final node in nodes) node.toJson()],
  };

  RouteLineModel copyWith({
    String? name,
    String? code,
    String? color,
    RouteStatusEnum? status,
    double? speed,
    List<RoutePointModel>? nodes,
  }) {
    return RouteLineModel(
      id: id,
      cityId: cityId,
      name: name ?? this.name,
      code: code ?? this.code,
      color: color ?? this.color,
      status: status ?? this.status,
      speed: speed ?? this.speed,
      nodes: nodes ?? this.nodes,
    );
  }

  int get pointsCount => nodes.length;

  /// `km(nodes)`: Haversine distance from the origin to the destination through every point.
  double get distanceKm {
    var total = 0.0;
    for (var i = 1; i < nodes.length; i++) {
      final from = nodes[i - 1];
      final to = nodes[i];
      total += AppGeoUtil.haversineKm(from.lat, from.lng, to.lat, to.lng);
    }
    return total;
  }

  /// `Math.ceil(km / speed * 60 + Σ stop)`
  int get minutes {
    final stops = nodes.fold<double>(0, (sum, node) => sum + node.stop);
    return (distanceKm / speed * 60 + stops).ceil();
  }

  @override
  List<Object?> get props => [id, cityId, name, code, color, status, speed, nodes];
}
