import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_state.dart';
import 'package:mekroo_admin/app/core/services/browser/app_browser_service.dart';
import 'package:mekroo_admin/app/core/services/map/app_map_camera_service.dart';

import 'route_edit_event.dart';
import 'route_edit_state.dart';

/// "تعديل المسار" screen (`tab === 'edit'`): the back button, the editable map and the details form.
///
/// Every rule lives in the [WorkspaceController]: this controller reads it and forwards the edits.
class RouteEditController extends GetxController {
  //region Constructors
  RouteEditController(this._workspace, this._cameras, this._browser);

  //endregion Constructors

  //region State
  final state = RouteEditState.defaultObj().obs;

  //endregion State

  final WorkspaceController _workspace;
  final AppMapCameraService _cameras;
  final AppBrowserService _browser;

  Worker? _workspaceWorker;

  /// *** region Lifecycle *** ///
  @override
  void onInit() {
    super.onInit();
    // Before the first build, so the screen never shows another route
    on(event: RouteEditEvent.started());
  }

  @override
  void onClose() {
    _workspaceWorker?.dispose();
    super.onClose();
  }

  /// *** endregion Lifecycle *** ///

  /// *** region Public Functions *** ///
  void on({required RouteEditEvent event}) {
    switch (event) {
      // Screen
      case RouteEditStartedEvent():
        _startedEvent(event);
      case RouteEditBackPressedEvent():
        _workspace.on(event: WorkspaceEvent.backToRoutes());
      case RouteEditCameraChangedEvent():
        _cameraChangedEvent(event);

      // Route
      case RouteEditNameChangedEvent():
        _workspace.on(event: WorkspaceEvent.routeNameChanged(event.name));
      case RouteEditCodeChangedEvent():
        _workspace.on(event: WorkspaceEvent.routeCodeChanged(event.code));
      case RouteEditColorPickRequestedEvent():
        _colorPickRequestedEvent(event);
      case RouteEditStatusChangedEvent():
        _workspace.on(event: WorkspaceEvent.routeStatusChanged(event.status));
      case RouteEditSpeedChangedEvent():
        _workspace.on(event: WorkspaceEvent.routeSpeedChanged(event.speed));
      case RouteEditDeletePressedEvent():
        _workspace.on(event: WorkspaceEvent.routeDeleteRequested());

      // Points
      case RouteEditAddModeToggledEvent():
        _workspace.on(event: WorkspaceEvent.addModeToggled());
      case RouteEditPointAddedEvent():
        _workspace.on(
          event: WorkspaceEvent.pointAdded(lat: event.point.latitude, lng: event.point.longitude),
        );
      case RouteEditPointMovedEvent():
        _workspace.on(
          event: WorkspaceEvent.pointMoved(
            pointId: event.pointId,
            lat: event.point.latitude,
            lng: event.point.longitude,
          ),
        );
      case RouteEditPointRenamedEvent():
        _workspace.on(
          event: WorkspaceEvent.pointRenamed(pointId: event.pointId, name: event.name),
        );
      case RouteEditPointDeletedEvent():
        _workspace.on(event: WorkspaceEvent.pointDeleted(event.pointId));
      case RouteEditPointReorderedEvent():
        _workspace.on(
          event: WorkspaceEvent.pointsReordered(index: event.index, step: event.step),
        );
      case RouteEditPointLatChangedEvent():
        _workspace.on(
          event: WorkspaceEvent.pointLatChanged(pointId: event.pointId, lat: event.lat),
        );
      case RouteEditPointLngChangedEvent():
        _workspace.on(
          event: WorkspaceEvent.pointLngChanged(pointId: event.pointId, lng: event.lng),
        );
      case RouteEditPointStopChangedEvent():
        _workspace.on(
          event: WorkspaceEvent.pointStopChanged(pointId: event.pointId, stop: event.stop),
        );
    }
  }

  /// The map view to start from for the current city (kept from the routes screen), if any.
  ({LatLng center, double zoom})? get keptCamera {
    final city = state.value.city;
    return city == null ? null : _cameras.cameraOf(city.id);
  }

  /// *** endregion Public Functions *** ///

  /// region Private Functions
  /// function to follow the workspace: city, selected route and add mode
  void _startedEvent(RouteEditStartedEvent event) {
    if (_workspaceWorker != null) return;

    _workspaceWorker = ever(_workspace.state, _workspaceChanged);
    _workspaceChanged(_workspace.state.value);
  }

  /// function to open the browser colour picker; every picked colour updates the current route
  /// (`onChange={e => update({ color: e.target.value })}`)
  void _colorPickRequestedEvent(RouteEditColorPickRequestedEvent event) {
    final route = state.value.route;
    if (route == null) return;

    _browser.pickColor(
      color: route.color,
      rect: event.rect,
      onChanged: (color) => _workspace.on(event: WorkspaceEvent.routeColorChanged(color)),
    );
  }

  void _cameraChangedEvent(RouteEditCameraChangedEvent event) {
    final city = state.value.city;
    if (city == null) return;

    _cameras.remember(city.id, event.center, event.zoom);
  }

  void _workspaceChanged(WorkspaceState workspace) => state(RouteEditState.of(workspace));

  /// endregion Private Functions
}
