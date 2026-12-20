import 'package:get/get.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_state.dart';

import 'cities_event.dart';
import 'cities_state.dart';

/// "المدن" screen (`tab === 'cities'`): the table of cities and the "إضافة مدينة" modal.
///
/// Every rule lives in the [WorkspaceController]: this controller reads it and forwards the edits.
class CitiesController extends GetxController {
  //region Constructors
  CitiesController(this._workspace);

  //endregion Constructors

  //region State
  final state = CitiesState.defaultObj().obs;

  //endregion State

  final WorkspaceController _workspace;

  Worker? _workspaceWorker;

  /// *** region Lifecycle *** ///
  @override
  void onInit() {
    super.onInit();
    // Before the first build, so the table never shows an empty network
    on(event: CitiesEvent.started());
  }

  @override
  void onClose() {
    _workspaceWorker?.dispose();
    super.onClose();
  }

  /// *** endregion Lifecycle *** ///

  /// *** region Public Functions *** ///
  void on({required CitiesEvent event}) {
    switch (event) {
      // Screen
      case CitiesStartedEvent():
        _startedEvent(event);

      // Cities
      case CitiesCityCreatedEvent():
        _workspace.on(
          event: WorkspaceEvent.cityCreated(name: event.name, lat: event.lat, lng: event.lng),
        );
      case CitiesCityRenamedEvent():
        _workspace.on(
          event: WorkspaceEvent.cityRenamed(cityId: event.cityId, name: event.name),
        );
      case CitiesCityLatChangedEvent():
        _workspace.on(
          event: WorkspaceEvent.cityLatChanged(cityId: event.cityId, lat: event.lat),
        );
      case CitiesCityLngChangedEvent():
        _workspace.on(
          event: WorkspaceEvent.cityLngChanged(cityId: event.cityId, lng: event.lng),
        );
      case CitiesRoutesViewedEvent():
        _workspace.on(event: WorkspaceEvent.cityRoutesViewed(event.cityId));
      case CitiesDeletePressedEvent():
        _workspace.on(event: WorkspaceEvent.cityDeleteRequested(event.cityId));
    }
  }

  /// *** endregion Public Functions *** ///

  /// region Private Functions
  /// function to follow the workspace: the cities and their route counts
  void _startedEvent(CitiesStartedEvent event) {
    if (_workspaceWorker != null) return;

    _workspaceWorker = ever(_workspace.state, _workspaceChanged);
    _workspaceChanged(_workspace.state.value);
  }

  void _workspaceChanged(WorkspaceState workspace) => state(CitiesState.of(workspace));

  /// endregion Private Functions
}
