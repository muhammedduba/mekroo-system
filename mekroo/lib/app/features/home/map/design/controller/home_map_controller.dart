import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_map_region.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/enums/app_governorate_enum.dart';
import 'package:mekroo/app/configs/enums/home_map_mode_enum.dart';
import 'package:mekroo/app/configs/enums/search_mode_enum.dart';
import 'package:mekroo/app/configs/enums/state_app_enum.dart';
import 'package:mekroo/app/configs/layouts/map/app_map_controller.dart';
import 'package:mekroo/app/configs/storage/app_preference_storage.dart';
import 'package:mekroo/app/configs/utils/toasts/messages_toasts.dart';
import 'package:mekroo/app/core/services/location/app_location_service.dart';
import 'package:mekroo/app/features/home/data/models/direction_query_model.dart';
import 'package:mekroo/app/features/home/data/models/place_model.dart';
import 'package:mekroo/app/features/home/data/repository/home_repository.dart';
import 'package:mekroo/app/routes/app_pages.gr.dart';

import 'home_map_event.dart';
import 'home_map_scene.dart';
import 'home_map_state.dart';

class HomeMapController extends GetxController with GetSingleTickerProviderStateMixin {
  //region Constructors
  HomeMapController(this._router, this._repository, this._locationService);

  final StackRouter _router;
  final HomeRepository _repository;
  final AppLocationService _locationService;

  //endregion Constructors

  //region State
  final state = HomeMapState.defaultObj().obs;

  //endregion State

  //region Map & Animations
  /// Camera and drawings of the map, redrawn from the state by [_sceneWorker].
  final AppMapController map = AppMapController();

  /// Route details sheet: 0 = collapsed, 1 = expanded. It also drives the timeline morph.
  late final AnimationController routeSheetAnimation = AnimationController(vsync: this);

  Worker? _sceneWorker;

  //endregion Map & Animations

  /// *** region Lifecycle *** ///
  @override
  void onInit() {
    super.onInit();
    final governorate = AppGovernorateEnum.fromKey(AppPreferenceStorage.getSelectedCity());
    state(state.value.copyWith(governorate: governorate));

    _sceneWorker = ever(state, (current) => map.show(HomeMapScene.of(current)));
  }

  @override
  void onClose() {
    _sceneWorker?.dispose();
    routeSheetAnimation.dispose();
    map.dispose();
    super.onClose();
  }

  /// *** endregion Lifecycle *** ///

  /// *** region Public Functions *** ///
  void on({required HomeMapEvent event}) {
    if (event is HomeMapSearchPressedEvent) {
      _searchPressedEvent(event);
    } else if (event is HomeMapSearchClearedEvent) {
      _searchClearedEvent(event);
    } else if (event is HomeMapDetailsPressedEvent) {
      _detailsPressedEvent(event);
    } else if (event is HomeMapMyLocationPressedEvent) {
      _myLocationPressedEvent(event);
    } else if (event is HomeMapDirectionsPressedEvent) {
      _directionsPressedEvent(event);
    } else if (event is HomeMapDirectionsEditPressedEvent) {
      _directionsEditPressedEvent(event);
    } else if (event is HomeMapDirectionsSwapPressedEvent) {
      _directionsSwapPressedEvent(event);
    } else if (event is HomeMapDirectionsClosedEvent) {
      _directionsClosedEvent(event);
    } else if (event is HomeMapRouteLegPressedEvent) {
      _routeLegPressedEvent(event);
    } else if (event is HomeMapBackPressedEvent) {
      _backPressedEvent(event);
    }
  }

  /// *** endregion Public Functions *** ///

  /// region Private Functions
  Future<void> _searchPressedEvent(HomeMapSearchPressedEvent event) async {
    final place = await _router.push<PlaceModel>(
      HomeSearchRoute(mode: SearchModeEnum.place, query: state.value.selectedPlace?.label),
    );
    if (place == null || isClosed) return;

    state(state.value.copyWith(selectedPlace: () => place));
    _flyTo(place.point);
  }

  void _searchClearedEvent(HomeMapSearchClearedEvent event) {
    state(state.value.copyWith(selectedPlace: () => null));
  }

  void _detailsPressedEvent(HomeMapDetailsPressedEvent event) {
    _router.push(const InfoDetailsRoute());
  }

