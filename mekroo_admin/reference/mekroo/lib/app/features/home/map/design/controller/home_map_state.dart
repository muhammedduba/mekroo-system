import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo/app/configs/enums/app_governorate_enum.dart';
import 'package:mekroo/app/configs/enums/home_map_mode_enum.dart';
import 'package:mekroo/app/configs/enums/state_app_enum.dart';
import 'package:mekroo/app/features/home/data/models/direction_query_model.dart';
import 'package:mekroo/app/features/home/data/models/place_model.dart';
import 'package:mekroo/app/features/home/data/models/route_plan_model.dart';

class HomeMapState extends Equatable {
  /// Governorate chosen on the welcome screen, the map opens on it.
  final AppGovernorateEnum governorate;
  final HomeMapModeEnum mode;

  /// Place picked from the search bar, marked with a pin.
  final PlaceModel? selectedPlace;

  final LatLng? userLocation;
  final bool isLocating;

  /// Directions mode: the query, its route and the route loading status.
  final DirectionQueryModel? directionQuery;
  final RoutePlanModel? routePlan;
  final StateAppEnum routeStatus;

  const HomeMapState({
    required this.governorate,
    required this.mode,
    required this.isLocating,
    required this.routeStatus,
    this.selectedPlace,
    this.userLocation,
    this.directionQuery,
    this.routePlan,
  });

  factory HomeMapState.defaultObj() {
    return const HomeMapState(
      governorate: AppGovernorateEnum.aleppo,
      mode: HomeMapModeEnum.explore,
      isLocating: false,
      routeStatus: StateAppEnum.initial,
    );
  }

  bool get isDirections => mode == HomeMapModeEnum.directions;

  /// Nullable fields take a getter so they can also be reset to null.
  HomeMapState copyWith({
    AppGovernorateEnum? governorate,
    HomeMapModeEnum? mode,
    ValueGetter<PlaceModel?>? selectedPlace,
    ValueGetter<LatLng?>? userLocation,
    bool? isLocating,
    ValueGetter<DirectionQueryModel?>? directionQuery,
    ValueGetter<RoutePlanModel?>? routePlan,
    StateAppEnum? routeStatus,
  }) {
    return HomeMapState(
      governorate: governorate ?? this.governorate,
      mode: mode ?? this.mode,
      selectedPlace: selectedPlace != null ? selectedPlace() : this.selectedPlace,
      userLocation: userLocation != null ? userLocation() : this.userLocation,
      isLocating: isLocating ?? this.isLocating,
      directionQuery: directionQuery != null ? directionQuery() : this.directionQuery,
      routePlan: routePlan != null ? routePlan() : this.routePlan,
      routeStatus: routeStatus ?? this.routeStatus,
    );
  }

  @override
  List<Object?> get props => [
        governorate,
        mode,
        selectedPlace,
        userLocation,
        isLocating,
        directionQuery,
        routePlan,
        routeStatus,
      ];
}
