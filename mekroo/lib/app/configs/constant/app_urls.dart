abstract class AppUrls {
  static const String baseUrl = 'https://api.mekroo.com/v1/';

  /// Auth endpoints
  static const String refresh = 'auth/refresh';

  /// Answer the API from the in-app mock server (MockBackendInterceptor).
  // TODO(backend): set to false once the real API serves these endpoints.
  static const bool useMockBackend = true;

  /// Microbus lines and places of a governorate (`AppGovernorateEnum.name`).
  static String governorateLines(String governorate) => 'governorates/$governorate/lines';
  static String governoratePlaces(String governorate) => 'governorates/$governorate/places';

  /// Route between two points: walking and microbus legs.
  static const String routePlan = 'routes/plan';

  /// Map tiles (CARTO Voyager style, OpenStreetMap data).
  // TODO(map): switch to a paid or self-hosted tile provider before release, the CARTO free tier is rate limited.
  static const String mapTiles = 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png';
  static const List<String> mapTilesSubdomains = ['a', 'b', 'c', 'd'];

  /// Sent as the tiles User-Agent, must match the application id.
  static const String mapUserAgentPackage = 'com.example.mekroo';
}
