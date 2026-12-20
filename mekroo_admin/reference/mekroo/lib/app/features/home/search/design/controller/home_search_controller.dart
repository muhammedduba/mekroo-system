import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_map_region.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/enums/app_governorate_enum.dart';
import 'package:mekroo/app/configs/enums/direction_field_enum.dart';
import 'package:mekroo/app/configs/enums/state_app_enum.dart';
import 'package:mekroo/app/configs/layouts/map/app_map_controller.dart';
import 'package:mekroo/app/configs/storage/app_preference_storage.dart';
import 'package:mekroo/app/configs/utils/toasts/messages_toasts.dart';
import 'package:mekroo/app/core/services/location/app_location_service.dart';
import 'package:mekroo/app/features/home/data/models/direction_query_model.dart';
import 'package:mekroo/app/features/home/data/models/place_model.dart';
import 'package:mekroo/app/features/home/data/repository/home_repository.dart';

import 'home_search_event.dart';
import 'home_search_state.dart';

/// Search screen: pops a [PlaceModel] in place mode, a [DirectionQueryModel] in direction mode.
class HomeSearchController extends GetxController {
  //region Constructors
  HomeSearchController(this._router, this._repository, this._locationService);

  final StackRouter _router;
  final HomeRepository _repository;
  final AppLocationService _locationService;

  //endregion Constructors

  //region State
  final state = HomeSearchState.defaultObj().obs;

  //endregion State

  //region Fields & Map
  final TextEditingController searchTextController = TextEditingController();
  final TextEditingController originTextController = TextEditingController();
  final TextEditingController destinationTextController = TextEditingController();

  final FocusNode searchFocusNode = FocusNode();
  final FocusNode originFocusNode = FocusNode();
  final FocusNode destinationFocusNode = FocusNode();

  /// Map of the "choose on map" picker.
  final AppMapController pickerMap = AppMapController();

  TextEditingController textControllerOf(DirectionFieldEnum field) {
    return field == DirectionFieldEnum.origin ? originTextController : destinationTextController;
  }

  FocusNode focusNodeOf(DirectionFieldEnum field) {
    return field == DirectionFieldEnum.origin ? originFocusNode : destinationFocusNode;
  }

  /// The picker opens on the place being edited, then the other one, then the city.
  LatLng get pickerInitialCenter {
    final current = state.value;
    final place = current.placeOf(current.activeField) ?? current.origin ?? current.destination;
    return place?.point ?? AppGovernorateEnum.fromKey(AppPreferenceStorage.getSelectedCity()).center;
  }

  //endregion Fields & Map

  Timer? _searchDebounce;

  /// *** region Lifecycle *** ///
  @override
  void onInit() {
    super.onInit();
    originFocusNode.addListener(_onOriginFocusChanged);
    destinationFocusNode.addListener(_onDestinationFocusChanged);
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchTextController.dispose();
    originTextController.dispose();
    destinationTextController.dispose();
    searchFocusNode.dispose();
    originFocusNode.dispose();
    destinationFocusNode.dispose();
    pickerMap.dispose();
    super.onClose();
  }

  /// *** endregion Lifecycle *** ///

  /// *** region Public Functions *** ///
  void on({required HomeSearchEvent event}) {
    if (event is HomeSearchStartedEvent) {
      _startedEvent(event);
    } else if (event is HomeSearchFieldFocusedEvent) {
      _fieldFocusedEvent(event);
    } else if (event is HomeSearchQueryChangedEvent) {
      _queryChangedEvent(event);
    } else if (event is HomeSearchQuerySubmittedEvent) {
      _querySubmittedEvent(event);
    } else if (event is HomeSearchQueryClearedEvent) {
      _queryClearedEvent(event);
    } else if (event is HomeSearchPlaceSelectedEvent) {
      _placeSelectedEvent(event);
    } else if (event is HomeSearchCurrentLocationPressedEvent) {
      _currentLocationPressedEvent(event);
    } else if (event is HomeSearchChooseOnMapPressedEvent) {
      _chooseOnMapPressedEvent(event);
    } else if (event is HomeSearchMapPointConfirmedEvent) {
      _mapPointConfirmedEvent(event);
    } else if (event is HomeSearchSwapPressedEvent) {
      _swapPressedEvent(event);
    } else if (event is HomeSearchBackPressedEvent) {
      _backPressedEvent(event);
    }
  }

