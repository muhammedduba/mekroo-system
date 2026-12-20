import 'package:equatable/equatable.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_state.dart';
import 'package:mekroo_admin/app/features/network/data/models/city_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';

/// What the routes screen shows, read from the workspace (unsaved edits included).
class RoutesState extends Equatable {
  /// The toolbar city (`cities.find(c => c.id === cityId) || cities[0]`).
  final CityModel? city;
  final List<CityModel> cities;

  /// The city routes matching the search, in data order.
  final List<RouteLineModel> routes;

  /// The selected route of the city, even when the search hides it.
  final RouteLineModel? route;
  final String search;

  /// The error banner is the last thing above the toolbar (no sample banner after it).
  final bool isAfterErrorBanner;

  const RoutesState({
    required this.city,
    required this.cities,
    required this.routes,
    required this.route,
    required this.search,
    required this.isAfterErrorBanner,
  });

  factory RoutesState.defaultObj() {
    return const RoutesState(
      city: null,
      cities: [],
      routes: [],
      route: null,
      search: AppConstants.emptyText,
      isAfterErrorBanner: false,
    );
  }

  /// The screen as the workspace stands.
  factory RoutesState.of(WorkspaceState workspace) {
    return RoutesState(
      city: workspace.currentCity,
      cities: workspace.data.cities,
      routes: workspace.visibleRoutes,
      route: workspace.currentRoute,
      search: workspace.search,
      isAfterErrorBanner: workspace.hasError && !workspace.isSample,
    );
  }

  @override
  List<Object?> get props => [city, cities, routes, route, search, isAfterErrorBanner];
}
