import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/enums/direction_field_enum.dart';
import 'package:mekroo/app/configs/enums/search_mode_enum.dart';
import 'package:mekroo/app/configs/enums/state_app_enum.dart';
import 'package:mekroo/app/features/home/data/models/place_model.dart';

class HomeSearchState extends Equatable {
  final SearchModeEnum mode;

  /// Text typed in the active field, the lists show results while it is not empty.
  final String query;
  final List<PlaceModel> recentPlaces;
  final List<PlaceModel> results;

  /// Status of [results].
  final StateAppEnum status;

  /// Direction mode: chosen places and the field being edited.
  final PlaceModel? origin;
  final PlaceModel? destination;
  final DirectionFieldEnum activeField;

  final bool isPickingOnMap;
  final bool isLocating;

  const HomeSearchState({
    required this.mode,
    required this.query,
    required this.recentPlaces,
    required this.results,
    required this.status,
    required this.activeField,
    required this.isPickingOnMap,
    required this.isLocating,
    this.origin,
    this.destination,
  });

  factory HomeSearchState.defaultObj() {
    return const HomeSearchState(
      mode: SearchModeEnum.place,
      query: AppConstants.emptyText,
      recentPlaces: [],
      results: [],
      status: StateAppEnum.initial,
      activeField: DirectionFieldEnum.origin,
      isPickingOnMap: false,
      isLocating: false,
    );
  }

  bool get isDirection => mode == SearchModeEnum.direction;

  bool get hasQuery => query.trim().isNotEmpty;

  PlaceModel? placeOf(DirectionFieldEnum field) => field == DirectionFieldEnum.origin ? origin : destination;

  /// Nullable fields take a getter so they can also be reset to null.
  HomeSearchState copyWith({
    SearchModeEnum? mode,
    String? query,
    List<PlaceModel>? recentPlaces,
    List<PlaceModel>? results,
    StateAppEnum? status,
    ValueGetter<PlaceModel?>? origin,
    ValueGetter<PlaceModel?>? destination,
    DirectionFieldEnum? activeField,
    bool? isPickingOnMap,
    bool? isLocating,
  }) {
    return HomeSearchState(
      mode: mode ?? this.mode,
      query: query ?? this.query,
      recentPlaces: recentPlaces ?? this.recentPlaces,
      results: results ?? this.results,
      status: status ?? this.status,
      origin: origin != null ? origin() : this.origin,
      destination: destination != null ? destination() : this.destination,
      activeField: activeField ?? this.activeField,
      isPickingOnMap: isPickingOnMap ?? this.isPickingOnMap,
      isLocating: isLocating ?? this.isLocating,
    );
  }

  @override
  List<Object?> get props => [
        mode,
        query,
        recentPlaces,
        results,
        status,
        origin,
        destination,
        activeField,
        isPickingOnMap,
        isLocating,
      ];
}