  /// *** endregion Public Functions *** ///

  /// region Private Functions

  /// Fills the fields from the route arguments, then opens the keyboard on the right one.
  void _startedEvent(HomeSearchStartedEvent event) {
    final focusField = event.focusField ??
        (event.origin == null ? DirectionFieldEnum.origin : DirectionFieldEnum.destination);

    searchTextController.text = event.query ?? AppConstants.emptyText;
    originTextController.text = event.origin?.label ?? AppConstants.emptyText;
    destinationTextController.text = event.destination?.label ?? AppConstants.emptyText;

    state(state.value.copyWith(
      mode: event.mode,
      origin: () => event.origin,
      destination: () => event.destination,
      activeField: focusField,
    ));
    _loadRecentPlaces();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isClosed) return;
      if (state.value.isDirection) {
        _focus(focusField);
      } else {
        _selectAll(searchFocusNode, searchTextController);
      }
    });
  }

  void _fieldFocusedEvent(HomeSearchFieldFocusedEvent event) {
    state(state.value.copyWith(activeField: event.field));

    // A chosen place shows the suggestions again, free text keeps its results.
    final hasPlace = state.value.placeOf(event.field) != null;
    _applyQuery(hasPlace ? AppConstants.emptyText : textControllerOf(event.field).text);
  }

  void _queryChangedEvent(HomeSearchQueryChangedEvent event) {
    final current = state.value;

    // Editing a chosen place turns the field back into free text.
    if (current.isDirection && current.placeOf(current.activeField) != null) {
      _setPlace(current.activeField, null);
    }
    _applyQuery(event.text);
  }

  void _querySubmittedEvent(HomeSearchQuerySubmittedEvent event) {
    final current = state.value;
    if (current.hasQuery && current.results.isNotEmpty) {
      on(event: HomeSearchEvent.placeSelected(current.results.first));
    }
  }

  void _queryClearedEvent(HomeSearchQueryClearedEvent event) {
    final field = event.field;

    if (field == null) {
      searchTextController.clear();
      searchFocusNode.requestFocus();
    } else {
      textControllerOf(field).clear();
      _setPlace(field, null);
      state(state.value.copyWith(activeField: field));
      focusNodeOf(field).requestFocus();
    }
    _applyQuery(AppConstants.emptyText);
  }

  void _placeSelectedEvent(HomeSearchPlaceSelectedEvent event) {
    _repository.saveRecentPlace(event.place);

    if (!state.value.isDirection) {
      _close(event.place);
      return;
    }

    _fill(state.value.activeField, event.place);
    _completeOrContinue();
  }

  /// "Your location" always goes to the starting point.
  Future<void> _currentLocationPressedEvent(HomeSearchCurrentLocationPressedEvent event) async {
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

    _fill(DirectionFieldEnum.origin, PlaceModel.currentLocation(position));
    _completeOrContinue();
  }

  void _chooseOnMapPressedEvent(HomeSearchChooseOnMapPressedEvent event) {
    FocusManager.instance.primaryFocus?.unfocus();
    state(state.value.copyWith(isPickingOnMap: true));
  }

  /// The picker pin marks the map center.
  Future<void> _mapPointConfirmedEvent(HomeSearchMapPointConfirmedEvent event) async {
    final point = await pickerMap.center();
    if (point == null || isClosed) return;

    state(state.value.copyWith(isPickingOnMap: false));
    _fill(state.value.activeField, PlaceModel.pinned(point));
    _completeOrContinue();
  }

  void _swapPressedEvent(HomeSearchSwapPressedEvent event) {
    final current = state.value;
    final originText = originTextController.text;

    originTextController.text = destinationTextController.text;
    destinationTextController.text = originText;
    state(current.copyWith(origin: () => current.destination, destination: () => current.origin));

    // Both places known (editing an existing route): search again right away.
    final query = _readyQuery;
    if (query != null) _close(query);
  }

  void _backPressedEvent(HomeSearchBackPressedEvent event) {
    if (state.value.isPickingOnMap) {
      state(state.value.copyWith(isPickingOnMap: false));
      return;
    }
    _close(null);
  }

  Future<void> _loadRecentPlaces() async {
    final result = await _repository.getRecentPlaces();
    if (isClosed) return;

    result.fold((_) {}, (places) => state(state.value.copyWith(recentPlaces: places)));
  }

  /// Shows the suggestions for [text], searching once the typing pauses.
  void _applyQuery(String text) {
    _searchDebounce?.cancel();
    state(state.value.copyWith(query: text));

    if (text.trim().isEmpty) {
      state(state.value.copyWith(results: const [], status: StateAppEnum.initial));
      return;
    }
    _searchDebounce = Timer(
      const Duration(milliseconds: AppConstants.searchDebounceDuration),
      () => _search(text),
    );
  }

  Future<void> _search(String text) async {
    state(state.value.copyWith(status: StateAppEnum.loading));

    final result = await _repository.searchPlaces(text);
    // Closed, or a newer query is already on its way.
    if (isClosed || text != state.value.query) return;

    result.fold(
      (_) => state(state.value.copyWith(results: const [], status: StateAppEnum.failure)),
      (places) => state(state.value.copyWith(
        results: places,
        status: places.isEmpty ? StateAppEnum.empty : StateAppEnum.loaded,
      )),
    );
  }

  /// Puts [place] in [field]; the suggestions come back when it is the active field.
  void _fill(DirectionFieldEnum field, PlaceModel place) {
    textControllerOf(field).text = place.label;
    _setPlace(field, place);
    if (field == state.value.activeField) _applyQuery(AppConstants.emptyText);
  }

  void _setPlace(DirectionFieldEnum field, PlaceModel? place) {
    state(field == DirectionFieldEnum.origin
        ? state.value.copyWith(origin: () => place)
        : state.value.copyWith(destination: () => place));
  }

  DirectionQueryModel? get _readyQuery {
    final origin = state.value.origin;
    final destination = state.value.destination;
    if (origin == null || destination == null) return null;
    return DirectionQueryModel(origin: origin, destination: destination);
  }

  /// Returns the query once both places are set, otherwise moves to the empty field.
  void _completeOrContinue() {
    final query = _readyQuery;
    if (query != null) {
      _close(query);
      return;
    }
    _focus(state.value.origin == null ? DirectionFieldEnum.origin : DirectionFieldEnum.destination);
  }

  void _focus(DirectionFieldEnum field) => _selectAll(focusNodeOf(field), textControllerOf(field));

  /// Focuses a field with its text selected, so typing replaces it.
  void _selectAll(FocusNode node, TextEditingController controller) {
    node.requestFocus();
    controller.selection = TextSelection(baseOffset: 0, extentOffset: controller.text.length);
  }

  void _close(Object? result) {
    FocusManager.instance.primaryFocus?.unfocus();
    _router.maybePop(result);
  }

  void _onOriginFocusChanged() {
    if (originFocusNode.hasFocus) on(event: HomeSearchEvent.fieldFocused(DirectionFieldEnum.origin));
  }

  void _onDestinationFocusChanged() {
    if (destinationFocusNode.hasFocus) on(event: HomeSearchEvent.fieldFocused(DirectionFieldEnum.destination));
  }

  /// endregion Private Functions
}
