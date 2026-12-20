sealed class CitiesEvent {
  //region Screen
  factory CitiesEvent.started() = CitiesStartedEvent;

  //endregion Screen

  //region Cities
  factory CitiesEvent.cityCreated({required String name, required double lat, required double lng}) =
      CitiesCityCreatedEvent;
  factory CitiesEvent.cityRenamed({required String cityId, required String name}) = CitiesCityRenamedEvent;
  factory CitiesEvent.cityLatChanged({required String cityId, required double lat}) = CitiesCityLatChangedEvent;
  factory CitiesEvent.cityLngChanged({required String cityId, required double lng}) = CitiesCityLngChangedEvent;
  factory CitiesEvent.routesViewed(String cityId) = CitiesRoutesViewedEvent;
  factory CitiesEvent.deletePressed(String cityId) = CitiesDeletePressedEvent;

  //endregion Cities
}

//region Screen
class CitiesStartedEvent implements CitiesEvent {
  CitiesStartedEvent();
}

//endregion Screen

//region Cities
/// "إنشاء المدينة" in the modal.
class CitiesCityCreatedEvent implements CitiesEvent {
  final String name;
  final double lat;
  final double lng;

  CitiesCityCreatedEvent({required this.name, required this.lat, required this.lng});
}

class CitiesCityRenamedEvent implements CitiesEvent {
  final String cityId;
  final String name;

  CitiesCityRenamedEvent({required this.cityId, required this.name});
}

class CitiesCityLatChangedEvent implements CitiesEvent {
  final String cityId;
  final double lat;

  CitiesCityLatChangedEvent({required this.cityId, required this.lat});
}

class CitiesCityLngChangedEvent implements CitiesEvent {
  final String cityId;
  final double lng;

  CitiesCityLngChangedEvent({required this.cityId, required this.lng});
}

/// "عرض المسارات"
class CitiesRoutesViewedEvent implements CitiesEvent {
  final String cityId;

  CitiesRoutesViewedEvent(this.cityId);
}

/// "حذف المدينة"
class CitiesDeletePressedEvent implements CitiesEvent {
  final String cityId;

  CitiesDeletePressedEvent(this.cityId);
}

//endregion Cities
