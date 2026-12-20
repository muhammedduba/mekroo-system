abstract class AppUrls {
  static const String baseUrl = 'https://api.mekroo.com/v1/';

  /// Auth endpoints
  static const String refresh = 'auth/refresh';

  /// Map tiles (CARTO Voyager style, OpenStreetMap data).
  // TODO(map): switch to a paid or self-hosted tile provider before release, the CARTO free tier is rate limited.
  static const String mapTiles = 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png';
  static const List<String> mapTilesSubdomains = ['a', 'b', 'c', 'd'];

  /// Sent as the tiles User-Agent, must match the application id.
  static const String mapUserAgentPackage = 'com.example.mekroo';
}
