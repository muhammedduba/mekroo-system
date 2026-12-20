import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo/app/configs/enums/app_governorate_enum.dart';
import 'package:mekroo/app/core/api/mock/mock_backend.dart';

void main() {
  late MockBackend backend;

  setUpAll(() {
    final json = jsonDecode(File('assets/mock/governorate_lines.json').readAsStringSync()) as Map<String, dynamic>;
    backend = MockBackend.fromJson(json);
  });

  test('every governorate has 7 lines of 7 stops, sharing stations to change lines', () {
    for (final governorate in AppGovernorateEnum.values) {
      final city = backend.city(governorate.name);
      expect(city, isNotNull, reason: governorate.name);
      expect(city!.lines, hasLength(7), reason: governorate.name);
      for (final line in city.lines) {
        expect(line.stops, hasLength(7), reason: line.code);
      }
      expect(
        city.linesThrough(city.stations.first.id).length,
        greaterThanOrEqualTo(3),
        reason: 'Hub of ${governorate.name}',
      );
      expect(city.center.latitude, closeTo(governorate.center.latitude, 1e-6));
    }
  });

  test('places: search ignores Arabic letter variants, popular gives the main stations', () {
    final results = backend.places('aleppo', search: 'الاعظميه');
    expect(results.map((place) => place['name']), contains('الأعظمية'));
    expect(backend.places('aleppo', popular: true), hasLength(3));
    expect(backend.places('aleppo'), isEmpty);
    expect(backend.places('nowhere', search: 'x'), isEmpty);
  });

  test('a trip across the city rides microbus lines, walking at both ends', () {
    final city = backend.city('damascus')!;
    final from = city.lines[0].stops.first.point;
    final to = city.lines[1].stops.last.point;
    final origin = LatLng(from.latitude + 0.0008, from.longitude);

    final legs = backend.planRoute('damascus', origin, to)!['legs'] as List;
    final rides = legs.where((leg) => leg['type'] == 'ride').toList();

    expect(legs.first['type'], 'walk');
    expect(rides, isNotEmpty);
    expect(rides.length, lessThanOrEqualTo(2));
    for (final ride in rides) {
      expect(city.lines.map((line) => line.code), contains(ride['line_code']));
      expect((ride['stops'] as List).length, greaterThanOrEqualTo(2));
      expect(ride['duration_minutes'], greaterThan(0));
    }
    final last = (rides.last['points'] as List).last as List;
    expect(LatLng(last[0], last[1]), to, reason: 'Ends on the destination station');
  });

  test('a short trip is walked', () {
    final center = AppGovernorateEnum.homs.center;
    final legs = backend.planRoute('homs', center, LatLng(center.latitude + 0.002, center.longitude))!['legs'] as List;
    expect(legs, hasLength(1));
    expect(legs.single['type'], 'walk');
  });
}
