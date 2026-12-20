import 'package:dartz/dartz.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/i18n/app_translations.dart';
import 'package:mekroo_admin/app/core/api/api_provider.dart';
import 'package:mekroo_admin/app/core/error/app_failures.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_demo_data.dart';
import 'package:mekroo_admin/app/features/network/data/repository/network_api_repository.dart';

import '../../../helpers/reference_reader.dart';

/// Records the last request and answers with a canned status and body.
class _Server implements HttpClientAdapter {
  int status = 200;
  String body = '{}';
  RequestOptions? lastRequest;
  String? lastBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    if (requestStream != null) lastBody = utf8.decode(await requestStream.expand((chunk) => chunk).toList());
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

void main() {
  late _Server server;
  final repository = NetworkApiRepository();

  setUpAll(() {
    Get.addTranslations(AppTranslations().keys);
    Get.locale = AppTranslations.fallbackLocale;
  });

  setUp(() {
    server = _Server();
    ApiProvider.debugAdapter = server;
  });

  test('GET with nothing saved gives a snapshot without data', () async {
    server.body = jsonEncode({'data': null, 'revision': 0});
    final snapshot = (await repository.getNetwork()).getOrElse(() => throw 'failed');
    expect(snapshot.data, isNull);
    expect(snapshot.revision, 0);
    expect(server.lastRequest!.method, 'GET');
    expect(server.lastRequest!.path, '/api/network');
  });

  test('GET parses a saved network', () async {
    server.body = ReferenceReader.project('reference/web/docs/network.example.json');
    final snapshot = (await repository.getNetwork()).getOrElse(() => throw 'failed');
    expect(snapshot.data, NetworkDemoData.network);
  });

  test('PUT sends {data, revision} and returns the new revision', () async {
    server.body = jsonEncode({'revision': 2});
    final result = await repository.saveNetwork(NetworkDemoData.network, 1);

    expect(result, const Right<Failure, int>(2));
    expect(server.lastRequest!.method, 'PUT');
    final sent = jsonDecode(server.lastBody!) as Map<String, dynamic>;
    expect(sent.keys, ['data', 'revision']);
    expect(sent['revision'], 1);
    expect(sent['data'], jsonDecode(jsonEncode(NetworkDemoData.network.toJson())));
  });

  final serverErrors = <int, (Type, String)>{
    400: (BadRequestFailure, 'تحقق من المدن ونقاط المسارات النشطة'),
    401: (UnauthorizedFailure, 'يرجى تسجيل الدخول'),
    403: (ForbiddenFailure, 'طلب غير مسموح'),
    409: (ConflictFailure, 'تغيرت البيانات في نافذة أخرى. أعد تحميل الصفحة قبل الحفظ.'),
  };

  serverErrors.forEach((status, expected) {
    test('$status keeps the server message', () async {
      server
        ..status = status
        ..body = jsonEncode({'error': expected.$2});
      final failure = (await repository.saveNetwork(NetworkDemoData.network, 1)).swap().getOrElse(() => throw 'x');
      expect(failure.runtimeType, expected.$1);
      expect(failure.message, expected.$2);
    });
  });

  test('a success body of the wrong shape gives "تعذر تحميل البيانات"', () async {
    server.body = jsonEncode({'unexpected': true});
    final failure = (await repository.getNetwork()).swap().getOrElse(() => throw 'x');
    expect(failure, isA<UnknownFailure>());
    expect(failure.message, 'تعذر تحميل البيانات');

    server.body = '<html>not json</html>';
    expect((await repository.getNetwork()).swap().getOrElse(() => throw 'x').message, 'تعذر تحميل البيانات');
  });
}
