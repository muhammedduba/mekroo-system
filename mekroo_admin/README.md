# Mekroo Admin (Flutter Web)

Flutter Web port of the Mekroo network admin (`reference/web`, a Next.js page). It shows the same
screens with the same rules, in Arabic (RTL):
- the dashboard;
- the routes view and the route editor (OpenStreetMap);
- the cities;
- the trip settings.

It was built phase by phase with Spec Kit; see `PHASES.md` and `specs/`.

**Read first**:
- the project principles in `.specify/memory/constitution.md`;
- the original's data and behaviour in `reference/web/docs/03-DATA-AND-BEHAVIOR.md`.

## Run

```powershell
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # auto_route code
flutter run -d chrome
```

Out of the box, the app runs on the built-in demo data source (see [Data sources](#data-sources)), so no
server is needed.

## Check

```powershell
flutter analyze
flutter test                  # from the repository root: some tests read reference/
flutter test --tags golden    # the golden images only (Windows baselines, see test/goldens)
flutter build web --release
```

The golden baselines are drawn on Windows, so on other systems the golden tests run without comparing
pixels (`test/goldens/flutter_test_config.dart`). After a reviewed, intended visual change, regenerate
them with `flutter test --update-goldens --tags golden`.

## Build and host

```powershell
flutter build web --release                                   # output: build/web
flutter build web --release --base-href /admin/               # when hosted under a sub-path
```

`build/web` is a set of static files: host it on any static server or CDN.
- **Clean addresses**: the app uses addresses without `#` (`/routes`, `/routes/edit`, `/cities`,
  `/settings`). The host must answer unknown paths with `index.html`, as a single-page app fallback.
- **No third-party requests** except the OpenStreetMap tiles. Fonts, CanvasKit and the engine's fallback font
  are all in the build.

## Data sources

The app loads the whole network once, edits it in memory and saves it whole, like the original. One
interface, `NetworkRepository` (`lib/app/features/network/data/repository/`), has two implementations:

| Source | What it does |
|---|---|
| `NetworkApiRepository` (**the app**) | `GET` and `PUT /api/network` through `ApiProvider` (dio), the same contract as the original server (`reference/web/app/api/network/route.ts`). |
| `NetworkFakeRepository` (tests) | An in-memory stand-in with the server's rules, used by the tests. |

### Mock server (default until the API is deployed)

While `AppUrls.useMockServer` is on (the default), `main.dart` adds `MockServerInterceptor` to the
app's dio client: `/api/network` is answered inside the browser by `MockNetworkServer`
(`lib/app/core/api/mock/`), with the same rules as `route.ts` (validation and its Arabic errors, the
revision protocol, 409 on an old revision).

- It starts with `assets/mock/network_seed.json` (revision 1): the 14 governorates and 7 microbus lines
  each, the same lines as the mobile app's mock backend. Station names are real districts and
  landmarks, their positions are laid out around the governorate seat, not their real places.
  Rebuild it with `python3 tool/generate_mock_network.py`.
- Saves are kept in the browser (`localStorage`), so a reload shows them. Clear the site data to start
  from the seed again.
- Answers take 180–420 ms, so loading and saving show like with a server.

## Switch to the real server

1. **Turn the mock server off** at build time (no code change):

   ```powershell
   flutter build web --release --dart-define=MOCK_SERVER=false
   ```

2. **Choose the server address** at build time.
   - **Same origin**: by default, requests go to the page's own origin, like the original
     `fetch('/api/network')`. Serve the app and the API from the same site, and the session cookie is
     sent as is.
   - **Another origin**: pass it at build time. The app is not changed:

     ```powershell
     flutter build web --release --dart-define=API_BASE_URL=https://admin.example.com
     ```

     The server then has to allow CORS from the app's origin, with credentials (or a token scheme of
     your choice), and protect writes against CSRF.
3. **Sign-in**: when loading fails before any data is shown, the error banner shows the original link
   "تسجيل الدخول" to `/signin-with-chatgpt?return_to=/` (`AppUrls.signIn`). Point it to your own
   sign-in page if needed.

## Server contract

The same contract as `reference/web/docs/02-API-INTEGRATION.md`.

| Call | Request | Success |
|---|---|---|
| `GET /api/network` | — | `200 {"revision": n, "data": {"cities": [], "routes": [], "transfer": 3}}`, or `{"revision": 0, "data": null}` when nothing is saved yet (the app then shows the demo data) |
| `PUT /api/network` | `{"revision": n, "data": {…}}`, where `n` is the revision of the last load or save | `200 {"revision": n + 1}` |

**Errors**: the body is expected as `{"error": "رسالة عربية"}`. The app shows that text in the red error
banner and keeps the edits unsaved. When the body has no `error`, it shows the fallback below.

| Answer | What the app shows |
|---|---|
| 200 | Load: the network. Save: the toast "تم حفظ شبكة المسارات بنجاح" and the revision + 1 |
| 400 | The server's message (invalid fields, city link, an active route with fewer than 2 points) |
| 401 | The server's message; on load, also the "تسجيل الدخول" link |
| 403 | The server's message |
| 409 | "تغيرت البيانات في نافذة أخرى. أعد تحميل الصفحة قبل الحفظ." (the server's text, or this one); the edits stay unsaved, and the admin reloads to get the newer network |
| 5xx | The server's message |
| No connection | "تعذر الاتصال بالخادم. تحقق من الاتصال بالإنترنت." |
| Timeout | "انتهت مهلة الاتصال بالخادم، أعد المحاولة" |
| A 200 body that is not the expected JSON | "تعذر تحميل البيانات" |

## Verify the switch

1. **Tests**: `flutter test`. The API source is covered by
   `test/app/features/network/network_api_repository_test.dart`, which uses a fake HTTP adapter: bodies,
   revision and every status.
2. **Manual check** against your server:
   - Open the app: the network loads, and the "نسخة توضيحية" banner shows only when the server has none.
   - Edit something: the header pill turns to unsaved, and leaving the page asks for confirmation.
   - Save: the toast shows, and a reload shows the edit.
   - Open the app in two windows and save in both: the second save gets the 409 message.
   - Sign out: loading shows the error with the "تسجيل الدخول" link.

## Map tiles

The maps use the public OpenStreetMap tile server, as the original does (`AppUrls.mapTiles`). That server
has a usage policy (https://operations.osmfoundation.org/policies/tiles) that does not allow heavy
production use. For real traffic, switch `AppUrls.mapTiles` to a tile provider or your own tile server, and
keep the attribution.

## Project layout

```text
lib/app/
├── configs/      constants, strings (ar_SA), theme, shared layouts, animations, utils
├── core/         ApiProvider, errors, services (browser, download, messages), the workspace controller
├── features/     dashboard, routes (list / edit / shared), cities, settings, shell, network (data)
└── routes/       auto_route pages
test/             unit, widget, flow, semantics and golden tests
specs/            the Spec Kit documents of each phase
reference/        the original (read-only)
```
