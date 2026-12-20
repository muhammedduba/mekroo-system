import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';
import 'package:mekroo_admin/app/configs/utils/app_number_parser.dart';
import 'package:mekroo_admin/app/core/services/download/app_file_download_service.dart';
import 'package:mekroo_admin/app/core/services/messages/app_messages_service.dart';
import 'package:mekroo_admin/app/features/network/data/models/city_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_point_model.dart';
import 'package:mekroo_admin/app/features/network/data/repository/network_repository.dart';
import 'package:uuid/uuid.dart';

import 'workspace_event.dart';
import 'workspace_state.dart';

/// App-wide port of `Home()` (page.tsx): the network loaded once, edited in memory and saved as a
/// whole with its revision, plus the screen selection. Every screen reads [state] and sends events.
class WorkspaceController extends GetxController {
  //region Constructors
  WorkspaceController(this._repository, this._messages, this._download, {String Function()? newId})
    : _newId = newId ?? const Uuid().v4;

  //endregion Constructors

  //region State
  final state = WorkspaceState.defaultObj().obs;

  //endregion State

  final NetworkRepository _repository;
  final AppMessagesService _messages;
  final AppFileDownloadService _download;
  final String Function() _newId;

  bool _hasStarted = false;
  Timer? _toastTimer;

  /// Incremented by every data change, to know whether edits happened while a save was running.
  int _dataVersion = 0;

  /// *** region Lifecycle *** ///
  @override
  void onReady() {
    super.onReady();
    on(event: WorkspaceEvent.started());
  }

  @override
  void onClose() {
    _toastTimer?.cancel();
    super.onClose();
  }

  /// *** endregion Lifecycle *** ///

  /// *** region Public Functions *** ///
  void on({required WorkspaceEvent event}) {
    switch (event) {
      // Load, save & export
      case WorkspaceStartedEvent():
        _startedEvent(event);
      case WorkspaceSaveRequestedEvent():
        _saveRequestedEvent(event);
      case WorkspaceExportRequestedEvent():
        _exportRequestedEvent(event);

      // Navigation & selection
      case WorkspaceTabSelectedEvent():
        _tabSelectedEvent(event);
      case WorkspaceEditOpenedEvent():
        _editOpenedEvent(event);
      case WorkspaceBackToRoutesEvent():
        _backToRoutesEvent(event);
      case WorkspaceCityChangedEvent():
        _cityChangedEvent(event);
      case WorkspaceSearchChangedEvent():
        _searchChangedEvent(event);
      case WorkspaceRouteSelectedEvent():
        _routeSelectedEvent(event);
      case WorkspaceAddModeToggledEvent():
        _addModeToggledEvent(event);
      case WorkspaceToastShownEvent():
        _toast(event.message);

      // Route
      case WorkspaceRouteCreatedEvent():
        _routeCreatedEvent(event);
      case WorkspaceRouteNameChangedEvent():
        _updateLine((line) => line.copyWith(name: event.name));
      case WorkspaceRouteCodeChangedEvent():
        _updateLine((line) => line.copyWith(code: event.code));
      case WorkspaceRouteColorChangedEvent():
        _updateLine((line) => line.copyWith(color: event.color));
      case WorkspaceRouteSpeedChangedEvent():
        _updateLine(
          (line) => line.copyWith(
            speed: AppNumberParser.clamp(event.speed, min: AppConstants.speedMin, max: AppConstants.speedMax),
          ),
        );
      case WorkspaceRouteStatusChangedEvent():
        _routeStatusChangedEvent(event);
      case WorkspaceRouteDeleteRequestedEvent():
        _routeDeleteRequestedEvent(event);

      // Points
      case WorkspacePointAddedEvent():
        _pointAddedEvent(event);
      case WorkspacePointMovedEvent():
        _updatePoint(event.pointId, (point) => point.copyWith(lat: event.lat, lng: event.lng));
      case WorkspacePointRenamedEvent():
        _updatePoint(event.pointId, (point) => point.copyWith(name: event.name));
      case WorkspacePointDeletedEvent():
        _pointDeletedEvent(event);
      case WorkspacePointsReorderedEvent():
        _pointsReorderedEvent(event);
      case WorkspacePointLatChangedEvent():
        _updatePoint(
          event.pointId,
          (point) => point.copyWith(
            lat: AppNumberParser.clamp(event.lat, min: AppConstants.latMin, max: AppConstants.latMax),
          ),
        );
      case WorkspacePointLngChangedEvent():
        _updatePoint(
          event.pointId,
          (point) => point.copyWith(
            lng: AppNumberParser.clamp(event.lng, min: AppConstants.lngMin, max: AppConstants.lngMax),
          ),
        );
      case WorkspacePointStopChangedEvent():
        _updatePoint(
          event.pointId,
          (point) => point.copyWith(
            stop: AppNumberParser.clamp(event.stop, min: AppConstants.stopMin, max: AppConstants.stopMax),
          ),
        );

      // Cities & settings
      case WorkspaceCityCreatedEvent():
        _cityCreatedEvent(event);
      case WorkspaceCityRenamedEvent():
        _updateCity(event.cityId, (city) => city.copyWith(name: event.name));
      case WorkspaceCityLatChangedEvent():
        _updateCity(
          event.cityId,
          (city) => city.copyWith(
            lat: AppNumberParser.clamp(event.lat, min: AppConstants.latMin, max: AppConstants.latMax),
          ),
        );
      case WorkspaceCityLngChangedEvent():
        _updateCity(
          event.cityId,
          (city) => city.copyWith(
            lng: AppNumberParser.clamp(event.lng, min: AppConstants.lngMin, max: AppConstants.lngMax),
          ),
        );
      case WorkspaceCityRoutesViewedEvent():
        _cityRoutesViewedEvent(event);
      case WorkspaceCityDeleteRequestedEvent():
        _cityDeleteRequestedEvent(event);
      case WorkspaceTransferChangedEvent():
        // Not clamped, like the original settings field (the server rejects out-of-range values).
        _mutate((data) => data.copyWith(transfer: event.transfer));
    }
  }

