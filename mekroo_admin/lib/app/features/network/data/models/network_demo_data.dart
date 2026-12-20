import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';

import 'city_model.dart';
import 'network_model.dart';
import 'route_line_model.dart';
import 'route_point_model.dart';

// TODO(backend): the demo network is shown while the server has no saved network (docs/02: illustrative
//  behaviour to review before production). Coordinates are approximate and must not be relied on.
/// The `demo` network of `page.tsx`, value for value (also `docs/network.example.json`).
abstract class NetworkDemoData {
  static const String _aleppo = 'aleppo';
  static const String _demoRouteBlue = '#32ade6';
  static const String _demoRouteGreen = '#34a853';
  static const double _demoTransfer = 3;
  static const double _demoSpeedA1 = 20;
  static const double _demoSpeedA6 = 18;

  static NetworkModel get network => NetworkModel(
    cities: const [
      CityModel(id: _aleppo, name: 'حلب', lat: 36.205, lng: 37.138),
      CityModel(id: 'damascus', name: 'دمشق', lat: 33.5138, lng: 36.2765),
    ],
    routes: [
      RouteLineModel(
        id: 'a1',
        cityId: _aleppo,
        name: 'دائري شمالي',
        code: 'A/1',
        color: _demoRouteGreen,
        status: RouteStatusEnum.draft,
        speed: _demoSpeedA1,
        nodes: _points('p', const [
          ('ساحة الجامعة', 36.2087, 37.115),
          ('أدونيس', 36.212, 37.125),
          ('الفيض', 36.207, 37.135),
          ('بستان القصر', 36.193, 37.144),
          ('الجلوم', 36.197, 37.154),
          ('ساحة سعدالله', 36.213, 37.148),
          ('مشفى الرازي', 36.219, 37.131),
        ]),
      ),
      RouteLineModel(
        id: 'a6',
        cityId: _aleppo,
        name: 'باص القلعة',
        code: 'A/6',
        color: _demoRouteBlue,
        status: RouteStatusEnum.draft,
        speed: _demoSpeedA6,
        nodes: _points('q', const [
          ('ساحة الجامعة', 36.2087, 37.115),
          ('باب جنين', 36.201, 37.15),
          ('سبع بحرات', 36.205, 37.158),
          ('قلعة حلب', 36.199, 37.162),
        ]),
      ),
    ],
    transfer: _demoTransfer,
  );

  /// `.map((p, i) => ({id: prefix + i, name, lat, lng, stop: 0.5}))`
  static List<RoutePointModel> _points(String prefix, List<(String, double, double)> points) {
    return [
      for (var i = 0; i < points.length; i++)
        RoutePointModel(
          id: '$prefix$i',
          name: points[i].$1,
          lat: points[i].$2,
          lng: points[i].$3,
          stop: AppConstants.defaultPointStop,
        ),
    ];
  }
}
