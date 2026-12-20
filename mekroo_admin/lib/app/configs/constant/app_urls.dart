abstract class AppUrls {
  /// API origin: `--dart-define=API_BASE_URL=https://admin.example.com`, or the page origin when empty
  /// (same-origin, like the original `fetch('/api/network')`).
  static const String _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_apiBaseUrl.isNotEmpty) return _apiBaseUrl;
    // Outside a browser page (tests on the VM) there is no http origin to resolve against.
    return Uri.base.isScheme('http') || Uri.base.isScheme('https') ? Uri.base.origin : _localOrigin;
  }

  static const String _localOrigin = 'http://localhost';

  /// Answer `/api/network` from the in-app mock server (`MockServerInterceptor`), on by default until the
  /// real server is deployed: `--dart-define=MOCK_SERVER=false` sends the requests to [baseUrl].
  // TODO(backend): default to false once /api/network is deployed.
  static const bool useMockServer = bool.fromEnvironment('MOCK_SERVER', defaultValue: true);

  /// Network snapshot endpoint: GET loads `{data, revision}`, PUT saves `{data, revision}`.
  static const String network = '/api/network';

  /// Sign-in link of the error banner (page.tsx).
  static const String signIn = '/signin-with-chatgpt?return_to=/';

  /// "عرض تصميم التطبيق" link of the sidebar tip (page.tsx).
  static const String appDesign = 'https://www.figma.com/design/LSbCIDAo0Q4w7dFb6x82zT/Mekroo';

  // TODO(backend): the public OpenStreetMap tile server (as in the original) has a usage policy; switch to a
  //  provider or own tile server for production traffic.
  /// OpenStreetMap tiles and attribution (MapCanvas).
  static const String mapTiles = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String mapAttribution = 'https://www.openstreetmap.org/copyright';
}