  /// *** endregion Public Functions *** ///

  /// region Private Functions

  //region Load, save & export
  /// function to load the network once: a saved network replaces the demo and selects its first city & route
  Future<void> _startedEvent(WorkspaceStartedEvent event) async {
    if (_hasStarted) return;
    _hasStarted = true;

    final result = await _repository.getNetwork();
    result.fold(
      (failure) =>
          state(state.value.copyWith(error: failure.message.isEmpty ? AppStrings.loadFailed.tr : failure.message)),
      (snapshot) {
        final data = snapshot.data;
        var next = state.value.copyWith(revision: snapshot.revision, loaded: true);
        if (data != null) {
          next = next.copyWith(
            data: data,
            cityId: () => data.cities.isEmpty ? null : data.cities.first.id,
            selectedRouteId: () => data.routes.isEmpty ? null : data.routes.first.id,
          );
        }
        state(next);
      },
    );
  }

  /// function to save the whole network with its revision
  Future<void> _saveRequestedEvent(WorkspaceSaveRequestedEvent event) async {
    if (!state.value.canSave) return;

    final versionAtStart = _dataVersion;
    state(state.value.copyWith(saving: true, error: AppConstants.emptyText));

    final result = await _repository.saveNetwork(state.value.data, state.value.revision);
    result.fold((failure) => state(state.value.copyWith(error: failure.message, saving: false)), (revision) {
      // Edits made while the request ran were not sent: keep them unsaved (clarified deviation).
      state(state.value.copyWith(revision: revision, dirty: _dataVersion != versionAtStart, saving: false));
      _toast(AppStrings.savedSuccessfully.tr);
    });
  }

  /// function to download the network as the original `mekroo-network.json`
  void _exportRequestedEvent(WorkspaceExportRequestedEvent event) {
    final text = const JsonEncoder.withIndent(AppConstants.jsonIndent).convert(state.value.data.toExportJson());
    _download.downloadText(fileName: AppConstants.exportFileName, text: text, mimeType: AppConstants.jsonMimeType);
  }

  //endregion Load, save & export

  //region Navigation & selection
  void _tabSelectedEvent(WorkspaceTabSelectedEvent event) {
    state(state.value.copyWith(tab: event.tab));
  }

