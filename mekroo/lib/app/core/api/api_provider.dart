import 'dart:io';
import 'package:dio/dio.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_urls.dart';
import 'package:mekroo/app/configs/storage/app_preference_storage.dart';
import 'package:mekroo/app/core/api/auth_interceptor.dart';
import 'package:mekroo/app/core/api/mock/mock_backend_interceptor.dart';
import 'package:mekroo/app/core/api/network_logger.dart';

class ApiProvider {
  static final Dio _dio = Dio(
    BaseOptions(
      followRedirects: false,
      validateStatus: (int? status) {
        return true;
      },
      baseUrl: AppUrls.baseUrl,
      receiveTimeout: const Duration(seconds: AppConstants.receiveUrlTimeout),
      connectTimeout: const Duration(seconds: AppConstants.connectUrlTimeout),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  static AuthInterceptor? _authInterceptor;

  static void _ensureInterceptors() {
    if (_dio.interceptors.whereType<AuthInterceptor>().isEmpty) {
      _authInterceptor = AuthInterceptor(AppPreferenceStorage());
      _authInterceptor!.attachDio(_dio);
      _dio.interceptors.add(_authInterceptor!);
    }
    if (_dio.interceptors.whereType<_ApiDebugInterceptor>().isEmpty) {
      _dio.interceptors.add(_ApiDebugInterceptor());
    }
    // Last, so requests pass the same headers and logs as with the real server.
    if (AppUrls.useMockBackend && _dio.interceptors.whereType<MockBackendInterceptor>().isEmpty) {
      _dio.interceptors.add(MockBackendInterceptor());
    }
  }

  static Future<void> post({
    required String token,
    required String url,
    required Map<String, dynamic> data,
    Map<String, dynamic> queryParameters = const {},
    required Function(dynamic data) onSuccess,
    required Function(String errorMessage) onError,
    Function(int sent, int total)? onSendProgress,
    Function(int sent, int total)? onReceiveProgress,
  }) async {
    _ensureInterceptors();
    if (token.isEmpty) {
      _dio.options.headers['Authorization'] = '';
    } else {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }

    _dio.options.responseType = ResponseType.json;

    try {
      Response response = await _dio.post(
        url,
        data: data.isEmpty ? null : data,
        queryParameters: queryParameters,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );

      if (response.statusCode == StatusCodeEnum.success.code ||
          response.statusCode == StatusCodeEnum.created.code) {
        onSuccess(response.data);
      } else {
        _processNot200StatusCode(response: response, onError: onError);
      }
    } on Exception catch (error) {
      _exceptionHandling(error, onError);
    }
  }

  static Future<void> postFormData({
    required String url,
    required String token,
    required FormData data,
    Map<String, dynamic> queryParameters = const {},
    required Function(dynamic data) onSuccess,
    required Function(String errorMessage) onError,
    Function(int sent, int total)? onSendProgress,
    Function(int sent, int total)? onReceiveProgress,
  }) async {
    _ensureInterceptors();
    if (token.isEmpty) {
      _dio.options.headers['Authorization'] = '';
    } else {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }

    _dio.options.responseType = ResponseType.json;

    try {
      Response response = await _dio.post(
        url,
        data: data,
        queryParameters: queryParameters,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );

      if (response.statusCode == StatusCodeEnum.success.code ||
          response.statusCode == StatusCodeEnum.created.code) {
        onSuccess(response.data);
      } else {
        _processNot200StatusCode(response: response, onError: onError);
      }
    } on Exception catch (error) {
      _exceptionHandling(error, onError);
    }
  }

  static Future<void> delete({
    required String token,
    required String url,
    required Map<String, dynamic> data,
    Map<String, dynamic> queryParameters = const {},
    required Function(dynamic data) onSuccess,
    required Function(String errorMessage) onError,
  }) async {
    _ensureInterceptors();
    if (token.isEmpty) {
      _dio.options.headers['Authorization'] = '';
    } else {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }

    _dio.options.responseType = ResponseType.json;

    try {
      Response response = await _dio.delete(
        url,
        data: data.isEmpty ? null : data,
        queryParameters: queryParameters,
      );

      if (response.statusCode == StatusCodeEnum.success.code ||
          response.statusCode == StatusCodeEnum.created.code ||
          response.statusCode == 204) {
        onSuccess(response.data);
      } else {
        _processNot200StatusCode(response: response, onError: onError);
      }
    } on Exception catch (error) {
      _exceptionHandling(error, onError);
    }
  }

  static Future<void> put({
    required String token,
    required String url,
    required Map<String, dynamic> data,
    Map<String, dynamic> queryParameters = const {},
    required Function(dynamic data) onSuccess,
    required Function(String errorMessage) onError,
    Function(int sent, int total)? onSendProgress,
    Function(int sent, int total)? onReceiveProgress,
  }) async {
    _ensureInterceptors();
    if (token.isEmpty) {
      _dio.options.headers['Authorization'] = '';
    } else {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }

    _dio.options.responseType = ResponseType.json;

    try {
      Response response = await _dio.put(
        url,
        data: data,
        queryParameters: queryParameters,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );

      if (response.statusCode == StatusCodeEnum.success.code ||
          response.statusCode == StatusCodeEnum.created.code) {
        onSuccess(response.data);
      } else {
        _processNot200StatusCode(response: response, onError: onError);
      }
    } on Exception catch (error) {
      _exceptionHandling(error, onError);
    }
  }

  static Future<void> get({
    required String url,
    required String token,
    Map<String, dynamic> data = const {},
    Map<String, dynamic> queryParameters = const {},
    required Function(dynamic data) onSuccess,
    required Function(String errorMessage) onError,
    Function(int sent, int total)? onReceiveProgress,
  }) async {
    _ensureInterceptors();
    if (token.isEmpty) {
      _dio.options.headers['Authorization'] = '';
    } else {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }

    _dio.options.responseType = ResponseType.json;

    try {
      Response response = await _dio.get(
        url,
        data: data,
        queryParameters: queryParameters,
        onReceiveProgress: onReceiveProgress,
      );

      if (response.statusCode == StatusCodeEnum.success.code ||
          response.statusCode == StatusCodeEnum.created.code) {
        onSuccess(response.data);
      } else {
        _processNot200StatusCode(response: response, onError: onError);
      }
    } on Exception catch (error) {
      _exceptionHandling(error, onError);
    }
  }

  static Future<void> downloadFileAsBytes({
    required String token,
    required String url,
    Map<String, dynamic> data = const {},
    Map<String, dynamic> queryParameters = const {},
    required String pathToSave,
    required Function(dynamic data) onSuccess,
    required Function(String errorMessage) onError,
    Function(int sent, int total)? onReceiveProgress,
  }) async {
    _ensureInterceptors();
    if (token.isEmpty) {
      _dio.options.headers['Authorization'] = '';
    } else {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }

    _dio.options.responseType = ResponseType.bytes;

    try {
      Response<List<int>> response = await _dio.get<List<int>>(
        url,
        data: data,
        queryParameters: queryParameters,
        onReceiveProgress: onReceiveProgress,
      );

      if (response.statusCode == StatusCodeEnum.success.code ||
          response.statusCode == StatusCodeEnum.created.code) {
        final savedFile = await File(pathToSave).create(recursive: true);
        await savedFile.writeAsBytes(
          response.data!,
          mode: FileMode.write,
          flush: true,
        );

        onSuccess(response.data);
      } else {
        _processNot200StatusCode(response: response, onError: onError);
      }
    } on Exception catch (error) {
      _exceptionHandling(error, onError);
    }
  }

  static void _processNot200StatusCode({
    required Response response,
    required Function(String errorMessage) onError,
  }) {
    if (response.statusCode != null) {
      String errorMessage = '';

      if (response.statusCode == 400 ||
          response.statusCode == 401 ||
          response.statusCode == 422 ||
          response.statusCode == 500) {
        try {
          if (response.data != null && response.data is Map) {
            final responseData = response.data as Map<String, dynamic>;
            if (responseData.containsKey('errors') &&
                responseData['errors'] != null) {
              final errors = responseData['errors'];
              if (errors is Map) {
                final errorList = <String>[];
                errors.forEach((key, value) {
                  if (value is List) {
                    errorList.addAll(value.map((e) => e.toString()));
                  } else {
                    errorList.add(value.toString());
                  }
                });
                errorMessage = errorList.join(', ');
              } else if (errors is List) {
                errorMessage = errors.map((e) => e.toString()).join(', ');
              }
            } else if (responseData.containsKey('message') &&
                responseData['message'] != null) {
              errorMessage = responseData['message'].toString();
            } else if (responseData.containsKey('error') &&
                responseData['error'] != null) {
              if (responseData['error'] is String) {
                errorMessage = responseData['error'].toString();
              } else if (responseData['error'] is Map) {
                final errorMap = responseData['error'] as Map<String, dynamic>;
                if (errorMap.containsKey('message')) {
                  errorMessage = errorMap['message'].toString();
                }
              }
            }
          }
        } catch (_) {}
      }

      if (errorMessage.isEmpty) {
        final status = StatusCodeEnum.from(code: response.statusCode!);
        errorMessage =
            'Status code: ${response.statusCode} - ${status?.message ?? "Unknown Error"}';
      }

      onError('${response.statusCode}|$errorMessage');
    }
  }

  static void _exceptionHandling(
    Exception exception,
    Function(String errorMessage) onError,
  ) {
    final exceptionMessage = exception.toString();
    onError(
      exceptionMessage.substring(
        0,
        exceptionMessage.length > AppConstants.maxExceptionMessageLength
            ? AppConstants.maxExceptionMessageLength
            : exceptionMessage.length,
      ),
    );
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
        statusCode == 204) {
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
