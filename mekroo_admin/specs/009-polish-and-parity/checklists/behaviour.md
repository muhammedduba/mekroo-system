# Behaviour Record: Polish and Parity (FR-020)

**What this is**: each rule of the original, its expected result taken from the original's own code, the
automated tests that prove it, and the browser check against the running original. Done on 2026-10-23. It is
a verification record, not a requirements checklist.

**Browser method** (`behaviour_probe.mjs`):
- **Two apps, same steps**: the running original (`page.tsx` with a `fetch` stub) and this app's release
  build with the real data source (`NetworkApiRepository`, `--dart-define=PARITY_API=true`) against a Node
  stub of `/api/network`.
- **The stubs**: both answer like `docs/02-API-INTEGRATION.md`:
  - `GET` → `{revision: 0, data: null}`;
  - `PUT` → `{revision: n + 1}`, or `409 {error}` when asked.
- **The steps** are the same in both apps; the PUT bodies, banners, toasts, leave warnings and downloads are
  compared.

| # | Rule | Expected (source) | Automated tests | Browser result |
|---|---|---|---|---|
| 1 | A/1 minutes and km | 29 minutes, 8.3 km on the card, summary, bottom bar and preview; 29 in the durations chart; 13.2 km in all (`Math.ceil(km / speed * 60 + Σ stop)` and Haversine R = 6371 in `page.tsx`) | `behaviour_parity_test` 1 (×2), `route_math_test`, `network_stats_model_test` | ✅ the same texts in both apps |
| 2 | Reorder | "تحريك لأعلى" on point *i* swaps `nodes[i]` and `nodes[i+1]` (`reorder(i, 1)`) | `behaviour_parity_test` 2 (stored and exported order), `workspace_points_test`, `route_edit_points_test` | ✅ after raising the origin, the saved `nodes` are identical (أدونيس, ساحة الجامعة, …) |
| 3 | Delete to draft | Deleting a point when 2 or fewer remain sets `status: 'draft'` | `behaviour_parity_test` 3, `workspace_points_test` | ✅ A/1 active, 6 points deleted: draft with 1 point in both; identical PUT body |
| 4 | Activation guard | "نشط" with fewer than 2 points: the toast "أضف نقطتين على الأقل لتفعيل المسار", still a draft | `behaviour_parity_test` 4, `workspace_routes_test` | ✅ the same toast in both; the status stays draft |
| 5 | City guards | "احذف مسارات المدينة أولًا" for a city with routes, then "يجب الإبقاء على مدينة واحدة" for the last city | `behaviour_parity_test` 5 (×2), `workspace_cities_test`, `cities_flow_test` | ✅ the routes guard before and after deleting دمشق; the same cities saved |
| 6 | Save-state pill | Unsaved after any edit; saved after a successful save | `behaviour_parity_test` 6–7, `shell_feedback_test` | ✅ (the leave warning below follows the same state) |
| 7 | Leave warning | `beforeunload` is cancelled while there are unsaved changes (`useEffect` on `dirty`) | `behaviour_parity_test` 6–7, `shell_navigation_test` | ✅ off at start, on with unsaved edits, off after saving, still on after a 409 in both |
| 8 | Save revision + 1 | `PUT {data, revision}` with the last revision; the answer's revision is the next one | `behaviour_parity_test` 8, `workspace_save_test`, `network_api_repository_test` | ✅ three PUTs carry 0, 1, 2 in both; the three bodies are identical |
| 9 | 409 message | The server's `{error}` in the error banner; the edits stay unsaved | `behaviour_parity_test` 9, `workspace_save_test` | ✅ "تغيرت البيانات في نافذة أخرى. أعد تحميل الصفحة قبل الحفظ." in both; the leave warning stays on |
| 10 | Export | `JSON.stringify({version: 1, ...data}, null, 2)` as `mekroo-network.json` | `behaviour_parity_test` 10, `workspace_export_test` (`test/fixtures/demo_export.json`, made by Node from the original code) | ✅ after the same edits, the two downloads are byte-identical (2,239 bytes) |

**Totals**: 10 / 10 rules pass by automated tests through the screens and in the browser against the
original.
