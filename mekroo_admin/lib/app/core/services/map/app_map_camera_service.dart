import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_state.dart';

/// The route map view kept between the routes screen and the editor.
///
/// The original keeps one `MapCanvas` mounted across those two tabs, so its pan and zoom survive the
/// switch; any other tab unmounts it and the next one starts on the city at zoom 14.
class AppMapCameraService {
  AppMapCameraService(WorkspaceController workspace) {
    _worker = ever(workspace.state, _workspaceChanged);
  }

  late final Worker _worker;
  ({String cityId, LatLng center, double zoom})? _camera;

  /// The kept view of [cityId], or null (another city, or another tab since).
  ({LatLng center, double zoom})? cameraOf(String cityId) {
    final camera = _camera;
    if (camera == null || camera.cityId != cityId) return null;
    return (center: camera.center, zoom: camera.zoom);
  }

  void remember(String cityId, LatLng center, double zoom) => _camera = (cityId: cityId, center: center, zoom: zoom);

  void dispose() => _worker.dispose();

  void _workspaceChanged(WorkspaceState workspace) {
    if (workspace.tab != WorkspaceTabEnum.routes && workspace.tab != WorkspaceTabEnum.edit) _camera = null;
  }
}
