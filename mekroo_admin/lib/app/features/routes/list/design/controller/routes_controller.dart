import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_state.dart';
import 'package:mekroo_admin/app/core/services/map/app_map_camera_service.dart';

import 'routes_event.dart';
import 'routes_state.dart';

/// "المسارات" screen (`tab === 'routes'`): the toolbar, the route list, the map area and the summary.
///
/// Every rule lives in the [WorkspaceController]: this controller reads it and forwards the actions.
class RoutesController extends GetxController {
  //region Constructors
  RoutesController(this._workspace, this._cameras);

  //endregion Constructors

  //region State
  final state = RoutesState.defaultObj().obs;

  //endregion State

  final WorkspaceController _workspace;
  final AppMapCameraService _cameras;

  Worker? _workspaceWorker;

  /// *** region Lifecycle *** ///
  @override
  void onInit() {
    super.onInit();
    // Before the first build, so the screen never shows another city
    on(event: RoutesEvent.started());
  }

  @override
  void onClose() {
    _workspaceWorker?.dispose();
    super.onClose();
  }

  /// *** endregion Lifecycle *** ///

  /// *** region Public Functions *** ///
  void on({required RoutesEvent event}) {
    switch (event) {
      case RoutesStartedEvent():
        _startedEvent(event);
      case RoutesCityChangedEvent():
        _workspace.on(event: WorkspaceEvent.cityChanged(event.cityId));
      case RoutesSearchChangedEvent():
        _workspace.on(event: WorkspaceEvent.searchChanged(event.text));
      case RoutesRouteSelectedEvent():
        _workspace.on(event: WorkspaceEvent.routeSelected(event.routeId));
      case RoutesRouteCreatedEvent():
        _workspace.on(
          event: WorkspaceEvent.routeCreated(name: event.name, code: event.code),
        );
      case RoutesEditPressedEvent():
        _workspace.on(event: WorkspaceEvent.editOpened());
      case RoutesCameraChangedEvent():
        _cameraChangedEvent(event);
    }
  }

  /// The map view to start from for the current city (kept from the editor), if any.
  ({LatLng center, double zoom})? get keptCamera {
    final city = state.value.city;
    return city == null ? null : _cameras.cameraOf(city.id);
  }

  /// *** endregion Public Functions *** ///

  /// region Private Functions
  /// function to follow the workspace: city, routes, search and selection
  void _startedEvent(RoutesStartedEvent event) {
    if (_workspaceWorker != null) return;

    _workspaceWorker = ever(_workspace.state, _workspaceChanged);
    _workspaceChanged(_workspace.state.value);
  }

  void _cameraChangedEvent(RoutesCameraChangedEvent event) {
    final city = state.value.city;
    if (city == null) return;

    _cameras.remember(city.id, event.center, event.zoom);
  }

  void _workspaceChanged(WorkspaceState workspace) => state(RoutesState.of(workspace));

  /// endregion Private Functions
}
