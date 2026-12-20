import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/core/services/map/app_map_camera_service.dart';

import '../../../helpers/workspace_harness.dart';

void main() {
  setUpArabic();

  late WorkspaceHarness workspace;
  late AppMapCameraService service;

  setUp(() async {
    workspace = WorkspaceHarness();
    await workspace.load();
    await workspace.on(WorkspaceEvent.tabSelected(WorkspaceTabEnum.routes));
    service = AppMapCameraService(workspace.controller);
  });

  tearDown(() => service.dispose());

  test('keeps the last view of a city', () {
    service.remember('aleppo', const LatLng(36.2, 37.1), 15);

    expect(service.cameraOf('aleppo'), (center: const LatLng(36.2, 37.1), zoom: 15.0));
    expect(service.cameraOf('damascus'), isNull);
  });

  test('survives the switch between the routes screen and the editor', () async {
    service.remember('aleppo', const LatLng(36.2, 37.1), 15);

    await workspace.on(WorkspaceEvent.editOpened());
    await workspace.on(WorkspaceEvent.backToRoutes());

    expect(service.cameraOf('aleppo'), isNotNull);
  });

  test('is forgotten once another screen opens', () async {
    service.remember('aleppo', const LatLng(36.2, 37.1), 15);

    await workspace.on(WorkspaceEvent.tabSelected(WorkspaceTabEnum.dashboard));
    await workspace.on(WorkspaceEvent.tabSelected(WorkspaceTabEnum.routes));

    expect(service.cameraOf('aleppo'), isNull);
  });
}
