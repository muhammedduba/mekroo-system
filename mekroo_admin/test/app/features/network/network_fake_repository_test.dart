import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';
import 'package:mekroo_admin/app/configs/i18n/app_translations.dart';
import 'package:mekroo_admin/app/core/error/app_failures.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_demo_data.dart';
import 'package:mekroo_admin/app/features/network/data/repository/network_fake_repository.dart';

void main() {
  setUpAll(() {
    Get.addTranslations(AppTranslations().keys);
    Get.locale = AppTranslations.fallbackLocale;
  });

  final demo = NetworkDemoData.network;

  test('a fresh store has no network and revision 0', () async {
    final snapshot = (await NetworkFakeRepository().getNetwork()).getOrElse(() => throw 'failed');
    expect(snapshot.data, isNull);
    expect(snapshot.revision, 0);
  });

  test('save sequence: 0 → 1 → 2, then a stale revision is a 409', () async {
    final repository = NetworkFakeRepository();

    expect(await repository.saveNetwork(demo, 0), const Right<Failure, int>(1));
    final loaded = (await repository.getNetwork()).getOrElse(() => throw 'failed');
    expect(loaded.data, demo);
    expect(loaded.revision, 1);

    expect(await repository.saveNetwork(demo, 1), const Right<Failure, int>(2));

    final stale = await repository.saveNetwork(demo, 1);
    final failure = stale.swap().getOrElse(() => throw 'expected a failure');
    expect(failure, isA<ConflictFailure>());
    expect(failure.message, 'تغيرت البيانات في نافذة أخرى. أعد تحميل الصفحة قبل الحفظ.');
  });

  test('revision 0 while a network is stored is a 409', () async {
    final repository = NetworkFakeRepository()..seed(demo, 4);
    expect((await repository.saveNetwork(demo, 0)).isLeft(), isTrue);
    expect(await repository.saveNetwork(demo, 4), const Right<Failure, int>(5));
  });

  test('invalid fields and broken integrity answer like the server', () async {
    final repository = NetworkFakeRepository();

    final fields = (await repository.saveNetwork(demo.copyWith(transfer: 90), 0)).swap().getOrElse(() => throw 'x');
    expect(fields, isA<BadRequestFailure>());
    expect(fields.message, 'تعذر حفظ البيانات، تحقق من الحقول وأعد المحاولة');

    final lonelyActive = demo.copyWith(
      routes: [
        demo.routes.first.copyWith(status: RouteStatusEnum.active, nodes: demo.routes.first.nodes.take(1).toList()),
      ],
    );
    final integrity = (await repository.saveNetwork(lonelyActive, 0)).swap().getOrElse(() => throw 'x');
    expect(integrity, isA<BadRequestFailure>());
    expect(integrity.message, 'تحقق من المدن ونقاط المسارات النشطة');
  });

  test('debug switches: conflict and failure', () async {
    final repository = NetworkFakeRepository()..simulateConflict = true;
    expect((await repository.saveNetwork(demo, 0)).swap().getOrElse(() => throw 'x'), isA<ConflictFailure>());

    repository
      ..simulateConflict = false
      ..failure = UnauthorizedFailure(message: 'يرجى تسجيل الدخول');
    expect((await repository.getNetwork()).swap().getOrElse(() => throw 'x').message, 'يرجى تسجيل الدخول');
  });

  test('answers after a short latency so saving states are visible', () async {
    final watch = Stopwatch()..start();
    await NetworkFakeRepository().getNetwork();
    expect(watch.elapsedMilliseconds, greaterThanOrEqualTo(250));
    expect(watch.elapsedMilliseconds, lessThan(1000));
  });
}
