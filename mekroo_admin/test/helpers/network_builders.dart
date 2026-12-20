import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';
import 'package:mekroo_admin/app/features/network/data/models/city_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_point_model.dart';

const testAleppo = CityModel(id: 'aleppo', name: 'حلب', lat: 36.2, lng: 37.1);
const testDamascus = CityModel(id: 'damascus', name: 'دمشق', lat: 33.5, lng: 36.3);

/// A route of [points] points, each with [stop] minutes, [spread]° apart in latitude (0.01° ≈ 1.1 km).
RouteLineModel testLine(
  String id, {
  String cityId = 'aleppo',
  String? name,
  String? code,
  int points = 2,
  double stop = 0,
  double spread = 0.01,
  double speed = 20,
  String color = '#34a853',
  RouteStatusEnum status = RouteStatusEnum.draft,
}) {
  return RouteLineModel(
    id: id,
    cityId: cityId,
    name: name ?? 'خط $id',
    code: code ?? id.toUpperCase(),
    color: color,
    status: status,
    speed: speed,
    nodes: [
      for (var i = 0; i < points; i++)
        RoutePointModel(id: '$id$i', name: 'نقطة $i', lat: 36.2 + i * spread, lng: 37.1, stop: stop),
    ],
  );
}

NetworkModel testNetwork(List<RouteLineModel> routes, {List<CityModel> cities = const [testAleppo, testDamascus]}) {
  return NetworkModel(cities: cities, routes: routes, transfer: 3);
}
