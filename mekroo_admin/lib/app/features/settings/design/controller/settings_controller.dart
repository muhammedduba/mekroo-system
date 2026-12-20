import 'package:get/get.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_state.dart';

import 'settings_event.dart';
import 'settings_state.dart';

/// "إعدادات الرحلات" screen (`tab === 'settings'`): the transfer time and the export.
///
/// Every rule lives in the [WorkspaceController]: this controller reads it and forwards the edits.
class SettingsController extends GetxController {
  //region Constructors
  SettingsController(this._workspace);

  //endregion Constructors

  //region State
  final state = SettingsState.defaultObj().obs;

  //endregion State

  final WorkspaceController _workspace;

  Worker? _workspaceWorker;

  /// *** region Lifecycle *** ///
  @override
  void onInit() {
    super.onInit();
    // Before the first build, so the field never shows a value the network does not hold
    on(event: SettingsEvent.started());
  }

  @override
  void onClose() {
    _workspaceWorker?.dispose();
    super.onClose();
  }

  /// *** endregion Lifecycle *** ///

  /// *** region Public Functions *** ///
  void on({required SettingsEvent event}) {
    switch (event) {
      // Screen
      case SettingsStartedEvent():
        _startedEvent(event);

      // Settings
      case SettingsTransferChangedEvent():
        _workspace.on(event: WorkspaceEvent.transferChanged(event.minutes));
      case SettingsExportPressedEvent():
        _workspace.on(event: WorkspaceEvent.exportRequested());
    }
  }

  /// *** endregion Public Functions *** ///

  /// region Private Functions
  /// function to follow the workspace: the transfer time
  void _startedEvent(SettingsStartedEvent event) {
    if (_workspaceWorker != null) return;

    _workspaceWorker = ever(_workspace.state, _workspaceChanged);
    _workspaceChanged(_workspace.state.value);
  }

  void _workspaceChanged(WorkspaceState workspace) => state(SettingsState.of(workspace));

  /// endregion Private Functions
}
