import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/utils/app_geo_util.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';

/// Routes of one city (`counts` of `NetworkCharts`).
class CityRouteCount extends Equatable {
  final String cityId;
  final String name;
  final int count;

  /// `count / max`: the bar length.
  final double fraction;

  const CityRouteCount({required this.cityId, required this.name, required this.count, required this.fraction});

  @override
  List<Object?> get props => [cityId, name, count, fraction];
}

/// Estimated trip time of one route (`durations` of `NetworkCharts`).
class RouteDuration extends Equatable {
  final String routeId;
  final String name;
  final String code;

  /// `#rrggbb`
  final String color;
  final int minutes;

  /// `minutes / maxTime`: the bar length.
  final double fraction;

  const RouteDuration({
    required this.routeId,
    required this.name,
    required this.code,
    required this.color,
    required this.minutes,
    required this.fraction,
  });

  @override
  List<Object?> get props => [routeId, name, code, color, minutes, fraction];
}

/// Every number of the dashboard (the stat cards and `NetworkCharts` of page.tsx), computed from the
/// network being edited, unsaved edits included.
class NetworkStatsModel extends Equatable {
  final int routesCount;
  final int citiesCount;
  final int pointsCount;
  final int activeCount;

  /// `active / total`, 0 without routes.
  final double activeShare;
  final List<CityRouteCount> cityCounts;

  /// The longest routes first, at most [AppConstants.durationsLimit].
  final List<RouteDuration> durations;
  final double totalKm;

  /// `points / routes`, 0 without routes.
  final double averagePoints;

  /// Routes with fewer than 2 points.
  final int needPointsCount;

  const NetworkStatsModel({
    required this.routesCount,
    required this.citiesCount,
    required this.pointsCount,
    required this.activeCount,
    required this.activeShare,
    required this.cityCounts,
    required this.durations,
    required this.totalKm,
    required this.averagePoints,
    required this.needPointsCount,
  });

  factory NetworkStatsModel.fromNetwork(NetworkModel data) {
    final routes = data.routes;
    final total = routes.length;
    final active = routes.where((route) => route.status.isActive).length;
    final points = routes.fold<int>(0, (sum, route) => sum + route.pointsCount);

    // `Math.max(1, ...counts.map(c => c.count))`
    final counts = [
      for (final city in data.cities) (city: city, count: routes.where((route) => route.cityId == city.id).length),
    ];
    final maxCount = counts.fold<int>(AppConstants.chartScaleFloor, (top, item) => math.max(top, item.count));

    // `sort((a, b) => b.minutes - a.minutes).slice(0, 6)`: V8 sorts stably, so ties keep the data order
    final timed = [for (var i = 0; i < total; i++) (index: i, route: routes[i], minutes: routes[i].minutes)];
    timed.sort((a, b) {
      final byMinutes = b.minutes.compareTo(a.minutes);
      return byMinutes != 0 ? byMinutes : a.index.compareTo(b.index);
    });
    final longest = timed.take(AppConstants.durationsLimit).toList();
    final maxTime = longest.fold<int>(AppConstants.chartScaleFloor, (top, item) => math.max(top, item.minutes));

    return NetworkStatsModel(
      routesCount: total,
      citiesCount: data.cities.length,
      pointsCount: points,
      activeCount: active,
      activeShare: total > 0 ? active / total : 0,
      cityCounts: [
        for (final item in counts)
          CityRouteCount(
            cityId: item.city.id,
            name: item.city.name,
            count: item.count,
            fraction: item.count / maxCount,
          ),
      ],
      durations: [for (final item in longest) _duration(item.route, item.minutes, maxTime)],
      // Summed in route order, like the original `reduce`
      totalKm: routes.fold<double>(0, (sum, route) => sum + route.distanceKm),
      averagePoints: total > 0 ? points / total : 0,
      needPointsCount: routes.where((route) => route.pointsCount < AppConstants.minActivePoints).length,
    );
  }

  static RouteDuration _duration(RouteLineModel route, int minutes, int maxTime) {
    return RouteDuration(
      routeId: route.id,
      name: route.name,
      code: route.code,
      color: route.color,
      minutes: minutes,
      fraction: minutes / maxTime,
    );
  }

  int get draftCount => routesCount - activeCount;

  bool get hasRoutes => routesCount > 0;

  /// `Math.round(ratio * 100)`
  int get activePercent => (activeShare * AppConstants.percentScale).round();

  /// `toFixed(1)`
  String get totalKmText => AppGeoUtil.formatKm(totalKm);

  /// One decimal, or a bare `0` without routes (`total ? (…).toFixed(1) : 0`).
  int get averagePointsDecimals => hasRoutes ? 1 : 0;

  String get averagePointsText => averagePoints.toStringAsFixed(averagePointsDecimals);

  @override
  List<Object?> get props => [
    routesCount,
    citiesCount,
    pointsCount,
    activeCount,
    activeShare,
    cityCounts,
    durations,
    totalKm,
    averagePoints,
    needPointsCount,
  ];
}
