import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/features/dashboard/data/models/network_stats_model.dart';
import 'package:mekroo_admin/app/features/dashboard/design/controller/dashboard_controller.dart';
import 'package:mekroo_admin/app/features/dashboard/design/controller/dashboard_event.dart';

import '../../../helpers/workspace_harness.dart';

void main() {
  setUpArabic();

  late WorkspaceHarness workspace;
  late DashboardController controller;

  setUp(() async {
    workspace = WorkspaceHarness();
    await workspace.load();
    controller = DashboardController(workspace.controller)..onInit();
  });

  tearDown(() => controller.onClose());

  NetworkStatsModel stats() => controller.state.value.stats;

  test('starts with the stats of the current workspace network', () {
    expect(stats(), NetworkStatsModel.fromNetwork(workspace.state.data));
    expect(stats().pointsCount, 11);
  });

  test('an unsaved edit is counted at once', () async {
    await workspace.on(WorkspaceEvent.pointAdded(lat: 36.2, lng: 37.1));

    expect(workspace.state.dirty, isTrue);
    expect(stats().pointsCount, 12);
    expect(stats(), NetworkStatsModel.fromNetwork(workspace.state.data));
  });

  test('changes that keep the same network do not produce a new state', () async {
    final before = controller.state.value;
    var changes = 0;
    final subscription = controller.state.listen((_) => changes++);

    await workspace.on(WorkspaceEvent.toastShown('مرحبا'));
    await workspace.on(WorkspaceEvent.tabSelected(WorkspaceTabEnum.cities));
    await workspace.on(WorkspaceEvent.searchChanged('حلب'));

    expect(changes, 0);
    expect(identical(controller.state.value, before), isTrue);
    await subscription.cancel();
  });

  test('"استعراض المسارات" selects the routes screen', () async {
    controller.on(event: DashboardEvent.routesPressed());

    expect(workspace.state.tab, WorkspaceTabEnum.routes);
  });

  test('after close, data changes are no longer followed', () async {
    final before = stats();
    controller.onClose();

    await workspace.on(WorkspaceEvent.pointAdded(lat: 36.2, lng: 37.1));

    expect(stats(), before);
  });

  test('started twice keeps a single worker', () async {
    controller.on(event: DashboardEvent.started());
    var changes = 0;
    final subscription = controller.state.listen((_) => changes++);

    await workspace.on(WorkspaceEvent.pointAdded(lat: 36.2, lng: 37.1));

    expect(changes, 1);
    await subscription.cancel();
  });
}
