import 'package:latlong2/latlong.dart';
import 'package:mekroo_admin/app/configs/extensions/app_color_extension.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_scene.dart';
import 'package:mekroo_admin/app/features/network/data/models/city_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';

/// `<MapCanvas city={city} line={line} …/>`: what the route map draws for a city and its selected route.
AppMapScene routeMapScene(CityModel city, RouteLineModel? route) {
  return AppMapScene(
    cityId: city.id,
    cityName: city.name,
    cityCenter: LatLng(city.lat, city.lng),
    color: route?.color.hexColor,
    points: [
      for (final node in route?.nodes ?? const [])
        AppMapPoint(id: node.id, name: node.name, point: LatLng(node.lat, node.lng)),
    ],
  );
}
