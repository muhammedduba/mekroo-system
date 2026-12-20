import 'package:equatable/equatable.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_state.dart';
import 'package:mekroo_admin/app/features/network/data/models/city_model.dart';

/// What the cities table shows, read from the workspace (unsaved edits included).
class CitiesState extends Equatable {
  /// In network order.
  final List<CityModel> cities;

  /// Routes per city id (`data.routes.filter(r => r.cityId === c.id).length`).
  final Map<String, int> routeCounts;

  const CitiesState({required this.cities, required this.routeCounts});

  factory CitiesState.defaultObj() => const CitiesState(cities: [], routeCounts: {});

  /// The table as the workspace stands.
  factory CitiesState.of(WorkspaceState workspace) {
    final counts = <String, int>{};
    for (final route in workspace.data.routes) {
      counts[route.cityId] = (counts[route.cityId] ?? 0) + 1;
    }
    return CitiesState(cities: workspace.data.cities, routeCounts: counts);
  }

  int routeCountOf(String cityId) => routeCounts[cityId] ?? 0;

  @override
  List<Object?> get props => [cities, routeCounts];
}
