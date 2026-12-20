import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/extensions/app_json_number_extension.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_demo_data.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_snapshot_model.dart';

import '../../../helpers/reference_reader.dart';

void main() {
  const encoder = JsonEncoder.withIndent('  ');
  final example =
      jsonDecode(ReferenceReader.project('reference/web/docs/network.example.json')) as Map<String, dynamic>;

  test('network.example.json round-trips to identical JSON text', () {
    final data = example['data'] as Map<String, dynamic>;
    expect(encoder.convert(NetworkModel.fromJson(data).toJson()), encoder.convert(data));
  });

  test('the snapshot reads {data, revision}', () {
    final snapshot = NetworkSnapshotModel.fromJson(example);
    expect(snapshot.revision, 0);
    expect(snapshot.data, isNotNull);
    expect(NetworkSnapshotModel.fromJson({'data': null, 'revision': 0}).data, isNull);
  });

  test('the demo network equals page.tsx demo (and the example data)', () {
    expect(NetworkDemoData.network, NetworkModel.fromJson(example['data'] as Map<String, dynamic>));
  });

  test('numbers are written like JSON.stringify', () {
    expect(20.0.toJsonNumber(), isA<int>());
    expect(jsonEncode(20.0.toJsonNumber()), '20');
    expect(jsonEncode(0.5.toJsonNumber()), '0.5');
    expect(jsonEncode((-0.0).toJsonNumber()), '0');
    expect(jsonEncode(36.2087.toJsonNumber()), '36.2087');
    expect(jsonEncode((-85.0).toJsonNumber()), '-85');
  });

  test('keys keep the original order', () {
    final route = NetworkDemoData.network.routes.first.toJson();
    expect(route.keys, ['id', 'cityId', 'name', 'code', 'color', 'status', 'speed', 'nodes']);
    expect((route['nodes'] as List).first.keys, ['id', 'name', 'lat', 'lng', 'stop']);
    expect(NetworkDemoData.network.cities.first.toJson().keys, ['id', 'name', 'lat', 'lng']);
    expect(NetworkDemoData.network.toExportJson().keys, ['version', 'cities', 'routes', 'transfer']);
  });
}
