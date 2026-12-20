import 'package:equatable/equatable.dart';
import 'package:mekroo_admin/app/configs/extensions/app_json_number_extension.dart';

import 'city_model.dart';
import 'route_line_model.dart';

/// The whole network, saved and exported as one snapshot.
class NetworkModel extends Equatable {
  /// `version` field of the exported file.
  static const int exportVersion = 1;

  final List<CityModel> cities;
  final List<RouteLineModel> routes;

  /// Default transfer time between lines, in minutes (exported, not added to a single line time).
  final double transfer;

  const NetworkModel({required this.cities, required this.routes, required this.transfer});

  factory NetworkModel.fromJson(Map<String, dynamic> json) {
    return NetworkModel(
      cities: [for (final city in json['cities'] as List) CityModel.fromJson(city as Map<String, dynamic>)],
      routes: [for (final route in json['routes'] as List) RouteLineModel.fromJson(route as Map<String, dynamic>)],
      transfer: (json['transfer'] as num).toDouble(),
    );
  }

  /// Keys in the original order.
  Map<String, Object?> toJson() => {
    'cities': [for (final city in cities) city.toJson()],
    'routes': [for (final route in routes) route.toJson()],
    'transfer': transfer.toJsonNumber(),
  };

  /// `{version: 1, ...data}` of the export file.
  Map<String, Object?> toExportJson() => {'version': exportVersion, ...toJson()};

  NetworkModel copyWith({List<CityModel>? cities, List<RouteLineModel>? routes, double? transfer}) {
    return NetworkModel(
      cities: cities ?? this.cities,
      routes: routes ?? this.routes,
      transfer: transfer ?? this.transfer,
    );
  }

  @override
  List<Object?> get props => [cities, routes, transfer];
}
