import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_state.dart';
import 'package:mekroo_admin/app/features/dashboard/data/models/network_stats_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_model.dart';

import 'dashboard_event.dart';
import 'dashboard_state.dart';

/// "الرئيسية" screen: the stat cards and `NetworkCharts`, computed from the workspace network.
class DashboardController extends GetxController {
  //region Constructors
  DashboardController(this._workspace);

  //endregion Constructors

  //region State
  final state = DashboardState.defaultObj().obs;

  //endregion State

  final WorkspaceController _workspace;

  Worker? _workspaceWorker;

  /// The network the stats were last computed from.
  NetworkModel? _data;

  /// *** region Lifecycle *** ///
  @override
  void onInit() {
    super.onInit();
    // Before the first build, so the screen never shows other numbers
    on(event: DashboardEvent.started());
  }

  @override
  void onClose() {
    _workspaceWorker?.dispose();
    super.onClose();
  }

  /// *** endregion Lifecycle *** ///

  /// *** region Public Functions *** ///
  void on({required DashboardEvent event}) {
    switch (event) {
      case DashboardStartedEvent():
        _startedEvent(event);
      case DashboardRoutesPressedEvent():
        _routesPressedEvent(event);
    }
  }

  /// *** endregion Public Functions *** ///

  /// region Private Functions
  /// function to compute the stats now and again whenever the network changes (loaded, edited or saved)
  void _startedEvent(DashboardStartedEvent event) {
    if (_workspaceWorker != null) return;

    _workspaceWorker = ever(_workspace.state, _workspaceChanged);
    _workspaceChanged(_workspace.state.value);
  }

  /// function to open the routes screen, like choosing it in the sidebar
  void _routesPressedEvent(DashboardRoutesPressedEvent event) {
    _workspace.on(event: WorkspaceEvent.tabSelected(WorkspaceTabEnum.routes));
  }

  void _workspaceChanged(WorkspaceState workspace) {
    // Every data change replaces the immutable network, so other changes (toast, saving, tab) are skipped
    if (identical(workspace.data, _data)) return;

    _data = workspace.data;
    state(state.value.copyWith(stats: NetworkStatsModel.fromNetwork(workspace.data)));
  }

  /// endregion Private Functions
}
