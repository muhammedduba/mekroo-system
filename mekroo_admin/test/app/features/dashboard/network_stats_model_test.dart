import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';
import 'package:mekroo_admin/app/features/dashboard/data/models/network_stats_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/city_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_demo_data.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';

import '../../../helpers/network_builders.dart';

NetworkStatsModel stats(List<RouteLineModel> routes, {List<CityModel> cities = const [testAleppo, testDamascus]}) {
  return NetworkStatsModel.fromNetwork(testNetwork(routes, cities: cities));
}

RouteLineModel line(
  String id, {
  String cityId = 'aleppo',
  int points = 2,
  double stop = 0,
  double spread = 0.01,
  RouteStatusEnum status = RouteStatusEnum.draft,
}) => testLine(id, cityId: cityId, points: points, stop: stop, spread: spread, status: status);

void main() {
  group('demo network', () {
    final demo = NetworkDemoData.network;
    final model = NetworkStatsModel.fromNetwork(demo);

    test('stat cards read 2 / 2 / 11 / 0', () {
      expect(model.routesCount, 2);
      expect(model.citiesCount, 2);
      expect(model.pointsCount, 11);
      expect(model.activeCount, 0);
      expect(model.draftCount, 2);
    });

    test('readiness is 0% with both routes as drafts', () {
      expect(model.activeShare, 0);
      expect(model.activePercent, 0);
      expect(model.hasRoutes, isTrue);
    });

    test('city bars: حلب full, دمشق empty', () {
      expect(model.cityCounts.map((c) => (c.name, c.count, c.fraction)), [('حلب', 2, 1.0), ('دمشق', 0, 0.0)]);
    });

    test('durations use the shared minutes formula, longest first', () {
      final expected = [...demo.routes]..sort((a, b) => b.minutes.compareTo(a.minutes));
      expect(model.durations.map((d) => d.routeId), expected.map((r) => r.id));
      expect(model.durations.map((d) => d.minutes), expected.map((r) => r.minutes));
      expect(model.durations.first.fraction, 1.0);
      expect(model.durations.last.fraction, expected.last.minutes / expected.first.minutes);
      expect(model.durations.map((d) => d.code), expected.map((r) => r.code));
      expect(model.durations.map((d) => d.color), expected.map((r) => r.color));
    });

    test('overview: total km summed in route order, average 5.5, none needing points', () {
      final km = demo.routes.fold<double>(0, (sum, r) => sum + r.distanceKm);
      expect(model.totalKm, km);
      expect(model.totalKmText, km.toStringAsFixed(1));
      expect(model.averagePointsText, '5.5');
      expect(model.needPointsCount, 0);
    });
  });

  test('no routes: zero counts, bare 0 average, empty durations, floors of 1', () {
    final model = stats(const []);

    expect(model.routesCount, 0);
    expect(model.pointsCount, 0);
    expect(model.hasRoutes, isFalse);
    expect(model.activePercent, 0);
    expect(model.draftCount, 0);
    expect(model.durations, isEmpty);
    expect(model.cityCounts.map((c) => c.fraction), [0.0, 0.0]);
    expect(model.totalKmText, '0.0');
    expect(model.averagePointsDecimals, 0);
    expect(model.averagePointsText, '0');
    expect(model.needPointsCount, 0);
  });

  test('no cities: no bars, routes still counted', () {
    final model = stats([line('a')], cities: const []);

    expect(model.citiesCount, 0);
    expect(model.cityCounts, isEmpty);
    expect(model.routesCount, 1);
  });

  test('routes under 2 points: distance 0, minutes = ceil(Σ stop), counted as needing points', () {
    final model = stats([line('a', points: 1, stop: 2.5), line('b', points: 0), line('c', points: 3)]);

    expect(model.needPointsCount, 2);
    final byId = {for (final d in model.durations) d.routeId: d.minutes};
    expect(byId['a'], 3);
    expect(byId['b'], 0);
  });

  test('more than 6 routes: only the 6 longest, longest first', () {
    final model = stats([for (var i = 1; i <= 8; i++) line('r$i', points: i + 1)]);

    expect(model.durations.length, 6);
    expect(model.durations.map((d) => d.routeId), ['r8', 'r7', 'r6', 'r5', 'r4', 'r3']);
    expect(model.durations.map((d) => d.minutes), isNot(contains(0)));
  });

  test('equal minutes keep the data order', () {
    final model = stats([
      line('x', points: 2, spread: 0, stop: 1),
      line('y', points: 3, spread: 0.01),
      line('z', points: 2, spread: 0, stop: 1),
      line('w', points: 2, spread: 0, stop: 1),
    ]);

    expect(model.durations.first.routeId, 'y');
    expect(model.durations.skip(1).map((d) => d.routeId), ['x', 'z', 'w']);
  });

  test('decimal average and one-decimal text', () {
    final model = stats([line('a', points: 3), line('b', points: 2), line('c', points: 2)]);

    expect(model.averagePoints, 7 / 3);
    expect(model.averagePointsText, '2.3');
  });

  test('a half percent rounds up like Math.round', () {
    final model = stats([
      line('a', points: 2, status: RouteStatusEnum.active),
      for (var i = 0; i < 7; i++) line('d$i'),
    ]);

    expect(model.activeShare, 0.125);
    expect(model.activePercent, 13);
  });

  test('city bars count every status and scale to the largest city', () {
    final model = stats([
      line('a', status: RouteStatusEnum.active),
      line('b'),
      line('c', cityId: 'damascus'),
      line('d', cityId: 'damascus'),
      line('e', cityId: 'damascus'),
      line('f', cityId: 'nowhere'),
    ]);

    expect(model.cityCounts.map((c) => c.count), [2, 3]);
    expect(model.cityCounts.map((c) => c.fraction), [2 / 3, 1.0]);
  });

  test('equal networks give equal stats', () {
    expect(stats([line('a')]), stats([line('a')]));
    expect(stats([line('a')]), isNot(stats([line('a', points: 3)])));
  });
}
