import 'package:mekroo/app/configs/enums/direction_field_enum.dart';

sealed class HomeMapEvent {
  const HomeMapEvent();

  factory HomeMapEvent.searchPressed() => const HomeMapSearchPressedEvent();

  factory HomeMapEvent.searchCleared() => const HomeMapSearchClearedEvent();

  factory HomeMapEvent.detailsPressed() => const HomeMapDetailsPressedEvent();

  factory HomeMapEvent.myLocationPressed() => const HomeMapMyLocationPressedEvent();

  factory HomeMapEvent.directionsPressed() => const HomeMapDirectionsPressedEvent();

  factory HomeMapEvent.directionsEditPressed(DirectionFieldEnum field) => HomeMapDirectionsEditPressedEvent(field);

  factory HomeMapEvent.directionsSwapPressed() => const HomeMapDirectionsSwapPressedEvent();

  factory HomeMapEvent.directionsClosed() => const HomeMapDirectionsClosedEvent();

  factory HomeMapEvent.routeLegPressed(int index) => HomeMapRouteLegPressedEvent(index);

  factory HomeMapEvent.backPressed() => const HomeMapBackPressedEvent();
}

final class HomeMapSearchPressedEvent extends HomeMapEvent {
  const HomeMapSearchPressedEvent();
}

final class HomeMapSearchClearedEvent extends HomeMapEvent {
  const HomeMapSearchClearedEvent();
}

final class HomeMapDetailsPressedEvent extends HomeMapEvent {
  const HomeMapDetailsPressedEvent();
}

final class HomeMapMyLocationPressedEvent extends HomeMapEvent {
  const HomeMapMyLocationPressedEvent();
}

final class HomeMapDirectionsPressedEvent extends HomeMapEvent {
  const HomeMapDirectionsPressedEvent();
}

/// A field of the directions header was tapped.
final class HomeMapDirectionsEditPressedEvent extends HomeMapEvent {
  final DirectionFieldEnum field;
  const HomeMapDirectionsEditPressedEvent(this.field);
}

final class HomeMapDirectionsSwapPressedEvent extends HomeMapEvent {
  const HomeMapDirectionsSwapPressedEvent();
}

final class HomeMapDirectionsClosedEvent extends HomeMapEvent {
  const HomeMapDirectionsClosedEvent();
}

/// A leg of the expanded route details was tapped: show it on the map.
final class HomeMapRouteLegPressedEvent extends HomeMapEvent {
  final int index;
  const HomeMapRouteLegPressedEvent(this.index);
}

/// System back while the directions are shown.
final class HomeMapBackPressedEvent extends HomeMapEvent {
  const HomeMapBackPressedEvent();
}
