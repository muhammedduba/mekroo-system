import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/core/services/map/app_map_camera_service.dart';
import 'package:mekroo_admin/app/features/routes/edit/design/controller/route_edit_controller.dart';
import 'package:mekroo_admin/app/features/routes/edit/design/controller/route_edit_event.dart';
import 'package:mekroo_admin/app/features/routes/edit/design/controller/route_edit_state.dart';
import 'package:get/get.dart';

import '../../../../helpers/fake_browser_service.dart';
import '../../../../helpers/workspace_harness.dart';

void main() {
  setUpArabic();

  late WorkspaceHarness workspace;
  late AppMapCameraService cameras;
  late FakeBrowserService browser;
  late RouteEditController controller;

  setUp(() async {
    workspace = WorkspaceHarness();
    await workspace.load();
    await workspace.on(WorkspaceEvent.editOpened());
    cameras = AppMapCameraService(workspace.controller);
    browser = FakeBrowserService();
    controller = RouteEditController(workspace.controller, cameras, browser)..onInit();
  });

  tearDown(() {
    controller.onClose();
    cameras.dispose();
  });

  RouteEditState state() => controller.state.value;

  Future<void> on(RouteEditEvent event) async {
    controller.on(event: event);
    await pumpEventQueue();
  }

  test('starts on the selected demo route of the current city, add mode off', () {
    expect(state().city?.id, 'aleppo');
    expect(state().route?.id, 'a1');
    expect(state().route?.nodes, hasLength(7));
    expect(state().isAdding, isFalse);
    expect(state().isAfterErrorBanner, isFalse);
  });

  test('follows the workspace: add mode, unsaved edits, no route after another city', () async {
    await on(RouteEditEvent.addModeToggled());
    expect(state().isAdding, isTrue);

    await workspace.on(WorkspaceEvent.pointAdded(lat: 36.2, lng: 37.1));
    expect(state().route?.nodes, hasLength(8));

    await workspace.on(WorkspaceEvent.cityChanged('damascus'));
    expect(state().city?.id, 'damascus');
    expect(state().route, isNull);
    expect(state().isAdding, isFalse);
  });

  test('back opens the routes screen with add mode off and keeps the edits', () async {
    await on(RouteEditEvent.nameChanged('دائري'));
    await on(RouteEditEvent.addModeToggled());
    await on(RouteEditEvent.backPressed());

    expect(workspace.state.tab, WorkspaceTabEnum.routes);
    expect(workspace.state.isAdding, isFalse);
    expect(workspace.route('a1').name, 'دائري');
    expect(workspace.state.dirty, isTrue);
  });

  test('the route fields reach the workspace: name, code, speed (clamped)', () async {
    await on(RouteEditEvent.nameChanged('خط جديد'));
    await on(RouteEditEvent.codeChanged('B/1'));
    await on(RouteEditEvent.speedChanged(500));

    expect(workspace.route('a1').name, 'خط جديد');
    expect(workspace.route('a1').code, 'B/1');
    expect(workspace.route('a1').speed, 120);
    expect(state().route?.name, 'خط جديد');
  });

  test('activating needs two points: refused with the toast, accepted otherwise', () async {
    await workspace.on(WorkspaceEvent.routeCreated(name: 'فارغ', code: 'E'));
    await on(RouteEditEvent.statusChanged(RouteStatusEnum.active));

    expect(state().route?.status, RouteStatusEnum.draft);
    expect(workspace.messages.toasts, [AppStrings.activationNeedsPoints.tr]);

    await on(RouteEditEvent.pointAdded(const LatLng(36.2, 37.1)));
    await on(RouteEditEvent.pointAdded(const LatLng(36.21, 37.12)));
    await on(RouteEditEvent.statusChanged(RouteStatusEnum.active));
    expect(state().route?.status, RouteStatusEnum.active);
  });

  test('delete asks first: cancel keeps the route, confirm removes it and clears the selection', () async {
    workspace.messages.answers.add(false);
    await on(RouteEditEvent.deletePressed());
    expect(workspace.messages.questions, [AppStrings.confirmDeleteRoute.tr]);
    expect(state().route?.id, 'a1');

    await on(RouteEditEvent.deletePressed());
    expect(workspace.state.data.routes.map((r) => r.id), ['a6']);
    expect(state().route, isNull);
    expect(workspace.state.tab, WorkspaceTabEnum.edit);
  });

  test('the colour field opens the browser picker at the field and each colour recolours the route', () async {
    const rect = Rect.fromLTWH(1100, 300, 160, 35);
    await on(RouteEditEvent.colorPickRequested(rect));

    expect(browser.colorPicks, hasLength(1));
    expect(browser.colorPicks.single.color, workspace.route('a1').color);
    expect(browser.colorPicks.single.rect, rect);

    browser.emitColor('#ff0000');
    await pumpEventQueue();
    expect(state().route?.color, '#ff0000');
    browser.emitColor('#00ff00');
    await pumpEventQueue();
    expect(workspace.route('a1').color, '#00ff00');
    expect(workspace.state.dirty, isTrue);
  });

  test('without a route the colour picker does not open', () async {
    await workspace.on(WorkspaceEvent.cityChanged('damascus'));
    await on(RouteEditEvent.colorPickRequested(Rect.zero));

    expect(browser.colorPicks, isEmpty);
  });

  test('map clicks add "نقطة n" with a 0.5 stop; a pin drag moves its point', () async {
    await on(RouteEditEvent.pointAdded(const LatLng(36.2, 37.1)));

    final added = state().route!.nodes.last;
    expect(added.name, AppStrings.newPointName.trParams({'n': '8'}));
    expect(added.stop, 0.5);
    expect((added.lat, added.lng), (36.2, 37.1));

    await on(RouteEditEvent.pointMoved(pointId: added.id, point: const LatLng(36.25, 37.15)));
    expect((state().route!.nodes.last.lat, state().route!.nodes.last.lng), (36.25, 37.15));
  });

  test('point fields: rename, clamped coordinates and stop', () async {
    final id = state().route!.nodes.first.id;
    await on(RouteEditEvent.pointRenamed(pointId: id, name: 'البداية'));
    await on(RouteEditEvent.pointLatChanged(pointId: id, lat: 100));
    await on(RouteEditEvent.pointLngChanged(pointId: id, lng: -200));
    await on(RouteEditEvent.pointStopChanged(pointId: id, stop: 61));

    final point = state().route!.nodes.first;
    expect(point.name, 'البداية');
    expect(point.lat, 85);
    expect(point.lng, -180);
    expect(point.stop, 60);
  });

  test('reorder: up (+1) swaps with the next index, down (−1) with the previous', () async {
    final ids = [for (final node in state().route!.nodes) node.id];
    await on(RouteEditEvent.pointReordered(index: 2, step: 1));

    expect([for (final node in state().route!.nodes) node.id], [...ids.take(2), ids[3], ids[2], ...ids.skip(4)]);

    await on(RouteEditEvent.pointReordered(index: 3, step: -1));
    expect([for (final node in state().route!.nodes) node.id], ids);
  });

  test('deleting a point of an active two-point route demotes it to draft', () async {
    await workspace.on(WorkspaceEvent.routeCreated(name: 'قصير', code: 'S'));
    await on(RouteEditEvent.pointAdded(const LatLng(36.2, 37.1)));
    await on(RouteEditEvent.pointAdded(const LatLng(36.21, 37.12)));
    await on(RouteEditEvent.statusChanged(RouteStatusEnum.active));

    await on(RouteEditEvent.pointDeleted(state().route!.nodes.first.id));
    expect(state().route?.nodes, hasLength(1));
    expect(state().route?.status, RouteStatusEnum.draft);
  });

  test('the map view is shared with the routes screen for the same city', () async {
    expect(controller.keptCamera, isNull);

    await on(RouteEditEvent.cameraChanged(center: const LatLng(36.21, 37.14), zoom: 16));

    expect(controller.keptCamera, (center: const LatLng(36.21, 37.14), zoom: 16.0));
    expect(cameras.cameraOf('aleppo'), (center: const LatLng(36.21, 37.14), zoom: 16.0));
  });
}
