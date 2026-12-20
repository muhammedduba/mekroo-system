import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/enums/network_validation_enum.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_demo_data.dart';
import 'package:mekroo_admin/app/features/network/data/repository/network_validator.dart';

typedef _Edit = void Function(Map<String, dynamic> data);

/// A fresh `{revision, data}` body built from the demo, the way it is sent (JSON round-trip).
Map<String, dynamic> _body({int revision = 0}) =>
    jsonDecode(jsonEncode({'revision': revision, 'data': NetworkDemoData.network.toJson()})) as Map<String, dynamic>;

Map<String, dynamic> _city(Map<String, dynamic> data) => (data['cities'] as List).first as Map<String, dynamic>;

Map<String, dynamic> _route(Map<String, dynamic> data) => (data['routes'] as List).first as Map<String, dynamic>;

Map<String, dynamic> _point(Map<String, dynamic> data) => (_route(data)['nodes'] as List).first as Map<String, dynamic>;

void main() {
  const fields = NetworkValidationEnum.invalidFields;
  const integrity = NetworkValidationEnum.invalidIntegrity;
  const valid = NetworkValidationEnum.valid;

  final cases = <String, (_Edit, NetworkValidationEnum)>{
    'the demo': ((_) {}, valid),
    'empty city name': ((d) => _city(d)['name'] = '', fields),
    '101-character city name': ((d) => _city(d)['name'] = 'م' * 101, fields),
    '100-character city name': ((d) => _city(d)['name'] = 'م' * 100, valid),
    'city lat 86': ((d) => _city(d)['lat'] = 86, fields),
    'city lng -181': ((d) => _city(d)['lng'] = -181, fields),
    'city lat as a string': ((d) => _city(d)['lat'] = '36', fields),
    '201 cities': (
      (d) => (d['cities'] as List).addAll([
        for (var i = 0; i < 199; i++) {'id': 'c$i', 'name': 'م', 'lat': 0, 'lng': 0},
      ]),
      fields,
    ),
    'empty route name': ((d) => _route(d)['name'] = '', fields),
    'empty code': ((d) => _route(d)['code'] = '', fields),
    '21-character code': ((d) => _route(d)['code'] = 'A' * 21, fields),
    'uppercase color': ((d) => _route(d)['color'] = '#34A853', valid),
    'color without #': ((d) => _route(d)['color'] = '34a853', fields),
    'short color': ((d) => _route(d)['color'] = '#34a85', fields),
    'unknown status': ((d) => _route(d)['status'] = 'paused', fields),
    'speed 0': ((d) => _route(d)['speed'] = 0, fields),
    'speed 121': ((d) => _route(d)['speed'] = 121, fields),
    'speed 120': ((d) => _route(d)['speed'] = 120, valid),
    '101-character point name': ((d) => _point(d)['name'] = 'م' * 101, fields),
    'empty point name': ((d) => _point(d)['name'] = '', valid),
    'stop -1': ((d) => _point(d)['stop'] = -1, fields),
    'stop 61': ((d) => _point(d)['stop'] = 61, fields),
    'point lat -85.5': ((d) => _point(d)['lat'] = -85.5, fields),
    '1001 nodes': (
      (d) => _route(d)['nodes'] = [
        for (var i = 0; i < 1001; i++) {'id': 'n$i', 'name': '', 'lat': 0, 'lng': 0, 'stop': 0},
      ],
      fields,
    ),
    'transfer 61': ((d) => d['transfer'] = 61, fields),
    'transfer 90 (settings does not clamp)': ((d) => d['transfer'] = 90, fields),
    'missing transfer': ((d) => d.remove('transfer'), fields),
    'unknown extra key': ((d) => d['extra'] = true, valid),
    'duplicate city ids': ((d) => (d['cities'] as List)[1]['id'] = 'aleppo', integrity),
    'duplicate route ids': ((d) => (d['routes'] as List)[1]['id'] = 'a1', integrity),
    'route of an unknown city': ((d) => _route(d)['cityId'] = 'homs', integrity),
    'active route with 1 node': (
      (d) => _route(d)
        ..['status'] = 'active'
        ..['nodes'] = [(_route(d)['nodes'] as List).first],
      integrity,
    ),
    'active route with 2 nodes': (
      (d) => _route(d)
        ..['status'] = 'active'
        ..['nodes'] = (_route(d)['nodes'] as List).sublist(0, 2),
      valid,
    ),
  };

  cases.forEach((name, testCase) {
    test(name, () {
      final body = _body();
      testCase.$1(body['data'] as Map<String, dynamic>);
      expect(NetworkValidator.validate(body), testCase.$2);
    });
  });

  test('revision must be a non-negative integer', () {
    expect(NetworkValidator.validate(_body()..['revision'] = -1), fields);
    expect(NetworkValidator.validate(_body()..['revision'] = 1.5), fields);
    expect(NetworkValidator.validate(_body()..['revision'] = 3), valid);
  });

  test('data must be an object', () {
    expect(NetworkValidator.validate({'revision': 0, 'data': null}), fields);
  });
}
