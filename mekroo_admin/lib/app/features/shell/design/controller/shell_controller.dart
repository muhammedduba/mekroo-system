import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_urls.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_state.dart';
import 'package:mekroo_admin/app/core/services/browser/app_browser_service.dart';

import 'shell_event.dart';
import 'shell_state.dart';
import 'shell_tabs_observer.dart';

/// The frame around every screen (sidebar, header, page heading, banners, footer).
///
/// Keeps the workspace screen and the address in sync both ways, and the leave-page warning in
/// sync with unsaved edits. Every other rule stays in the [WorkspaceController].
class ShellController extends GetxController {
  //region Constructors
  ShellController(this._router, this._workspace, this._browser);

  //endregion Constructors

  //region State
  final state = ShellState.defaultObj().obs;

  //endregion State

  final StackRouter _router;
  final WorkspaceController _workspace;
  final AppBrowserService _browser;

  /// Main area scroll: header, page heading, banners, screen and footer move together.
  final scrollController = ScrollController();

  /// Reports the screen shown by the tabs router.
  late final tabsObserver = ShellTabsObserver(onTabChanged: (tab) => on(event: ShellEvent.routeChanged(tab)));

  Worker? _workspaceWorker;
  bool _isLeaveWarning = false;

  /// The workspace the views read (data, tab, save state, error, toast).
  Rx<WorkspaceState> get workspace => _workspace.state;

  /// *** region Lifecycle *** ///
  @override
  void onReady() {
    super.onReady();
    on(event: ShellEvent.started());
  }

  @override
  void onClose() {
    _workspaceWorker?.dispose();
    scrollController.dispose();
    super.onClose();
  }

  /// *** endregion Lifecycle *** ///

  /// *** region Public Functions *** ///
  void on({required ShellEvent event}) {
    switch (event) {
      case ShellStartedEvent():
        _startedEvent(event);
      case ShellRouteChangedEvent():
        _routeChangedEvent(event);
      case ShellNavItemPressedEvent():
        _navItemPressedEvent(event);
      case ShellBrandPressedEvent():
        _brandPressedEvent(event);
      case ShellExportPressedEvent():
        _workspace.on(event: WorkspaceEvent.exportRequested());
      case ShellSavePressedEvent():
        _workspace.on(event: WorkspaceEvent.saveRequested());
      case ShellAppDesignPressedEvent():
        _browser.openInNewTab(AppUrls.appDesign);
      case ShellSignInPressedEvent():
        _browser.openInWindow(AppUrls.signIn);
    }
  }

  /// *** endregion Public Functions *** ///

  /// region Private Functions
  /// function to follow the workspace: its screen goes to the address, its unsaved edits to the leave warning
  void _startedEvent(ShellStartedEvent event) {
    if (_workspaceWorker != null) return;

    _workspaceWorker = ever(_workspace.state, _workspaceChanged);
    _workspaceChanged(_workspace.state.value);
  }

  /// function to apply a screen shown by the router, like choosing it in the sidebar
  void _routeChangedEvent(ShellRouteChangedEvent event) {
    state(state.value.copyWith(routedTab: () => event.tab));
    if (_workspace.state.value.tab == event.tab) return;

    _workspace.on(event: WorkspaceEvent.tabSelected(event.tab));
  }

  /// function to open a screen from the sidebar (`onClick={() => T(id)}`)
  void _navItemPressedEvent(ShellNavItemPressedEvent event) {
    if (_workspace.state.value.tab == event.tab) return;

    _workspace.on(event: WorkspaceEvent.tabSelected(event.tab));
  }

  void _brandPressedEvent(ShellBrandPressedEvent event) {
    if (!scrollController.hasClients) return;

    if (event.duration == Duration.zero) {
      scrollController.jumpTo(0);
    } else {
      scrollController.animateTo(0, duration: event.duration, curve: Curves.easeOutCubic);
    }
  }

  void _workspaceChanged(WorkspaceState workspace) {
    // A screen chosen in the app (sidebar, screen buttons) becomes the address and a history entry
    final routedTab = state.value.routedTab;
    if (routedTab != null && workspace.tab != routedTab) {
      _router.navigatePath(workspace.tab.path);
    }

    if (workspace.dirty != _isLeaveWarning) {
      _isLeaveWarning = workspace.dirty;
      _browser.leaveWarning = workspace.dirty;
    }
  }

  /// endregion Private Functions
}
