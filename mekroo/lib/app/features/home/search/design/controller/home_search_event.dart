import 'package:mekroo/app/configs/enums/direction_field_enum.dart';
import 'package:mekroo/app/configs/enums/search_mode_enum.dart';
import 'package:mekroo/app/features/home/data/models/place_model.dart';

sealed class HomeSearchEvent {
  const HomeSearchEvent();

  factory HomeSearchEvent.started({
    required SearchModeEnum mode,
    String? query,
    PlaceModel? origin,
    PlaceModel? destination,
    DirectionFieldEnum? focusField,
  }) =>
      HomeSearchStartedEvent(
        mode: mode,
        query: query,
        origin: origin,
        destination: destination,
        focusField: focusField,
      );

  factory HomeSearchEvent.fieldFocused(DirectionFieldEnum field) => HomeSearchFieldFocusedEvent(field);

  factory HomeSearchEvent.queryChanged(String text) => HomeSearchQueryChangedEvent(text);

  factory HomeSearchEvent.querySubmitted() => const HomeSearchQuerySubmittedEvent();

  factory HomeSearchEvent.queryCleared(DirectionFieldEnum? field) => HomeSearchQueryClearedEvent(field);

  factory HomeSearchEvent.placeSelected(PlaceModel place) => HomeSearchPlaceSelectedEvent(place);

  factory HomeSearchEvent.currentLocationPressed() => const HomeSearchCurrentLocationPressedEvent();

  factory HomeSearchEvent.chooseOnMapPressed() => const HomeSearchChooseOnMapPressedEvent();

  factory HomeSearchEvent.mapPointConfirmed() => const HomeSearchMapPointConfirmedEvent();

  factory HomeSearchEvent.swapPressed() => const HomeSearchSwapPressedEvent();

  factory HomeSearchEvent.backPressed() => const HomeSearchBackPressedEvent();
}

/// The page opened with its route arguments.
final class HomeSearchStartedEvent extends HomeSearchEvent {
  final SearchModeEnum mode;
  final String? query;
  final PlaceModel? origin;
  final PlaceModel? destination;
  final DirectionFieldEnum? focusField;

  const HomeSearchStartedEvent({
    required this.mode,
    this.query,
    this.origin,
    this.destination,
    this.focusField,
  });
}

final class HomeSearchFieldFocusedEvent extends HomeSearchEvent {
  final DirectionFieldEnum field;
  const HomeSearchFieldFocusedEvent(this.field);
}

final class HomeSearchQueryChangedEvent extends HomeSearchEvent {
  final String text;
  const HomeSearchQueryChangedEvent(this.text);
}

final class HomeSearchQuerySubmittedEvent extends HomeSearchEvent {
  const HomeSearchQuerySubmittedEvent();
}

/// Clear button of a field, [field] is null for the single search field.
final class HomeSearchQueryClearedEvent extends HomeSearchEvent {
  final DirectionFieldEnum? field;
  const HomeSearchQueryClearedEvent(this.field);
}

final class HomeSearchPlaceSelectedEvent extends HomeSearchEvent {
  final PlaceModel place;
  const HomeSearchPlaceSelectedEvent(this.place);
}

final class HomeSearchCurrentLocationPressedEvent extends HomeSearchEvent {
  const HomeSearchCurrentLocationPressedEvent();
}

final class HomeSearchChooseOnMapPressedEvent extends HomeSearchEvent {
  const HomeSearchChooseOnMapPressedEvent();
}

/// The point under the picker pin was confirmed.
final class HomeSearchMapPointConfirmedEvent extends HomeSearchEvent {
  const HomeSearchMapPointConfirmedEvent();
}

final class HomeSearchSwapPressedEvent extends HomeSearchEvent {
  const HomeSearchSwapPressedEvent();
}

final class HomeSearchBackPressedEvent extends HomeSearchEvent {
  const HomeSearchBackPressedEvent();
}
