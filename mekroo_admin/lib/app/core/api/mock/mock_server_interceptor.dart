import 'dart:convert';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_urls.dart';

import 'mock_network_server.dart';

/// Answers `/api/network` from [MockNetworkServer], without any network: the app's requests go through
/// the same client, logs and failure mapping as with the real server. Other requests pass through.
///
/// Installed by `main.dart` while [AppUrls.useMockServer] is on.
class MockServerInterceptor extends Interceptor {
  MockServerInterceptor({MockNetworkServer? server, this.latency = true}) : _server = server ?? MockNetworkServer();

  final MockNetworkServer _server;

  /// Pretend network time, so the loading and saving states show like with a server.
  final bool latency;
  final math.Random _random = math.Random();

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (Uri.parse(options.path).path != AppUrls.network) {
      handler.next(options);
      return;
    }

    if (latency) {
      final wait =
          AppConstants.mockServerMinLatency +
          _random.nextInt(AppConstants.mockServerMaxLatency - AppConstants.mockServerMinLatency);
      await Future.delayed(Duration(milliseconds: wait));
    }

    final (status, body) = switch (options.method) {
      'GET' => await _server.get(),
      'PUT' => await _server.put(_body(options.data)),
      _ => (405, <String, dynamic>{'error': 'Method not allowed'}),
    };
    handler.resolve(Response(requestOptions: options, statusCode: status, data: jsonEncode(body)), true);
  }

  /// The request body as JSON (Dio may hold it as a map or as text).
  static Object? _body(Object? data) {
    if (data is String) {
      try {
        return jsonDecode(data);
      } on FormatException {
        return null;
      }
    }
    return data == null ? null : jsonDecode(jsonEncode(data));
  }
}
