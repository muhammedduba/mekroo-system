import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';
import 'package:mekroo_admin/app/configs/i18n/app_translations.dart';
import 'package:mekroo_admin/app/core/api/api_provider.dart';
import 'package:mekroo_admin/app/core/api/mock/mock_network_server.dart';
import 'package:mekroo_admin/app/core/api/mock/mock_server_interceptor.dart';
import 'package:mekroo_admin/app/core/api/mock/mock_server_storage_stub.dart';
import 'package:mekroo_admin/app/core/error/app_failures.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_snapshot_model.dart';
import 'package:mekroo_admin/app/features/network/data/repository/network_api_repository.dart';

/// The app's real repository and HTTP client, answered by the in-app mock server.
void main() {
  final storage = MemoryMockServerStorage();
  final server = MockNetworkServer(
    storage: storage,
    seed: () async => File(MockNetworkServer.seedAsset).readAsString(),
  );
  final repository = NetworkApiRepository();

  setUpAll(() {
    Get.addTranslations(AppTranslations().keys);
    Get.locale = AppTranslations.fallbackLocale;
    ApiProvider.useInterceptor(MockServerInterceptor(server: server, latency: false));
  });
  setUp(server.reset);

  Future<NetworkSnapshotModel> load() async {
    final result = await repository.getNetwork();
    return result.getOrElse(() => throw StateError('$result'));
  }

  test('starts with the 14 governorates and 7 lines each, as a saved network (revision 1)', () async {
    final snapshot = await load();
    final data = snapshot.data!;

    expect(snapshot.revision, 1);
    expect(data.cities, hasLength(14));
    expect(data.routes, hasLength(98));
    for (final city in data.cities) {
      final routes = data.routes.where((route) => route.cityId == city.id).toList();
      expect(routes, hasLength(7), reason: city.name);
      expect(routes.every((route) => route.nodes.length == 7), isTrue);
      expect(routes.where((route) => route.status == RouteStatusEnum.draft), hasLength(1));
    }
    expect(data.cities.map((city) => city.name), containsAll(['حلب', 'دمشق', 'الحسكة']));
  });

  test('a save needs the current revision, is kept, and an old revision is a 409', () async {
    final first = await load();
    final renamed = first.data!.routes.first.copyWith(name: 'خط تجريبي');
    final edited = first.data!.copyWith(routes: [renamed, ...first.data!.routes.skip(1)]);

    expect(await repository.saveNetwork(edited, first.revision), const Right<Failure, int>(2));

    final again = await load();
    expect(again.revision, 2);
    expect(again.data!.routes.first.name, 'خط تجريبي');
    expect(storage.read('mekroo_admin.mock_network'), isNotNull, reason: 'Kept for the next page load');

    final stale = await repository.saveNetwork(edited, first.revision);
    expect(stale.fold((failure) => failure, (_) => null), isA<ConflictFailure>());
    expect(stale.fold((failure) => failure.message, (_) => null), AppStrings.conflict.tr);
  });

  test('an active route with fewer than 2 points is refused with the server message', () async {
    final first = await load();
    final broken = first.data!.routes.first.copyWith(nodes: [first.data!.routes.first.nodes.first]);
    final result = await repository.saveNetwork(
      first.data!.copyWith(routes: [broken, ...first.data!.routes.skip(1)]),
      first.revision,
    );

    expect(result.fold((failure) => failure, (_) => null), isA<BadRequestFailure>());
    expect(result.fold((failure) => failure.message, (_) => null), AppStrings.invalidNetwork.tr);
  });
}
