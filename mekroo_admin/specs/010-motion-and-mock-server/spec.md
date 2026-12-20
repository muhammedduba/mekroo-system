# Feature Specification: Motion and Mock Server

**Feature Branch**: `feature/dashboard-motion-and-mock-server`

**Created**: 2026-12-20

**Input**: "Make the dashboard as smooth as the Claude app on iOS, easy and pleasant transitions, inventive
motion where it fits, without changing the look; add a mock server like the mobile app's."

## Scope

- Every screen looks exactly the same at rest: the golden images of 009 are unchanged and pass.
- Every new motion respects reduced motion (Constitution IV); durations live in `AppConstants`.

## Deviations from the original (recorded per Governance)

| Id | Deviation | Reason |
|---|---|---|
| D1 | Screens fade through with a light blur and a 10px rise (`AppFadeThrough`), not only fade + scale. | The Claude-like "sharpening" entrance asked for. Reduced motion: fade only, as before. |
| D2 | The route map reveals another route: a comet draws the line from the origin, each pin springs in when the comet reaches it, then a light rides the route once (`AppMapReveal`). Editing a route (move, add, delete points) is not revealed again. | Inventive presentation of the points on the map. Reduced motion: shown at once. |
| D3 | Hover: a light in the card's color follows the pointer over the stat cards and route cards, the stat cards lean toward it in 3D (`AppHoverSpotlight`). The sidebar's active background flows from item to item, stretching on the way (`ShellNavGliderView`). | Web-native, out-of-the-ordinary feedback. Nothing is drawn without the pointer or at rest. |
| D4 | Pressed controls spring back a little past their size; dialogs and the toast land with a small overshoot. | iOS feel. No movement with reduced motion, as before. |
| D5 | `/api/network` is answered by an in-app mock server (`MockServerInterceptor`, `AppUrls.useMockServer`), seeded with 14 governorates × 7 lines (`tool/generate_mock_network.py`), saves kept in `localStorage`. | The real server is not deployed yet; the app runs on its real repository and HTTP client. `--dart-define=MOCK_SERVER=false` uses the server. |

## Verification

- `flutter analyze` clean; `flutter test`: the 009 suite and goldens pass, plus
  `test/app/core/api/mock_server_test.dart`, `test/app/configs/layouts/map/app_map_reveal_test.dart` and
  `test/app/polish/motion_flourishes_test.dart`.
- `test/helpers/map_test_host.dart` settles the map (its reveal) before the map tests check it at rest.
