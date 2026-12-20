import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo/app/configs/constant/app_assets.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';

/// A pretend Mekroo server, running inside the app until the real API exists.
///
/// Its data is `assets/mock/governorate_lines.json` (built by
/// `tool/generate_mock_lines.py`): for every governorate, 7 microbus lines of
/// 7 stops each, sharing stations where riders can change lines. The station
/// names are real districts and landmarks, their positions are laid out around
/// the governorate seat and are NOT their real places.
///
/// It answers the same JSON a real server would (see [MockBackendInterceptor]):
/// lines, places (stations) and route planning with walking and up to one
/// change of line.
class MockBackend {
  MockBackend(this._cities);

  final Map<String, MockCity> _cities;

  static MockBackend? _shared;

  /// The backend built once from the bundled data (the instance is kept, not
  /// the future, so a late caller never waits on a finished loading).
  static Future<MockBackend> shared() async => _shared ??= await _load();

  static Future<MockBackend> _load() async {
    // Decoded here, not with loadString (a background isolate for big files): it is small and also loads in tests.
    final bytes = await rootBundle.load(AppAssets.mockGovernorateLines);
    final json = jsonDecode(utf8.decode(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes)))
        as Map<String, dynamic>;
    return MockBackend.fromJson(json);
  }

  factory MockBackend.fromJson(Map<String, dynamic> json) {
    final cities = <String, MockCity>{};
    for (final city in json['governorates'] as List) {
      final parsed = MockCity.fromJson(city as Map<String, dynamic>);
      cities[parsed.key] = parsed;
    }
    return MockBackend(cities);
  }

  //region Speeds (meters per minute) and waiting (minutes)
  static const double walkSpeed = 80;
  static const double rideSpeed = 330;
  static const double boardingWait = 2;
  static const double transferWait = 3;

  /// Closer than this, walking is suggested before any microbus.
  static const double walkOnlyDistance = 600;

  /// Walks shorter than this are not shown as a leg.
  static const double minWalkLeg = 25;

  //endregion

  static const Distance _distance = Distance();

  MockCity? city(String key) => _cities[key];

  //region Endpoints
  /// GET governorates/{key}/lines
  List<Map<String, dynamic>> lines(String governorate) {
    final city = _cities[governorate];
    if (city == null) return const [];

    return [
      for (final line in city.lines)
        {
          'id': line.id,
          'code': line.code,
          'name': line.name,
          'stops': [for (final stop in line.stops) stop.toJson()],
        },
    ];
  }

  /// GET governorates/{key}/places?search=  (popular=true: the main stations)
  List<Map<String, dynamic>> places(String governorate, {String search = AppConstants.emptyText, bool popular = false}) {
    final city = _cities[governorate];
    if (city == null) return const [];

    if (popular) return [for (final station in city.stations.take(3)) _placeJson(city, station)];

    final needle = normalizeArabic(search);
    if (needle.isEmpty) return const [];

    return [
      for (final station in city.stations)
        if (normalizeArabic(station.name).contains(needle)) _placeJson(city, station),
    ];
  }

  /// POST routes/plan  {governorate, origin: {lat, lng}, destination: {lat, lng}}
  Map<String, dynamic>? planRoute(String governorate, LatLng origin, LatLng destination) {
    final city = _cities[governorate];
    if (city == null) return null;

    final plan = _bestPlan(city, origin, destination);
    return {'legs': plan};
  }

  //endregion Endpoints

  //region Planning
  List<Map<String, dynamic>> _bestPlan(MockCity city, LatLng origin, LatLng destination) {
    final direct = _meters(origin, destination);
    var bestCost = direct < walkOnlyDistance ? direct / walkSpeed : double.infinity;
    List<Map<String, dynamic>> best = [_walkLeg(origin, destination)];

    double walk(LatLng a, LatLng b) => _meters(a, b) / walkSpeed;

    // One line.
    for (final line in city.lines) {
      for (var board = 0; board < line.stops.length; board++) {
        final toBoard = walk(origin, line.stops[board].point);
        if (toBoard >= bestCost) continue;

        for (var alight = 0; alight < line.stops.length; alight++) {
          if (alight == board) continue;
          final cost = toBoard +
              boardingWait +
              line.rideMeters(board, alight) / rideSpeed +
              walk(line.stops[alight].point, destination);
          if (cost < bestCost) {
            bestCost = cost;
            best = _legs(origin, destination, [_Ride(line, board, alight)]);
          }
        }
      }
    }

    // Two lines, changing at a shared station.
    for (final first in city.lines) {
      for (final second in city.lines) {
        if (identical(first, second)) continue;

        for (var change = 0; change < first.stops.length; change++) {
          final station = first.stops[change];
          final changeOnSecond = second.indexOf(station.id);
          if (changeOnSecond < 0) continue;

          for (var board = 0; board < first.stops.length; board++) {
            if (board == change) continue;
            final firstPart = walk(origin, first.stops[board].point) +
                boardingWait +
                first.rideMeters(board, change) / rideSpeed +
                transferWait;
            if (firstPart >= bestCost) continue;

            for (var alight = 0; alight < second.stops.length; alight++) {
              if (alight == changeOnSecond) continue;
              final cost = firstPart +
                  second.rideMeters(changeOnSecond, alight) / rideSpeed +
                  walk(second.stops[alight].point, destination);
              if (cost < bestCost) {
                bestCost = cost;
                best = _legs(origin, destination, [
                  _Ride(first, board, change),
                  _Ride(second, changeOnSecond, alight),
                ]);
              }
            }
          }
        }
      }
    }
    return best;
  }

  List<Map<String, dynamic>> _legs(LatLng origin, LatLng destination, List<_Ride> rides) {
    final legs = <Map<String, dynamic>>[];

    final boarding = rides.first.from;
    if (_meters(origin, boarding.point) >= minWalkLeg) legs.add(_walkLeg(origin, boarding.point));

    for (var index = 0; index < rides.length; index++) {
      final ride = rides[index];
      final points = ride.line.path(ride.start, ride.end);
      final meters = _pathMeters(points);
      legs.add({
        'type': 'ride',
        'name': ride.line.name,
        'line_code': ride.line.code,
        'distance_meters': _round10(meters),
        'duration_minutes': math.max(1, (meters / rideSpeed).ceil()),
        'line_index': index,
        'stops': [for (final stop in ride.stops) stop.name],
        'points': [for (final point in points) _pointJson(point)],
      });
    }

    final alighting = rides.last.to;
    if (_meters(alighting.point, destination) >= minWalkLeg) legs.add(_walkLeg(alighting.point, destination));
    return legs;
  }

  Map<String, dynamic> _walkLeg(LatLng from, LatLng to) {
    final meters = _meters(from, to);
    return {
      'type': 'walk',
      'distance_meters': _round10(meters),
      'duration_minutes': math.max(1, (meters / walkSpeed).ceil()),
      'points': [_pointJson(from), _pointJson(to)],
    };
  }

  //endregion Planning

  Map<String, dynamic> _placeJson(MockCity city, MockStation station) => {
        'id': station.id,
        'name': station.name,
        'address': [for (final line in city.linesThrough(station.id)) line.code].join(' · '),
        'lat': station.point.latitude,
        'lng': station.point.longitude,
      };

  static List<double> _pointJson(LatLng point) => [point.latitude, point.longitude];

  static int _round10(double meters) => math.max(10, (meters / 10).round() * 10);

  static double _meters(LatLng a, LatLng b) => _distance.as(LengthUnit.Meter, a, b);

  static double _pathMeters(List<LatLng> points) {
    var total = 0.0;
    for (var index = 1; index < points.length; index++) {
      total += _meters(points[index - 1], points[index]);
    }
    return total;
  }

  /// Arabic friendly matching: ignores diacritics, tatweel and letter variants.
  static String normalizeArabic(String text) {
    return text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp('[\u064B-\u0652\u0640]'), AppConstants.emptyText)
        .replaceAll(RegExp('[أإآ]'), 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي');
  }
}

