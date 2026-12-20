import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';
import 'package:mekroo_admin/app/core/error/app_failures.dart';
import 'package:mekroo_admin/app/features/network/data/models/city_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_demo_data.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_model.dart';

import '../../../helpers/workspace_harness.dart';

void main() {
  setUpArabic();

  test('initial state is the original useState values', () {
    final state = WorkspaceHarness().state;
    expect(state.data, NetworkDemoData.network);
    expect(state.revision, 0);
    expect(state.loaded, isFalse);
    expect(state.error, '');
    expect(state.dirty, isFalse);
    expect(state.saving, isFalse);
    expect(state.tab, WorkspaceTabEnum.dashboard);
    expect(state.cityId, 'aleppo');
    expect(state.selectedRouteId, 'a1');
    expect(state.search, '');
    expect(state.isAdding, isFalse);
    expect(state.focus, 0);
    expect(state.toast, '');
  });

  test('nothing saved yet: the demo stays, revision 0, loaded', () async {
    final harness = WorkspaceHarness();
    await harness.load();

    expect(harness.state.data, NetworkDemoData.network);
    expect(harness.state.revision, 0);
    expect(harness.state.loaded, isTrue);
    expect(harness.state.isSample, isTrue);
    expect(harness.state.cityId, 'aleppo');
    expect(harness.state.selectedRouteId, 'a1');
    expect(harness.state.error, '');
  });

  test('a saved network replaces the demo and selects its first city and first route overall', () async {
    final demo = NetworkDemoData.network;
    // Damascus first, but the first route belongs to aleppo: the current route is then none.
    final saved = NetworkModel(
      cities: [demo.cities[1], demo.cities[0]],
      routes: demo.routes.reversed.toList(),
      transfer: 5,
    );
    final harness = WorkspaceHarness()..repository.seed(saved, 5);
    await harness.load();

    expect(harness.state.data, saved);
    expect(harness.state.revision, 5);
    expect(harness.state.loaded, isTrue);
    expect(harness.state.cityId, 'damascus');
    expect(harness.state.selectedRouteId, 'a6');
    expect(harness.state.currentRoute, isNull);
  });

  test('an empty saved network has no current city', () async {
    final harness = WorkspaceHarness()
      ..repository.seed(const NetworkModel(cities: <CityModel>[], routes: [], transfer: 3), 1);
    await harness.load();

    expect(harness.state.cityId, isNull);
    expect(harness.state.currentCity, isNull);
    expect(harness.state.visibleRoutes, isEmpty);
  });

  test('a failed load keeps the demo, shows the server message and stays not loaded', () async {
    final harness = WorkspaceHarness()..repository.failure = UnauthorizedFailure(message: 'يرجى تسجيل الدخول');
    await harness.load();

    expect(harness.state.error, 'يرجى تسجيل الدخول');
    expect(harness.state.loaded, isFalse);
    expect(harness.state.canSave, isFalse);
    expect(harness.state.data, NetworkDemoData.network);
  });

  test('a failure without a message shows "تعذر تحميل البيانات"', () async {
    final harness = WorkspaceHarness()..repository.failure = UnknownFailure(message: '');
    await harness.load();
    expect(harness.state.error, 'تعذر تحميل البيانات');
  });

  test('loading runs only once', () async {
    final harness = WorkspaceHarness();
    await harness.load();
    harness.repository.seed(NetworkDemoData.network.copyWith(transfer: 9), 7);
    await harness.load();
    expect(harness.state.revision, 0);
  });
}