  void _editOpenedEvent(WorkspaceEditOpenedEvent event) {
    state(state.value.copyWith(tab: WorkspaceTabEnum.edit, isAdding: false));
  }

  void _backToRoutesEvent(WorkspaceBackToRoutesEvent event) {
    state(state.value.copyWith(tab: WorkspaceTabEnum.routes, isAdding: false));
  }

  /// function to switch the toolbar city: its first route becomes the selection
  void _cityChangedEvent(WorkspaceCityChangedEvent event) {
    state(
      state.value.copyWith(
        cityId: () => event.cityId,
        selectedRouteId: () => _firstRouteIdOf(event.cityId),
        isAdding: false,
      ),
    );
  }

  void _searchChangedEvent(WorkspaceSearchChangedEvent event) {
    state(state.value.copyWith(search: event.text));
  }

  void _routeSelectedEvent(WorkspaceRouteSelectedEvent event) {
    state(state.value.copyWith(selectedRouteId: () => event.routeId, isAdding: false));
  }

  void _addModeToggledEvent(WorkspaceAddModeToggledEvent event) {
    state(state.value.copyWith(isAdding: !state.value.isAdding));
  }

  /// function to show a toast for 4 s; the same message while it is shown changes nothing
  void _toast(String message) {
    if (message == state.value.toast && message.isNotEmpty) return;

    state(state.value.copyWith(toast: message));
    _messages.toast(message);
    _toastTimer?.cancel();
    _toastTimer = Timer(
      const Duration(milliseconds: AppConstants.toastDuration),
      () => state(state.value.copyWith(toast: AppConstants.emptyText)),
    );
  }

  //endregion Navigation & selection

  //region Route
  /// function to add a route to the current city and open it in the editor with add mode on
  void _routeCreatedEvent(WorkspaceRouteCreatedEvent event) {
    final name = event.name.trim();
    final city = state.value.currentCity;
    if (name.isEmpty || city == null) return;

    final route = RouteLineModel(
      id: _newId(),
      cityId: city.id,
      name: name,
      code: event.code.trim(),
      color: AppConstants.defaultRouteColor,
      status: RouteStatusEnum.draft,
      speed: AppConstants.defaultRouteSpeed,
      nodes: const [],
    );
    _mutate((data) => data.copyWith(routes: [...data.routes, route]));
    state(
      state.value.copyWith(
        selectedRouteId: () => route.id,
        search: AppConstants.emptyText,
        isAdding: true,
        tab: WorkspaceTabEnum.edit,
      ),
    );
  }

  /// function to change the status; activating needs at least two points
  void _routeStatusChangedEvent(WorkspaceRouteStatusChangedEvent event) {
    final line = state.value.currentRoute;
    if (line == null) return;

    if (event.status.isActive && line.nodes.length < AppConstants.minActivePoints) {
      _toast(AppStrings.activationNeedsPoints.tr);
      return;
    }
    _updateLine((route) => route.copyWith(status: event.status));
  }

  /// function to delete the current route after confirmation
  Future<void> _routeDeleteRequestedEvent(WorkspaceRouteDeleteRequestedEvent event) async {
    final line = state.value.currentRoute;
    if (line == null) return;
    if (!await _messages.confirm(AppStrings.confirmDeleteRoute.tr)) return;

    _mutate(
      (data) => data.copyWith(
        routes: [
          for (final route in data.routes)
            if (route.id != line.id) route,
        ],
      ),
    );
    state(state.value.copyWith(selectedRouteId: () => null));
  }

  //endregion Route

  //region Points
  /// function to append a point at the clicked position ("نقطة n", stop 0.5)
  void _pointAddedEvent(WorkspacePointAddedEvent event) {
    final line = state.value.currentRoute;
    if (line == null) return;

    final point = RoutePointModel(
      id: _newId(),
      name: AppStrings.newPointName.trParams({'n': '${line.nodes.length + 1}'}),
      lat: event.lat,
      lng: event.lng,
      stop: AppConstants.defaultPointStop,
    );
    _updateLine((route) => route.copyWith(nodes: [...line.nodes, point]));
  }

