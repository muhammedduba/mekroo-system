import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/enums/save_state_enum.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';
import 'package:mekroo_admin/app/features/network/data/models/city_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_demo_data.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';

/// The `Home()` state of page.tsx: the network being edited and the screen selection.
class WorkspaceState extends Equatable {
  /// Initial selection of the original (`useState('aleppo')`, `useState('a1')`).
  static const String _initialCityId = 'aleppo';
  static const String _initialRouteId = 'a1';

  /// The network as edited in memory, unsaved edits included.
  final NetworkModel data;

  /// Revision of the last load or successful save (0 = nothing saved yet).
  final int revision;
  final bool loaded;

  /// Last load or save error (empty when there is none).
  final String error;

  /// Unsaved edits.
  final bool dirty;
  final bool saving;
  final WorkspaceTabEnum tab;
  final String? cityId;
  final String? selectedRouteId;
  final String search;

  /// The map adds a point on click.
  final bool isAdding;

  /// Map re-centering counter (constant in the original).
  final int focus;
  final String toast;

  const WorkspaceState({
    required this.data,
    required this.revision,
    required this.loaded,
    required this.error,
    required this.dirty,
    required this.saving,
    required this.tab,
    required this.cityId,
    required this.selectedRouteId,
    required this.search,
    required this.isAdding,
    required this.focus,
    required this.toast,
  });

  factory WorkspaceState.defaultObj() {
    return WorkspaceState(
      data: NetworkDemoData.network,
      revision: 0,
      loaded: false,
      error: AppConstants.emptyText,
      dirty: false,
      saving: false,
      tab: WorkspaceTabEnum.dashboard,
      cityId: _initialCityId,
      selectedRouteId: _initialRouteId,
      search: AppConstants.emptyText,
      isAdding: false,
      focus: 0,
      toast: AppConstants.emptyText,
    );
  }

  /// `data.cities.find(c => c.id === cityId) || data.cities[0]`
  CityModel? get currentCity {
    for (final city in data.cities) {
      if (city.id == cityId) return city;
    }
    return data.cities.isEmpty ? null : data.cities.first;
  }

  /// `data.routes.find(r => r.id === selected && r.cityId === city?.id)`
  RouteLineModel? get currentRoute {
    final city = currentCity;
    for (final route in data.routes) {
      if (route.id == selectedRouteId && route.cityId == city?.id) return route;
    }
    return null;
  }

  /// `data.routes.filter(r => r.cityId === city?.id && (r.name + ' ' + r.code).includes(search))`
  List<RouteLineModel> get visibleRoutes {
    final city = currentCity;
    return [
      for (final route in data.routes)
        if (route.cityId == city?.id && '${route.name} ${route.code}'.contains(search)) route,
    ];
  }

  /// Save button: `disabled={!loaded || saving}`
  bool get canSave => loaded && !saving;

  /// Nothing saved yet: "نسخة أولية" and the sample banner.
  bool get isSample => revision == 0;

  bool get hasError => error.isNotEmpty;

  /// Header pill: `dirty ? 'تغييرات غير محفوظة' : revision ? 'كل التغييرات محفوظة' : 'نسخة أولية'`
  SaveStateEnum get saveState {
    if (dirty) return SaveStateEnum.unsaved;
    return isSample ? SaveStateEnum.initial : SaveStateEnum.saved;
  }

  /// Nullable fields take a getter so they can also be reset to null.
  WorkspaceState copyWith({
    NetworkModel? data,
    int? revision,
    bool? loaded,
    String? error,
    bool? dirty,
    bool? saving,
    WorkspaceTabEnum? tab,
    ValueGetter<String?>? cityId,
    ValueGetter<String?>? selectedRouteId,
    String? search,
    bool? isAdding,
    int? focus,
    String? toast,
  }) {
    return WorkspaceState(
      data: data ?? this.data,
      revision: revision ?? this.revision,
      loaded: loaded ?? this.loaded,
      error: error ?? this.error,
      dirty: dirty ?? this.dirty,
      saving: saving ?? this.saving,
      tab: tab ?? this.tab,
      cityId: cityId != null ? cityId() : this.cityId,
      selectedRouteId: selectedRouteId != null ? selectedRouteId() : this.selectedRouteId,
      search: search ?? this.search,
      isAdding: isAdding ?? this.isAdding,
      focus: focus ?? this.focus,
      toast: toast ?? this.toast,
    );
  }

  @override
  List<Object?> get props => [
    data,
    revision,
    loaded,
    error,
    dirty,
    saving,
    tab,
    cityId,
    selectedRouteId,
    search,
    isAdding,
    focus,
    toast,
  ];
}