class MockCity {
  final String key;
  final LatLng center;
  final List<MockStation> stations;
  final List<MockLine> lines;

  const MockCity({required this.key, required this.center, required this.stations, required this.lines});

  factory MockCity.fromJson(Map<String, dynamic> json) {
    final stations = [
      for (final station in json['stations'] as List) MockStation.fromJson(station as Map<String, dynamic>),
    ];
    final byId = {for (final station in stations) station.id: station};
    final center = json['center'] as Map<String, dynamic>;

    return MockCity(
      key: json['key'] as String,
      center: LatLng((center['lat'] as num).toDouble(), (center['lng'] as num).toDouble()),
      stations: stations,
      lines: [
        for (final line in json['lines'] as List)
          MockLine(
            id: line['id'] as String,
            code: line['code'] as String,
            name: line['name'] as String,
            stops: [for (final id in line['stops'] as List) byId[id]!],
          ),
      ],
    );
  }

  Iterable<MockLine> linesThrough(String stationId) => lines.where((line) => line.indexOf(stationId) >= 0);
}

class MockStation {
  final String id;
  final String name;
  final LatLng point;

  const MockStation({required this.id, required this.name, required this.point});

  factory MockStation.fromJson(Map<String, dynamic> json) => MockStation(
        id: json['id'] as String,
        name: json['name'] as String,
        point: LatLng((json['lat'] as num).toDouble(), (json['lng'] as num).toDouble()),
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'lat': point.latitude, 'lng': point.longitude};
}

/// A microbus line, ridden both ways.
class MockLine {
  final String id;
  final String code;
  final String name;
  final List<MockStation> stops;

  MockLine({required this.id, required this.code, required this.name, required this.stops});

  late final List<double> _cumulative = _measure();

  int indexOf(String stationId) => stops.indexWhere((stop) => stop.id == stationId);

  double rideMeters(int from, int to) => (_cumulative[to] - _cumulative[from]).abs();

  /// Street-like path between two stops: each block goes along then across.
  List<LatLng> path(int from, int to) {
    final step = to >= from ? 1 : -1;
    final points = [stops[from].point];
    for (var index = from + step; index != to + step; index += step) {
      final previous = points.last;
      final next = stops[index].point;
      final alongFirst = index.isEven;
      points
        ..add(alongFirst ? LatLng(previous.latitude, next.longitude) : LatLng(next.latitude, previous.longitude))
        ..add(next);
    }
    return points;
  }

  List<double> _measure() {
    final cumulative = <double>[0];
    for (var index = 1; index < stops.length; index++) {
      cumulative.add(cumulative.last + MockBackend._pathMeters(path(index - 1, index)));
    }
    return cumulative;
  }
}

class _Ride {
  final MockLine line;
  final int start;
  final int end;

  _Ride(this.line, this.start, this.end);

  MockStation get from => line.stops[start];

  MockStation get to => line.stops[end];

  List<MockStation> get stops => start <= end
      ? line.stops.sublist(start, end + 1)
      : line.stops.sublist(end, start + 1).reversed.toList();
}
