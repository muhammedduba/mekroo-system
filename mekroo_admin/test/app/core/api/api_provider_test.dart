import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/i18n/app_translations.dart';
import 'package:mekroo_admin/app/core/api/api_provider.dart';
import 'package:mekroo_admin/app/core/error/app_failures.dart';

/// Answers every request with a canned status and body, or throws [error].
class _FakeAdapter implements HttpClientAdapter {
  final int status;
  final String body;
  final DioExceptionType? error;

  _FakeAdapter({this.status = 200, this.body = '{}', this.error});

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (error != null) throw DioException(requestOptions: options, type: error!);
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Future<(dynamic, Failure?)> _get() async {
  dynamic data;
  Failure? failure;
  await ApiProvider.get(url: '/api/network', onSuccess: (value) => data = value, onError: (value) => failure = value);
  return (data, failure);
}

void main() {
  setUpAll(() {
    Get.addTranslations(AppTranslations().keys);
    Get.locale = AppTranslations.fallbackLocale;
  });

  test('200 with JSON calls onSuccess with the data', () async {
    ApiProvider.debugAdapter = _FakeAdapter(body: jsonEncode({'data': null, 'revision': 0}));
    final (data, failure) = await _get();
    expect(failure, isNull);
    expect(data, {'data': null, 'revision': 0});
  });

  const serverMessage = 'تغيرت البيانات في نافذة أخرى. أعد تحميل الصفحة قبل الحفظ.';
  final expectedTypes = <int, Type>{
    400: BadRequestFailure,
    401: UnauthorizedFailure,
    403: ForbiddenFailure,
    404: NotFoundFailure,
    409: ConflictFailure,
    422: BadRequestFailure,
    500: ServerFailure,
    503: ServerFailure,
  };

  expectedTypes.forEach((status, type) {
    test('$status with {error} becomes $type carrying the server message', () async {
      ApiProvider.debugAdapter = _FakeAdapter(status: status, body: jsonEncode({'error': serverMessage}));
      final (data, failure) = await _get();
      expect(data, isNull);
      expect(failure.runtimeType, type);
      expect(failure!.message, serverMessage);
      expect(failure.statusCode, status);
    });
  });

  test('409 without a body falls back to the conflict text', () async {
    ApiProvider.debugAdapter = _FakeAdapter(status: 409, body: '');
    final (_, failure) = await _get();
    expect(failure, isA<ConflictFailure>());
    expect(failure!.message, AppStrings.conflict.tr);
  });

  test('{message} is used when there is no {error}', () async {
    ApiProvider.debugAdapter = _FakeAdapter(status: 400, body: jsonEncode({'message': 'رسالة'}));
    final (_, failure) = await _get();
    expect(failure!.message, 'رسالة');
  });

  test('a non-JSON error body gives the fallback of its type', () async {
    ApiProvider.debugAdapter = _FakeAdapter(status: 500, body: '<html>oops</html>');
    final (_, failure) = await _get();
    expect(failure, isA<ServerFailure>());
    expect(failure!.message, AppStrings.internalServerError.tr);
  });

  test('a connection error becomes NoInternetConnectionFailure', () async {
    ApiProvider.debugAdapter = _FakeAdapter(error: DioExceptionType.connectionError);
    final (_, failure) = await _get();
    expect(failure, isA<NoInternetConnectionFailure>());
    expect(failure!.message, AppStrings.noInternetConnection.tr);
  });

  test('a receive timeout becomes TimeoutFailure', () async {
    ApiProvider.debugAdapter = _FakeAdapter(error: DioExceptionType.receiveTimeout);
    final (_, failure) = await _get();
    expect(failure, isA<TimeoutFailure>());
  });

  test('PUT sends the JSON body and reads the new revision', () async {
    ApiProvider.debugAdapter = _FakeAdapter(body: jsonEncode({'revision': 2}));
    dynamic data;
    await ApiProvider.put(
      url: '/api/network',
      data: {'data': {}, 'revision': 1},
      onSuccess: (value) => data = value,
      onError: (_) {},
    );
    expect(data, {'revision': 2});
  });
}
