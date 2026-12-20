import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';
import 'package:mekroo_admin/app/configs/utils/app_geo_util.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_demo_data.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_point_model.dart';

/// The original `km()` written the JS way (reduce over ps.slice(1)), as an independent reference.
double _jsKm(List<RoutePointModel> ps) {
  var a = 0.0;
  for (var i = 0; i < ps.length - 1; i++) {
    final q = ps[i], p = ps[i + 1], r = math.pi / 180;
    final dlat = (p.lat - q.lat) * r, dlng = (p.lng - q.lng) * r;
    a +=
        6371 *
        2 *
        math.asin(
          math.sqrt(
            math.pow(math.sin(dlat / 2), 2) +
                math.cos(q.lat * r) * math.cos(p.lat * r) * math.pow(math.sin(dlng / 2), 2),
          ),
        );
  }
  return a;
}

RouteLineModel _route(List<RoutePointModel> nodes, {double speed = 20}) => RouteLineModel(
  id: 'r',
  cityId: 'c',
  name: 'n',
  code: 'C',
  color: '#000000',
  status: RouteStatusEnum.draft,
  speed: speed,
  nodes: nodes,
);

void main() {
  final demo = NetworkDemoData.network.routes;

  test('A/1: 8.3 km and 29 minutes', () {
    final a1 = demo.firstWhere((r) => r.code == 'A/1');
    expect(a1.distanceKm, closeTo(8.3035037547711, 1e-9));
    expect(AppGeoUtil.formatKm(a1.distanceKm), '8.3');
    expect(a1.minutes, 29);
  });

  test('A/6: 4.9 km and 19 minutes', () {
    final a6 = demo.firstWhere((r) => r.code == 'A/6');
    expect(AppGeoUtil.formatKm(a6.distanceKm), '4.9');
    expect(a6.minutes, 19);
  });

  test('routes with 0 or 1 point', () {
    expect(_route(const []).distanceKm, 0);
    expect(_route(const []).minutes, 0);
    final single = _route(const [RoutePointModel(id: 'x', name: 'x', lat: 36, lng: 37, stop: 2.5)]);
    expect(single.distanceKm, 0);
    expect(single.minutes, 3);
  });

  test('generated routes match the original formula', () {
    final random = math.Random(42);
    for (var r = 0; r < 10; r++) {
      final nodes = [
        for (var i = 0; i < 2 + random.nextInt(30); i++)
          RoutePointModel(
            id: '$i',
            name: '$i',
            lat: random.nextDouble() * 170 - 85,
            lng: random.nextDouble() * 360 - 180,
            stop: (random.nextInt(121)) / 2,
          ),
      ];
      final speed = 1 + random.nextDouble() * 119;
      final route = _route(nodes, speed: speed);
      final km = _jsKm(nodes);
      expect(route.distanceKm, closeTo(km, 1e-9));
      expect(route.minutes, (km / speed * 60 + nodes.fold<double>(0, (s, n) => s + n.stop)).ceil());
    }
  });

  test('km display rounds like JS toFixed(1)', () {
    // Outputs of `(v).toFixed(1)` in Node (V8), checked on 2026-10-22.
    final expected = {0.05: '0.1', 0.25: '0.3', 8.35: '8.3', 4.857: '4.9', 0.15: '0.1', 2.45: '2.5'};
    expected.forEach((value, text) => expect(AppGeoUtil.formatKm(value), text, reason: '$value'));
  });
}
