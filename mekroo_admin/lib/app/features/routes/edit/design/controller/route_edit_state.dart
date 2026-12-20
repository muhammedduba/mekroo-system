import 'package:equatable/equatable.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_state.dart';
import 'package:mekroo_admin/app/features/network/data/models/city_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';

/// What the editor shows, read from the workspace (unsaved edits included).
class RouteEditState extends Equatable {
  /// The current city (`cities.find(c => c.id === cityId) || cities[0]`).
  final CityModel? city;

  /// The selected route of the city.
  final RouteLineModel? route;

  /// Map clicks add points.
  final bool isAdding;

  /// The error banner is the last thing above the toolbar (no sample banner after it).
  final bool isAfterErrorBanner;

  const RouteEditState({
    required this.city,
    required this.route,
    required this.isAdding,
    required this.isAfterErrorBanner,
  });

  factory RouteEditState.defaultObj() {
    return const RouteEditState(city: null, route: null, isAdding: false, isAfterErrorBanner: false);
  }

  /// The editor as the workspace stands.
  factory RouteEditState.of(WorkspaceState workspace) {
    return RouteEditState(
      city: workspace.currentCity,
      route: workspace.currentRoute,
      isAdding: workspace.isAdding,
      isAfterErrorBanner: workspace.hasError && !workspace.isSample,
    );
  }

  @override
  List<Object?> get props => [city, route, isAdding, isAfterErrorBanner];
}