  /// function to delete a point; a route left under two points goes back to draft
  void _pointDeletedEvent(WorkspacePointDeletedEvent event) {
    final line = state.value.currentRoute;
    if (line == null) return;

    _updateLine(
      (route) => route.copyWith(
        nodes: [
          for (final node in line.nodes)
            if (node.id != event.pointId) node,
        ],
        status: line.nodes.length <= AppConstants.minActivePoints ? RouteStatusEnum.draft : line.status,
      ),
    );
  }

  /// function to swap a point with its neighbour; "move up" (+1) goes towards the destination
  void _pointsReorderedEvent(WorkspacePointsReorderedEvent event) {
    final line = state.value.currentRoute;
    final target = event.index + event.step;
    if (line == null || event.index < 0 || event.index >= line.nodes.length) return;
    if (target < 0 || target >= line.nodes.length) return;

    final nodes = [...line.nodes];
    final moved = nodes[event.index];
    nodes[event.index] = nodes[target];
    nodes[target] = moved;
    _updateLine((route) => route.copyWith(nodes: nodes));
  }

  //endregion Points

  //region Cities
  /// function to add a city and make it the current one
  void _cityCreatedEvent(WorkspaceCityCreatedEvent event) {
    final name = event.name.trim();
    if (name.isEmpty) return;

    final city = CityModel(id: _newId(), name: name, lat: event.lat, lng: event.lng);
    _mutate((data) => data.copyWith(cities: [...data.cities, city]));
    state(state.value.copyWith(cityId: () => city.id));
  }

  /// function to open the routes screen on a city with its first route selected
  void _cityRoutesViewedEvent(WorkspaceCityRoutesViewedEvent event) {
    state(
      state.value.copyWith(
        cityId: () => event.cityId,
        selectedRouteId: () => _firstRouteIdOf(event.cityId),
        tab: WorkspaceTabEnum.routes,
      ),
    );
  }

  /// function to delete a city: refused while it has routes or when it is the last one, then confirmed
  Future<void> _cityDeleteRequestedEvent(WorkspaceCityDeleteRequestedEvent event) async {
    final data = state.value.data;
    if (data.routes.any((route) => route.cityId == event.cityId)) {
      _toast(AppStrings.deleteCityHasRoutes.tr);
      return;
    }
    if (data.cities.length == 1) {
      _toast(AppStrings.deleteCityLast.tr);
      return;
    }
    if (!await _messages.confirm(AppStrings.confirmDeleteCity.tr)) return;

    _mutate(
      (data) => data.copyWith(
        cities: [
          for (final city in data.cities)
            if (city.id != event.cityId) city,
        ],
      ),
    );
  }

  //endregion Cities

  //region Mutations
  /// `mutate(fn)`: every data change marks the workspace dirty.
  void _mutate(NetworkModel Function(NetworkModel data) change) {
    _dataVersion++;
    state(state.value.copyWith(data: change(state.value.data), dirty: true));
  }

  /// `update(patch)` on the current route. Like the original it marks dirty even when no route is current.
  void _updateLine(RouteLineModel Function(RouteLineModel route) patch) {
    final lineId = state.value.currentRoute?.id;
    _mutate(
      (data) => data.copyWith(routes: [for (final route in data.routes) route.id == lineId ? patch(route) : route]),
    );
  }

  /// Point edits happen in the editor, only while a route is current.
  void _updatePoint(String pointId, RoutePointModel Function(RoutePointModel point) patch) {
    final line = state.value.currentRoute;
    if (line == null) return;

    _updateLine(
      (route) => route.copyWith(nodes: [for (final node in line.nodes) node.id == pointId ? patch(node) : node]),
    );
  }

  void _updateCity(String cityId, CityModel Function(CityModel city) patch) {
    _mutate((data) => data.copyWith(cities: [for (final city in data.cities) city.id == cityId ? patch(city) : city]));
  }

  String? _firstRouteIdOf(String cityId) {
    for (final route in state.value.data.routes) {
      if (route.cityId == cityId) return route.id;
    }
    return null;
  }

  //endregion Mutations

  /// endregion Private Functions
}
