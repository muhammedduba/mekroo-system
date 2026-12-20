import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo/app/configs/constant/app_urls.dart';

import 'mock_backend.dart';

/// Answers the Mekroo API calls from [MockBackend], without any network.
///
/// It is the last interceptor of the app's Dio, so the requests go through
/// the same headers, logs and error handling as with the real server.
/// Turn it off with [AppUrls.useMockBackend] once the API is online.
///
/// | Request | Answer `data` |
/// | --- | --- |
/// | GET `governorates/{key}/lines` | lines with their stops |
/// | GET `governorates/{key}/places?search=` | stations matching the text |
/// | GET `governorates/{key}/places?popular=true` | the main stations |
/// | POST `routes/plan` `{governorate, origin, destination}` | `{legs: [...]}` |
class MockBackendInterceptor extends Interceptor {
  MockBackendInterceptor({Future<MockBackend> Function()? backend}) : _backend = backend ?? MockBackend.shared;

  final Future<MockBackend> Function() _backend;
  final math.Random _random = math.Random();

  /// Pretend network time, so loading states show like on a phone.
  static const int _minLatency = 120;
  static const int _maxLatency = 320;

  static final RegExp _governoratePath = RegExp(r'^/?governorates/([A-Za-z]+)/(lines|places)$');

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    await Future.delayed(Duration(milliseconds: _minLatency + _random.nextInt(_maxLatency - _minLatency)));

    try {
      final data = await _answer(options);
      if (data == null) {
        handler.resolve(_response(options, 404, {'succeeded': false, 'message': 'Not found'}), true);
      } else {
        handler.resolve(_response(options, 200, {'succeeded': true, 'message': '', 'data': data}), true);
      }
    } catch (error) {
      handler.resolve(_response(options, 500, {'succeeded': false, 'message': '$error'}), true);
    }
  }

  Future<Object?> _answer(RequestOptions options) async {
    final backend = await _backend();
    final path = options.path;

    final governorate = _governoratePath.firstMatch(path);
    if (governorate != null && options.method == 'GET') {
      final key = governorate.group(1)!;
      if (backend.city(key) == null) return null;

      if (governorate.group(2) == 'lines') return backend.lines(key);
      final query = options.queryParameters;
      return backend.places(
        key,
        search: '${query['search'] ?? ''}',
        popular: '${query['popular']}' == 'true',
      );
    }

    if (path.endsWith(AppUrls.routePlan) && options.method == 'POST') {
      final body = options.data as Map<String, dynamic>;
      return backend.planRoute(
        body['governorate'] as String,
        _point(body['origin'] as Map<String, dynamic>),
        _point(body['destination'] as Map<String, dynamic>),
      );
    }
    return null;
  }

  static LatLng _point(Map<String, dynamic> json) => LatLng((json['lat'] as num).toDouble(), (json['lng'] as num).toDouble());

  static Response<dynamic> _response(RequestOptions options, int status, Map<String, dynamic> body) {
    return Response(requestOptions: options, statusCode: status, data: body);
  }
}
