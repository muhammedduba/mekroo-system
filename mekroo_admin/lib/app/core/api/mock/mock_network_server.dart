import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/network_validation_enum.dart';
import 'package:mekroo_admin/app/features/network/data/repository/network_validator.dart';

import 'mock_server_storage.dart';

/// A pretend `/api/network` server running inside the admin, until the real one is deployed.
///
/// * It starts with `assets/mock/network_seed.json` (built by `tool/generate_mock_network.py`): the 14
///   governorates and 7 microbus lines each, the same lines as the mobile app's mock server. The station
///   names are real districts and landmarks, their positions are laid out around the governorate seat
///   and are NOT their real places.
/// * It answers like `route.ts`: `GET` gives `{data, revision}`; `PUT {data, revision}` validates the
///   body (400 with the Arabic `{error}`), needs the current revision (else 409) and answers the new one.
/// * Saves are kept in the browser (`localStorage`), so a reload shows them, like a real server.
class MockNetworkServer {
  MockNetworkServer({MockServerStorage? storage, Future<String> Function()? seed})
    : _storage = storage ?? MockServerStorage(),
      _seed = seed ?? _bundledSeed;

  final MockServerStorage _storage;
  final Future<String> Function() _seed;

  static const String seedAsset = 'assets/mock/network_seed.json';
  static const String _storageKey = 'mekroo_admin.mock_network';

  Map<String, dynamic>? _snapshot;

  /// `GET /api/network`: status and JSON body.
  Future<(int, Map<String, dynamic>)> get() async {
    final snapshot = await _current();
    return (200, {'data': snapshot['data'], 'revision': snapshot['revision']});
  }

  /// `PUT /api/network`: status and JSON body.
  Future<(int, Map<String, dynamic>)> put(Object? body) async {
    if (body is! Map<String, dynamic>) return (400, {'error': AppStrings.badRequest.tr});

    switch (NetworkValidator.validate(body)) {
      case NetworkValidationEnum.invalidFields:
        return (400, {'error': AppStrings.badRequest.tr});
      case NetworkValidationEnum.invalidIntegrity:
        return (400, {'error': AppStrings.invalidNetwork.tr});
      case NetworkValidationEnum.valid:
        break;
    }

    final snapshot = await _current();
    final stored = snapshot['revision'] as int;
    final revision = body['revision'] as num;
    final canInsert = revision == 0 && snapshot['data'] == null;
    final canUpdate = revision != 0 && revision == stored;
    if (!(canInsert || canUpdate)) return (409, {'error': AppStrings.conflict.tr});

    final next = revision.toInt() + 1;
    _snapshot = {'data': body['data'], 'revision': next};
    _storage.write(_storageKey, jsonEncode(_snapshot));
    return (200, {'revision': next});
  }

  /// Forgets the saves: the next request starts from the seed again.
  void reset() {
    _snapshot = null;
    _storage.remove(_storageKey);
  }

  Future<Map<String, dynamic>> _current() async {
    final current = _snapshot;
    if (current != null) return current;

    final saved = _storage.read(_storageKey);
    final source = saved ?? await _seed();
    return _snapshot = jsonDecode(source) as Map<String, dynamic>;
  }

  /// Read as bytes and decoded here (no background isolate, so it also loads in tests).
  static Future<String> _bundledSeed() async {
    final bytes = await rootBundle.load(seedAsset);
    return utf8.decode(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
  }
}
