import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';

/// Every handler of `Home()` in page.tsx (see specs/002-network-data/contracts/workspace-events.md).
sealed class WorkspaceEvent {
  //region Load, save & export
  factory WorkspaceEvent.started() = WorkspaceStartedEvent;
  factory WorkspaceEvent.saveRequested() = WorkspaceSaveRequestedEvent;
  factory WorkspaceEvent.exportRequested() = WorkspaceExportRequestedEvent;

  //endregion Load, save & export

  //region Navigation & selection
  factory WorkspaceEvent.tabSelected(WorkspaceTabEnum tab) = WorkspaceTabSelectedEvent;
  factory WorkspaceEvent.editOpened() = WorkspaceEditOpenedEvent;
  factory WorkspaceEvent.backToRoutes() = WorkspaceBackToRoutesEvent;
  factory WorkspaceEvent.cityChanged(String cityId) = WorkspaceCityChangedEvent;
  factory WorkspaceEvent.searchChanged(String text) = WorkspaceSearchChangedEvent;
  factory WorkspaceEvent.routeSelected(String routeId) = WorkspaceRouteSelectedEvent;
  factory WorkspaceEvent.addModeToggled() = WorkspaceAddModeToggledEvent;
  factory WorkspaceEvent.toastShown(String message) = WorkspaceToastShownEvent;

  //endregion Navigation & selection

  //region Route
  factory WorkspaceEvent.routeCreated({required String name, required String code}) = WorkspaceRouteCreatedEvent;
  factory WorkspaceEvent.routeNameChanged(String name) = WorkspaceRouteNameChangedEvent;
  factory WorkspaceEvent.routeCodeChanged(String code) = WorkspaceRouteCodeChangedEvent;
  factory WorkspaceEvent.routeColorChanged(String color) = WorkspaceRouteColorChangedEvent;
  factory WorkspaceEvent.routeSpeedChanged(double speed) = WorkspaceRouteSpeedChangedEvent;
  factory WorkspaceEvent.routeStatusChanged(RouteStatusEnum status) = WorkspaceRouteStatusChangedEvent;
  factory WorkspaceEvent.routeDeleteRequested() = WorkspaceRouteDeleteRequestedEvent;

  //endregion Route

  //region Points
  factory WorkspaceEvent.pointAdded({required double lat, required double lng}) = WorkspacePointAddedEvent;
  factory WorkspaceEvent.pointMoved({required String pointId, required double lat, required double lng}) =
      WorkspacePointMovedEvent;
  factory WorkspaceEvent.pointRenamed({required String pointId, required String name}) = WorkspacePointRenamedEvent;
  factory WorkspaceEvent.pointDeleted(String pointId) = WorkspacePointDeletedEvent;
  factory WorkspaceEvent.pointsReordered({required int index, required int step}) = WorkspacePointsReorderedEvent;
  factory WorkspaceEvent.pointLatChanged({required String pointId, required double lat}) =
      WorkspacePointLatChangedEvent;
  factory WorkspaceEvent.pointLngChanged({required String pointId, required double lng}) =
      WorkspacePointLngChangedEvent;
  factory WorkspaceEvent.pointStopChanged({required String pointId, required double stop}) =
      WorkspacePointStopChangedEvent;

  //endregion Points

  //region Cities & settings
  factory WorkspaceEvent.cityCreated({required String name, required double lat, required double lng}) =
      WorkspaceCityCreatedEvent;
  factory WorkspaceEvent.cityRenamed({required String cityId, required String name}) = WorkspaceCityRenamedEvent;
  factory WorkspaceEvent.cityLatChanged({required String cityId, required double lat}) = WorkspaceCityLatChangedEvent;
  factory WorkspaceEvent.cityLngChanged({required String cityId, required double lng}) = WorkspaceCityLngChangedEvent;
  factory WorkspaceEvent.cityRoutesViewed(String cityId) = WorkspaceCityRoutesViewedEvent;
  factory WorkspaceEvent.cityDeleteRequested(String cityId) = WorkspaceCityDeleteRequestedEvent;
  factory WorkspaceEvent.transferChanged(double transfer) = WorkspaceTransferChangedEvent;

  //endregion Cities & settings
}

//region Load, save & export
class WorkspaceStartedEvent implements WorkspaceEvent {
  WorkspaceStartedEvent();
}

class WorkspaceSaveRequestedEvent implements WorkspaceEvent {
  WorkspaceSaveRequestedEvent();
}

class WorkspaceExportRequestedEvent implements WorkspaceEvent {
  WorkspaceExportRequestedEvent();
}

//endregion Load, save & export

//region Navigation & selection
class WorkspaceTabSelectedEvent implements WorkspaceEvent {
  final WorkspaceTabEnum tab;

  WorkspaceTabSelectedEvent(this.tab);
}

class WorkspaceEditOpenedEvent implements WorkspaceEvent {
  WorkspaceEditOpenedEvent();
}

class WorkspaceBackToRoutesEvent implements WorkspaceEvent {
  WorkspaceBackToRoutesEvent();
}

