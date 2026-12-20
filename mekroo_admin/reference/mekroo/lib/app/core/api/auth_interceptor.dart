import 'dart:async';
import 'package:dio/dio.dart';
import 'package:mekroo/app/configs/constant/app_urls.dart';
import 'package:mekroo/app/configs/storage/app_keys_storage.dart';
import 'package:mekroo/app/configs/storage/app_preference_storage.dart';
import 'package:mekroo/app/core/api/network_logger.dart';

class AuthInterceptor extends Interceptor {
  final AppPreferenceStorage _storage;
  Dio? _dio;
  bool _isRefreshing = false;
  final List<Completer<String?>> _waitingQueue = [];

  AuthInterceptor(this._storage);

  void attachDio(Dio dio) => _dio = dio;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isAuthPath(options.path)) {
      final token = await _storage.readString(AppKeysStorage.token);
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    final isRetry = response.requestOptions.extra['_authRetried'] == true;
    if (response.statusCode == 401 &&
        !_isAuthPath(response.requestOptions.path) &&
        !isRetry) {
      final retried = await _refresh(response.requestOptions);
      if (retried != null) {
        handler.resolve(retried);
        return;
      }
      await _forceLogout();
    }
    handler.next(response);
  }

  Future<Response?> _refresh(RequestOptions failed) async {
    if (_isRefreshing) {
      final completer = Completer<String?>();
      _waitingQueue.add(completer);
      final newToken = await completer.future;
      return newToken != null ? await _retry(failed, newToken) : null;
    }

    _isRefreshing = true;
    try {
      final refreshToken = await _storage.readString(AppKeysStorage.refreshToken);
      if (refreshToken == null || refreshToken.isEmpty) {
        _drainQueue(null);
        return null;
      }

      final refreshDio = Dio(
        BaseOptions(
          validateStatus: (_) => true,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          baseUrl: AppUrls.baseUrl,
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $refreshToken',
          },
        ),
      );

      final refreshUrl = '${AppUrls.baseUrl}${AppUrls.refresh}';
      NetworkLogger.request(
        method: 'POST',
        url: refreshUrl,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $refreshToken',
        },
      );

      final resp = await refreshDio.post(AppUrls.refresh);

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        NetworkLogger.response(resp);

        final newToken = resp.data['access_token'] as String?;
        if (newToken == null || newToken.isEmpty) {
          _drainQueue(null);
          return null;
        }

        await _storage.write(AppKeysStorage.token, newToken);

        final newRefresh = resp.data['refresh_token'] as String?;
        if (newRefresh != null && newRefresh.isNotEmpty) {
          await _storage.write(AppKeysStorage.refreshToken, newRefresh);
        }

        _drainQueue(newToken);
        return await _retry(failed, newToken);
      }

      NetworkLogger.errorResponse(
        method: 'POST',
        url: refreshUrl,
        statusCode: resp.statusCode,
        message: NetworkLogFormatter.extractMessage(resp.data),
        body: resp.data,
      );

      _drainQueue(null);
      return null;
    } catch (error) {
      NetworkLogger.errorResponse(
        method: 'POST',
        url: '${AppUrls.baseUrl}${AppUrls.refresh}',
        statusCode: null,
        message: error.toString(),
      );
      _drainQueue(null);
      return null;
    } finally {
      _isRefreshing = false;
    }
  }

  void _drainQueue(String? token) {
    for (final c in _waitingQueue) {
      c.complete(token);
    }
    _waitingQueue.clear();
  }

  Future<Response?> _retry(RequestOptions options, String newToken) async {
    if (_dio == null) return null;
    return _dio!.request(
      options.uri.toString(),
      data: options.data,
      options: Options(
        method: options.method,
        headers: {...options.headers, 'Authorization': 'Bearer $newToken'},
        extra: {...options.extra, '_authRetried': true},
      ),
    );
  }

  Future<void> _forceLogout() async {
    await _storage.remove(AppKeysStorage.token);
    await _storage.remove(AppKeysStorage.refreshToken);
    await _storage.remove(AppKeysStorage.isLoggedIn);
  }

  bool _isAuthPath(String path) => path.contains('v1/auth/');
}
