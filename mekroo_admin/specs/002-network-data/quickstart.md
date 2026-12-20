# Quickstart: Network Data & Workspace State

## Run the checks

```powershell
flutter pub get
flutter analyze
flutter test test/app/features/network test/app/core/controller
flutter test
```

## Expected

| # | Check | Expected |
|---|---|---|
| 1 | JSON round-trip test | `network.example.json` → models → JSON gives identical text |
| 2 | Calculation test | A/1 is 8.3 km and 29 min; A/6 is 4.9 km and 19 min |
| 3 | Validator test | the server verdict and message for every payload in the table |
| 4 | Fake repository save sequence | 0 → 1 → 2, then a stale revision gives 409 with the Arabic message |
| 5 | Workspace events | every row of contracts/workspace-events.md passes |
| 6 | Export test | the text equals `JSON.stringify({version: 1, ...demo}, null, 2)` (reference string in the test) |
| 7 | `flutter build web --release` | succeeds (the web download implementation compiles) |

## Switching to the real server

In `lib/app/core/services/app_bindings_services.dart`, replace `NetworkFakeRepository()` with
`NetworkApiRepository()` at the `// TODO(backend):` marker. To use another origin, set
`--dart-define=API_BASE_URL=https://…`.

## Validation log (2026-10-22)

| # | Result |
|---|---|
| 1 | `network.example.json` → models → JSON gives identical text (`network_models_test`). |
| 2 | A/1: 8.3 km and 29 min; A/6: 4.9 km and 19 min; 10 generated routes match the JS formula within 1e-9 km (`route_math_test`). |
| 3 | 35 validator cases give the server's verdict (`network_validator_test`). |
| 4 | Demo source: 0 → 1 → 2, then a stale revision gives 409 with the Arabic message (`network_fake_repository_test`). |
| 5 | 48 workspace tests cover every row of contracts/workspace-events.md, including the clarified save race. |
| 6 | The demo export text equals the Node `JSON.stringify({version: 1, ...demo}, null, 2)` fixture byte for byte. |
| 7 | `flutter build web --release` succeeded with the web download implementation. Headless Chrome: no console errors, 0 external requests, view ready in 713 ms. |
| — | Totals: `flutter analyze` clean; `flutter test` 248 passed. |
| Note | No export button exists until phase 003, so the in-browser file download itself (Blob + `<a download>`) has not been clicked in a browser yet. Phase 003 verifies it. |
