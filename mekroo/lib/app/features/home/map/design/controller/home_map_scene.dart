import 'package:mekroo/app/configs/enums/app_map_marker_style_enum.dart';
import 'package:mekroo/app/configs/layouts/map/app_map_scene.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';

import 'home_map_route_style.dart';
import 'home_map_state.dart';

/// What the home map draws for a state: the user and the searched place while
/// exploring, the route with its stations while showing directions.
abstract class HomeMapScene {
  static AppMapScene of(HomeMapState state) => state.isDirections ? _directions(state) : _explore(state);

  static AppMapScene _explore(HomeMapState state) {
    final userLocation = state.userLocation;
    final place = state.selectedPlace;

    return AppMapScene(
      markers: [
        if (userLocation != null)
          AppMapMarker(point: userLocation, style: AppMapMarkerStyleEnum.userLocation, color: AppColors.mapBlue),
        if (place != null) AppMapMarker(point: place.point, style: AppMapMarkerStyleEnum.pin, color: AppColors.mapPinRed),
      ],
    );
  }

  static AppMapScene _directions(HomeMapState state) {
    final query = state.directionQuery;
    final plan = state.routePlan;
    if (query == null || plan == null) return AppMapScene.empty;

    final origin = query.origin;

    return AppMapScene(
      lines: [
        for (final leg in plan.legs)
          AppMapLine(points: leg.points, color: HomeMapRouteStyle.legColor(leg), isDotted: leg.isWalk),
      ],
      markers: [
        // Boarding station of every line
        for (final leg in plan.legs)
          if (!leg.isWalk && leg.points.isNotEmpty)
            AppMapMarker(
              point: leg.points.first,
              style: AppMapMarkerStyleEnum.station,
              color: HomeMapRouteStyle.legColor(leg),
            ),
        AppMapMarker(
          point: origin.point,
          style: origin.isCurrentLocation ? AppMapMarkerStyleEnum.userLocation : AppMapMarkerStyleEnum.origin,
          color: origin.isCurrentLocation ? AppColors.mapBlue : AppColors.primary,
        ),
        AppMapMarker(
          point: query.destination.point,
          style: AppMapMarkerStyleEnum.pin,
          color: AppColors.mapPinRed,
        ),
      ],
    );
  }
}
