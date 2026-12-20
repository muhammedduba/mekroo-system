/// Looks of the markers drawn on the map.
enum AppMapMarkerStyleEnum {
  /// Blue dot with a halo.
  userLocation,

  /// White ring where a route starts (when it is not the user location).
  origin,

  /// Round badge where a microbus line is boarded, in the line color.
  station,

  /// Pin standing on a place: destination or searched place.
  pin,
}
