import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/core/services/map/app_map_camera_service.dart';
import 'package:mekroo_admin/app/features/routes/list/design/controller/routes_controller.dart';
import 'package:mekroo_admin/app/features/routes/list/design/controller/routes_event.dart';
import 'package:mekroo_admin/app/features/routes/list/design/controller/routes_state.dart';

import '../../../../helpers/workspace_harness.dart';

void main() {
  setUpArabic();

  late WorkspaceHarness workspace;
  late AppMapCameraService cameras;
  late RoutesController controller;

  setUp(() async {
    workspace = WorkspaceHarness();
    await workspace.load();
    await workspace.on(WorkspaceEvent.tabSelected(WorkspaceTabEnum.routes));
    cameras = AppMapCameraService(workspace.controller);
    controller = RoutesController(workspace.controller, cameras)..onInit();
  });

  tearDown(() {
    controller.onClose();
    cameras.dispose();
  });

  RoutesState state() => controller.state.value;

  Future<void> on(RoutesEvent event) async {
    controller.on(event: event);
    await pumpEventQueue();
  }

  test('starts on the demo city with its routes and the selected one', () {
    expect(state().city?.name, 'حلب');
    expect(state().cities.map((c) => c.id), ['aleppo', 'damascus']);
    expect(state().routes.map((r) => r.id), ['a1', 'a6']);
    expect(state().route?.id, 'a1');
    expect(state().search, '');
  });

  test('a route card selects it and leaves add mode', () async {
    await workspace.on(WorkspaceEvent.addModeToggled());
    await on(RoutesEvent.routeSelected('a6'));

    expect(state().route?.id, 'a6');
    expect(workspace.state.isAdding, isFalse);
  });

  test('another city selects its first route (none in the demo) and leaves add mode, keeping the search', () async {
    await on(RoutesEvent.searchChanged('A'));
    await workspace.on(WorkspaceEvent.addModeToggled());
    await on(RoutesEvent.cityChanged('damascus'));

    expect(state().city?.id, 'damascus');
    expect(state().routes, isEmpty);
    expect(state().route, isNull);
    expect(state().search, 'A');
    expect(workspace.state.isAdding, isFalse);
  });

  test('the search filters "{name} {code}" and keeps a hidden selection', () async {
    await on(RoutesEvent.searchChanged('A/6'));

    expect(state().routes.map((r) => r.id), ['a6']);
    expect(state().route?.id, 'a1');

    await on(RoutesEvent.searchChanged('a/6'));
    expect(state().routes, isEmpty);
  });

  test('a new route is created, selected, the search cleared, adding on, and the editor opened', () async {
    await on(RoutesEvent.searchChanged('zzz'));
    await on(RoutesEvent.routeCreated(name: '  دائري جنوبي ', code: ' A/2 '));

    final created = workspace.state.currentRoute!;
    expect(created.name, 'دائري جنوبي');
    expect(created.code, 'A/2');
    expect(created.nodes, isEmpty);
    expect(state().route?.id, created.id);
    expect(state().search, '');
    expect(workspace.state.isAdding, isTrue);
    expect(workspace.state.tab, WorkspaceTabEnum.edit);
    expect(workspace.state.dirty, isTrue);
  });

  test('a blank name creates nothing', () async {
    await on(RoutesEvent.routeCreated(name: '   ', code: 'X'));

    expect(workspace.state.data.routes, hasLength(2));
    expect(workspace.state.tab, WorkspaceTabEnum.routes);
  });

  test('"تعديل المسار" opens the editor with add mode off', () async {
    await workspace.on(WorkspaceEvent.addModeToggled());
    await on(RoutesEvent.editPressed());

    expect(workspace.state.tab, WorkspaceTabEnum.edit);
    expect(workspace.state.isAdding, isFalse);
  });

  test('the map view is kept for the city and offered back', () async {
    expect(controller.keptCamera, isNull);

    await on(RoutesEvent.cameraChanged(center: const LatLng(36.21, 37.14), zoom: 16));

    expect(controller.keptCamera, (center: const LatLng(36.21, 37.14), zoom: 16.0));
    await on(RoutesEvent.cityChanged('damascus'));
    expect(controller.keptCamera, isNull);
  });

  test('unsaved edits elsewhere show at once', () async {
    await workspace.on(WorkspaceEvent.pointAdded(lat: 36.2, lng: 37.1));

    expect(state().route?.nodes, hasLength(8));
  });
}
