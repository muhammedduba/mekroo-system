# Contract: WorkspaceEvent ↔ page.tsx handlers

All events go through `WorkspaceController.on(event: …)`. The terms below mean:
- **"line"**: `state.currentRoute`.
- **"mutate"**: data changes, `dirty = true`, `_dataVersion++`.
- **"update(patch)"**: mutate the routes whose id equals line?.id. It still marks dirty when
  line is null.

| Event (factory) | Original | Effect |
|---|---|---|
| `started()` | `useEffect(fetch GET)` | load (spec US1); runs once |
| `tabSelected(tab)` | nav `onClick={() => T(id)}` | tab = tab |
| `editOpened()` | edit button `T('edit'); J(false)` | tab = edit; isAdding = false |
| `backToRoutes()` | back button `T('routes'); J(false)` | tab = routes; isAdding = false |
| `cityChanged(cityId)` | toolbar select | cityId = id; selected = first route of that city or null; isAdding = false |
| `searchChanged(text)` | search input | search = text |
| `routeSelected(routeId)` | route card | selected = id; isAdding = false |
| `addModeToggled()` | add point button | isAdding = !isAdding |
| `pointAdded(lat, lng)` | MapCanvas `onAdd` | if line: append `{id: newId, name: 'نقطة ${n+1}', lat, lng, stop: 0.5}` |
| `pointMoved(pointId, lat, lng)` | MapCanvas `onMove` | if line: set that node's lat / lng (values as given; the map produces valid ones) |
| `routeNameChanged(text)` | name input | update(name) |
| `routeCodeChanged(text)` | code input | update(code) |
| `routeColorChanged(hex)` | color input | update(color) |
| `routeSpeedChanged(value)` | speed input | update(speed: clamp(value, 1, 120)) |
| `routeStatusChanged(status)` | status select | if active and nodes < 2: toast `activationNeedsPoints`, no change; else update(status) |
| `routeDeleteRequested()` | trash `confirm(...)` | if confirm(`confirmDeleteRoute`): mutate(remove line); selected = null |
| `pointRenamed(pointId, text)` | point name input | update(nodes with name) |
| `pointDeleted(pointId)` | X button | update(nodes without it; status = nodes.length ≤ 2 ? draft : status) |
| `pointsReordered(index, step)` | arrows (up = +1, down = −1) | swap index with index + step; ignored when out of range |
| `pointLatChanged(pointId, v)` / `pointLngChanged` / `pointStopChanged` | details inputs | update(node field = clamp: lat −85..85, lng −180..180, stop 0..60) |
| `routeCreated(name, code)` | route modal submit | name trimmed (empty ⇒ ignored); code trimmed; append the route `{id, cityId: currentCity.id, name, code, color: #34a853, draft, speed 20, nodes: []}`; selected = id; search = ''; isAdding = true; tab = edit |
| `cityCreated(name, lat, lng)` | city modal submit | name trimmed (empty ⇒ ignored); append the city; cityId = id |
| `cityRenamed(cityId, text)` | city name input | mutate(name) |
| `cityLatChanged(cityId, v)` / `cityLngChanged` | city inputs | mutate(clamped) |
| `cityRoutesViewed(cityId)` | "عرض المسارات" | cityId = id; selected = first route of the city or null; tab = routes |
| `cityDeleteRequested(cityId)` | trash | has routes: toast `deleteCityHasRoutes`; else only city: toast `deleteCityLast`; else if confirm(`confirmDeleteCity`): mutate(remove) |
| `transferChanged(v)` | settings input | mutate(transfer = v), not clamped |
| `saveRequested()` | save button | spec US4 (guard: canSave) |
| `exportRequested()` | export buttons | download `mekroo-network.json` with `JsonEncoder.withIndent('  ').convert({'version': 1, ...data.toJson()})` |
| `toastShown(message)` | `U(message)` | internal; spec FR-015 |