  Future<void> _myLocationPressedEvent(HomeMapMyLocationPressedEvent event) async {
    if (state.value.isLocating) return;

    state(state.value.copyWith(isLocating: true));
    final result = await _locationService.getCurrentLocation();
    if (isClosed) return;
    state(state.value.copyWith(isLocating: false));

    final position = result.position;
    if (position == null) {
      showErrorToast(result.status.messageKey.tr);
      return;
    }
    if (!AppMapRegion.contains(position)) {
      showErrorToast(AppStrings.locationOutsideSupportedArea.tr);
      return;
    }

    state(state.value.copyWith(userLocation: () => position));
    _flyTo(position);
  }

  /// Known location and searched place go straight to the route (like Google Maps),
  /// otherwise the direction search fills what is missing.
  Future<void> _directionsPressedEvent(HomeMapDirectionsPressedEvent event) async {
    final userLocation = state.value.userLocation;
    final origin = userLocation == null ? null : PlaceModel.currentLocation(userLocation);
    final destination = state.value.selectedPlace;

    if (origin != null && destination != null) {
      await _showDirections(DirectionQueryModel(origin: origin, destination: destination));
      return;
    }

    final query = await _router.push<DirectionQueryModel>(
      HomeSearchRoute(mode: SearchModeEnum.direction, origin: origin, destination: destination),
    );
    if (query != null && !isClosed) await _showDirections(query);
  }

  Future<void> _directionsEditPressedEvent(HomeMapDirectionsEditPressedEvent event) async {
    final current = state.value.directionQuery;
    if (current == null) return;

    final query = await _router.push<DirectionQueryModel>(
      HomeSearchRoute(
        mode: SearchModeEnum.direction,
        origin: current.origin,
        destination: current.destination,
        focusField: event.field,
      ),
    );
    if (query != null && !isClosed) await _showDirections(query);
  }

  void _directionsSwapPressedEvent(HomeMapDirectionsSwapPressedEvent event) {
    final current = state.value.directionQuery;
    if (current != null) _showDirections(current.swapped());
  }

  void _directionsClosedEvent(HomeMapDirectionsClosedEvent event) {
    routeSheetAnimation.value = 0;
    state(state.value.copyWith(
      mode: HomeMapModeEnum.explore,
      directionQuery: () => null,
      routePlan: () => null,
      routeStatus: StateAppEnum.initial,
    ));
  }

  /// Folds the details and shows the tapped leg on the map.
  void _routeLegPressedEvent(HomeMapRouteLegPressedEvent event) {
    final legs = state.value.routePlan?.legs ?? const [];
    if (event.index < 0 || event.index >= legs.length) return;

    _foldRouteSheet();
    _fitOnMap(legs[event.index].points);
  }

  /// Like Google Maps: back folds the details first, then leaves the directions.
  void _backPressedEvent(HomeMapBackPressedEvent event) {
    if (!state.value.isDirections) return;

    if (routeSheetAnimation.value > 0) {
      _foldRouteSheet();
    } else {
      on(event: HomeMapEvent.directionsClosed());
    }
  }

  /// While a new route loads the previous one stays on screen, its sheet folded.
  Future<void> _showDirections(DirectionQueryModel query) async {
    if (state.value.isDirections) {
      _foldRouteSheet();
    } else {
      routeSheetAnimation.value = 0;
    }

    state(state.value.copyWith(
      mode: HomeMapModeEnum.directions,
      directionQuery: () => query,
      routeStatus: StateAppEnum.loading,
    ));

    final result = await _repository.getRoutePlan(query);
    // Closed, or the directions changed meanwhile.
    if (isClosed || state.value.directionQuery != query) return;

    result.fold(
      (failure) {
        state(state.value.copyWith(routeStatus: StateAppEnum.failure));
        showErrorToast(failure.message);
      },
      (plan) {
        state(state.value.copyWith(routePlan: () => plan, routeStatus: StateAppEnum.success));
        _fitOnMap(plan.allPoints);
      },
    );
  }

  void _foldRouteSheet() {
    routeSheetAnimation.animateTo(
      0,
      duration: const Duration(milliseconds: AppConstants.duration350),
      curve: Curves.easeOutCubic,
    );
  }

  void _flyTo(LatLng point) {
    map.flyTo(point, zoom: math.max(map.zoom ?? 0, AppConstants.mapFocusZoom));
  }

  /// Shows [points] between the directions header and the folded sheet.
  void _fitOnMap(List<LatLng> points) {
    map.fitPoints(
      points,
      maxZoom: AppConstants.mapRouteMaxZoom,
      padding: EdgeInsets.fromLTRB(
        AppDimensions.mapRouteFitSide.w,
        AppDimensions.mapRouteFitTop.h,
        AppDimensions.mapRouteFitSide.w,
        AppDimensions.mapRouteFitBottom.h,
      ),
    );
  }

  /// endregion Private Functions
}