class WorkspaceCityChangedEvent implements WorkspaceEvent {
  final String cityId;

  WorkspaceCityChangedEvent(this.cityId);
}

class WorkspaceSearchChangedEvent implements WorkspaceEvent {
  final String text;

  WorkspaceSearchChangedEvent(this.text);
}

class WorkspaceRouteSelectedEvent implements WorkspaceEvent {
  final String routeId;

  WorkspaceRouteSelectedEvent(this.routeId);
}

class WorkspaceAddModeToggledEvent implements WorkspaceEvent {
  WorkspaceAddModeToggledEvent();
}

class WorkspaceToastShownEvent implements WorkspaceEvent {
  final String message;

  WorkspaceToastShownEvent(this.message);
}

//endregion Navigation & selection

//region Route
class WorkspaceRouteCreatedEvent implements WorkspaceEvent {
  final String name;
  final String code;

  WorkspaceRouteCreatedEvent({required this.name, required this.code});
}

class WorkspaceRouteNameChangedEvent implements WorkspaceEvent {
  final String name;

  WorkspaceRouteNameChangedEvent(this.name);
}

class WorkspaceRouteCodeChangedEvent implements WorkspaceEvent {
  final String code;

  WorkspaceRouteCodeChangedEvent(this.code);
}

class WorkspaceRouteColorChangedEvent implements WorkspaceEvent {
  final String color;

  WorkspaceRouteColorChangedEvent(this.color);
}

class WorkspaceRouteSpeedChangedEvent implements WorkspaceEvent {
  final double speed;

  WorkspaceRouteSpeedChangedEvent(this.speed);
}

class WorkspaceRouteStatusChangedEvent implements WorkspaceEvent {
  final RouteStatusEnum status;

  WorkspaceRouteStatusChangedEvent(this.status);
}

class WorkspaceRouteDeleteRequestedEvent implements WorkspaceEvent {
  WorkspaceRouteDeleteRequestedEvent();
}

//endregion Route

//region Points
class WorkspacePointAddedEvent implements WorkspaceEvent {
  final double lat;
  final double lng;

  WorkspacePointAddedEvent({required this.lat, required this.lng});
}

class WorkspacePointMovedEvent implements WorkspaceEvent {
  final String pointId;
  final double lat;
  final double lng;

  WorkspacePointMovedEvent({required this.pointId, required this.lat, required this.lng});
}

class WorkspacePointRenamedEvent implements WorkspaceEvent {
  final String pointId;
  final String name;

  WorkspacePointRenamedEvent({required this.pointId, required this.name});
}

class WorkspacePointDeletedEvent implements WorkspaceEvent {
  final String pointId;

  WorkspacePointDeletedEvent(this.pointId);
}

class WorkspacePointsReorderedEvent implements WorkspaceEvent {
  /// Index in `nodes` (travel order).
  final int index;

  /// +1 = "move up" (towards the destination), -1 = "move down".
  final int step;

  WorkspacePointsReorderedEvent({required this.index, required this.step});
}

class WorkspacePointLatChangedEvent implements WorkspaceEvent {
  final String pointId;
  final double lat;

  WorkspacePointLatChangedEvent({required this.pointId, required this.lat});
}

class WorkspacePointLngChangedEvent implements WorkspaceEvent {
  final String pointId;
  final double lng;

  WorkspacePointLngChangedEvent({required this.pointId, required this.lng});
}

class WorkspacePointStopChangedEvent implements WorkspaceEvent {
  final String pointId;
  final double stop;

  WorkspacePointStopChangedEvent({required this.pointId, required this.stop});
}

//endregion Points

//region Cities & settings
class WorkspaceCityCreatedEvent implements WorkspaceEvent {
  final String name;
  final double lat;
  final double lng;

  WorkspaceCityCreatedEvent({required this.name, required this.lat, required this.lng});
}

class WorkspaceCityRenamedEvent implements WorkspaceEvent {
  final String cityId;
  final String name;

  WorkspaceCityRenamedEvent({required this.cityId, required this.name});
}

class WorkspaceCityLatChangedEvent implements WorkspaceEvent {
  final String cityId;
  final double lat;

  WorkspaceCityLatChangedEvent({required this.cityId, required this.lat});
}

class WorkspaceCityLngChangedEvent implements WorkspaceEvent {
  final String cityId;
  final double lng;

  WorkspaceCityLngChangedEvent({required this.cityId, required this.lng});
}

class WorkspaceCityRoutesViewedEvent implements WorkspaceEvent {
  final String cityId;

  WorkspaceCityRoutesViewedEvent(this.cityId);
}

class WorkspaceCityDeleteRequestedEvent implements WorkspaceEvent {
  final String cityId;

  WorkspaceCityDeleteRequestedEvent(this.cityId);
}

class WorkspaceTransferChangedEvent implements WorkspaceEvent {
  final double transfer;

  WorkspaceTransferChangedEvent(this.transfer);
}

//endregion Cities & settings
