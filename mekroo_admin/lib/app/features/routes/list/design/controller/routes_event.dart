import 'package:latlong2/latlong.dart';

sealed class RoutesEvent {
  factory RoutesEvent.started() = RoutesStartedEvent;
  factory RoutesEvent.cityChanged(String cityId) = RoutesCityChangedEvent;
  factory RoutesEvent.searchChanged(String text) = RoutesSearchChangedEvent;
  factory RoutesEvent.routeSelected(String routeId) = RoutesRouteSelectedEvent;
  factory RoutesEvent.routeCreated({required String name, required String code}) = RoutesRouteCreatedEvent;
  factory RoutesEvent.editPressed() = RoutesEditPressedEvent;
  factory RoutesEvent.cameraChanged({required LatLng center, required double zoom}) = RoutesCameraChangedEvent;
}

class RoutesStartedEvent implements RoutesEvent {
  RoutesStartedEvent();
}

/// The toolbar city select.
class RoutesCityChangedEvent implements RoutesEvent {
  final String cityId;

  RoutesCityChangedEvent(this.cityId);
}

class RoutesSearchChangedEvent implements RoutesEvent {
  final String text;

  RoutesSearchChangedEvent(this.text);
}

/// A route card.
class RoutesRouteSelectedEvent implements RoutesEvent {
  final String routeId;

  RoutesRouteSelectedEvent(this.routeId);
}

/// The new-route modal was submitted.
class RoutesRouteCreatedEvent implements RoutesEvent {
  final String name;
  final String code;

  RoutesRouteCreatedEvent({required this.name, required this.code});
}

/// "تعديل المسار"
class RoutesEditPressedEvent implements RoutesEvent {
  RoutesEditPressedEvent();
}

/// The route map moved (kept for the editor).
class RoutesCameraChangedEvent implements RoutesEvent {
  final LatLng center;
  final double zoom;

  RoutesCameraChangedEvent({required this.center, required this.zoom});
}
