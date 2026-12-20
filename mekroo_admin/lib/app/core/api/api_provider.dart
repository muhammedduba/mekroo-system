import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_urls.dart';
import 'package:mekroo_admin/app/core/api/network_logger.dart';
import 'package:mekroo_admin/app/core/error/app_exception_handler.dart';
import 'package:mekroo_admin/app/core/error/app_failures.dart';

/// HTTP client of the admin (browser adapter, no `dart:io`).
///
/// Requests go to the same origin as the page by default, so the session cookie is sent like the
/// original `fetch('/api/network')`. A non-success status becomes a typed [Failure] carrying the
/// server's Arabic `{error}` message.
class ApiProvider {
  static final Dio _dio = Dio(
    BaseOptions(
      followRedirects: false,
      validateStatus: (int? status) {
        return true;
      },
      receiveTimeout: const Duration(seconds: AppConstants.receiveUrlTimeout),
      connectTimeout: const Duration(seconds: AppConstants.connectUrlTimeout),
      headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
    ),
  );

  /// Answers the requests in the app (mock server) before they reach the network; called once by `main.dart`.
  static void useInterceptor(Interceptor interceptor) {
    if (!_dio.interceptors.contains(interceptor)) _dio.interceptors.add(interceptor);
  }

  /// Replaces the browser adapter in tests.
  @visibleForTesting
  static set debugAdapter(HttpClientAdapter adapter) => _dio.httpClientAdapter = adapter;

  static void _ensureInterceptors() {
    _dio.options.baseUrl = AppUrls.baseUrl;
    // Read the body as text and decode it here, so a non-JSON error page still maps by its status code.
    _dio.options.responseType = ResponseType.plain;
    if (kDebugMode && _dio.interceptors.whereType<_ApiDebugInterceptor>().isEmpty) {
      _dio.interceptors.add(_ApiDebugInterceptor());
    }
  }

  static Future<void> get({
    required String url,
    Map<String, dynamic> queryParameters = const {},
    required Function(dynamic data) onSuccess,
    required Function(Failure failure) onError,
  }) async {
    _ensureInterceptors();

    try {
      Response response = await _dio.get(url, queryParameters: queryParameters);
      _processResponse(response: response, onSuccess: onSuccess, onError: onError);
    } on Exception catch (error) {
      _exceptionHandling(error, onError);
    }
  }

  static Future<void> post({
    required String url,
    required Object? data,
    Map<String, dynamic> queryParameters = const {},
    required Function(dynamic data) onSuccess,
    required Function(Failure failure) onError,
  }) async {
    _ensureInterceptors();

    try {
      Response response = await _dio.post(url, data: data, queryParameters: queryParameters);
      _processResponse(response: response, onSuccess: onSuccess, onError: onError);
    } on Exception catch (error) {
      _exceptionHandling(error, onError);
    }
  }

  static Future<void> put({
    required String url,
    required Object? data,
    Map<String, dynamic> queryParameters = const {},
    required Function(dynamic data) onSuccess,
    required Function(Failure failure) onError,
  }) async {
    _ensureInterceptors();

    try {
      Response response = await _dio.put(url, data: data, queryParameters: queryParameters);
      _processResponse(response: response, onSuccess: onSuccess, onError: onError);
    } on Exception catch (error) {
      _exceptionHandling(error, onError);
    }
  }

  static Future<void> delete({
    required String url,
    Object? data,
    Map<String, dynamic> queryParameters = const {},
    required Function(dynamic data) onSuccess,
    required Function(Failure failure) onError,
  }) async {
    _ensureInterceptors();

    try {
      Response response = await _dio.delete(url, data: data, queryParameters: queryParameters);
      _processResponse(response: response, onSuccess: onSuccess, onError: onError);
    } on Exception catch (error) {
      _exceptionHandling(error, onError);
    }
  }

  static void _processResponse({
    required Response response,
    required Function(dynamic data) onSuccess,
    required Function(Failure failure) onError,
  }) {
    final statusCode = response.statusCode;
    final data = _decode(response.data);
    if (statusCode == StatusCodeEnum.success.code ||
        statusCode == StatusCodeEnum.created.code ||
        statusCode == StatusCodeEnum.noContent.code) {
      onSuccess(data);
    } else {
      onError(_failureOf(statusCode ?? 0, data));
    }
  }

  /// JSON body, or null when it is empty or not JSON.
  static dynamic _decode(dynamic body) {
    if (body is! String) return body;
    if (body.trim().isEmpty) return null;
    try {
      return jsonDecode(body);
    } on FormatException {
      return null;
    }
  }

  /// Maps a non-success response to its failure; the message is the server `error`, then `message`, then the fallback.
  static Failure _failureOf(int statusCode, dynamic data) {
    final message = _messageOf(data);

    return switch (statusCode) {
      400 || 422 => BadRequestFailure(message: message, statusCode: statusCode),
      401 => UnauthorizedFailure(message: message, statusCode: statusCode),
      403 => ForbiddenFailure(message: message, statusCode: statusCode),
      404 => NotFoundFailure(message: message, statusCode: statusCode),
      409 => ConflictFailure(message: message, statusCode: statusCode),
      >= 500 && < 600 => ServerFailure(message: message, statusCode: statusCode),
      _ => UnknownFailure(message: message, statusCode: statusCode),
    };
  }

  static String? _messageOf(dynamic data) {
    if (data is! Map) return null;
    for (final key in const ['error', 'message']) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) return value;
    }
    return null;
  }

  static void _exceptionHandling(Exception exception, Function(Failure failure) onError) {
    onError(AppExceptionHandler.toFailure(exception));
  }
}

class _ApiDebugInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    NetworkLogger.request(
      method: options.method,
      url: options.uri.toString(),
      headers: options.headers,
      queryParameters: options.queryParameters,
      body: options.data,
    );
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final statusCode = response.statusCode;
    if (statusCode == StatusCodeEnum.success.code ||
        statusCode == StatusCodeEnum.created.code ||
        statusCode == StatusCodeEnum.noContent.code) {
      NetworkLogger.response(response);
    } else {
      NetworkLogger.errorResponse(
        method: response.requestOptions.method,
        url: response.requestOptions.uri.toString(),
        statusCode: statusCode,
        message: NetworkLogFormatter.extractMessage(response.data),
        body: response.data,
      );
    }
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    NetworkLogger.error(err);
    super.onError(err, handler);
  }
}

enum StatusCodeEnum {
  success(code: 200, message: "Success"),
  created(code: 201, message: "Created"),
  noContent(code: 204, message: "No content"),
  badRequest(code: 400, message: "Bad request"),
  unAuthorized(code: 401, message: "Un authorized"),
  forbidden(code: 403, message: "Forbidden"),
  notFound(code: 404, message: "Not found"),
  unprocessableEntity(code: 422, message: "Unprocessable entity"),
  conflict(code: 409, message: "Conflict"),
  internalServerError(code: 500, message: "Internal server error");

  final int code;
  final String message;

  const StatusCodeEnum({required this.code, required this.message});

  static StatusCodeEnum? from({required int code}) {
    try {
      return StatusCodeEnum.values.firstWhere((element) => element.code == code);
    } catch (_) {
      return null;
    }
  }
}
