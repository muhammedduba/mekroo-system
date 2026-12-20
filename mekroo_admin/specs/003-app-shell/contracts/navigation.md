# Contract: Addresses, history and screen sync

## Route table (`AppPages`)

```
/                → ShellRoute
  ''             → DashboardRoute      (WorkspaceTabEnum.dashboard)
  routes         → RoutesRoute         (WorkspaceTabEnum.routes)
  routes/edit    → RouteEditRoute      (WorkspaceTabEnum.edit)
  cities         → CitiesRoute         (WorkspaceTabEnum.cities)
  settings       → SettingsRoute       (WorkspaceTabEnum.settings)
*                → redirect to /       (replace, no history entry)
```

## Guarantees

| # | Trigger | Result |
|---|---|---|
| N1 | App opened at `/X`, where X is a known screen | That screen is shown. The workspace `tab` equals it before the first frame after the router initializes. Add mode and selection are untouched. |
| N2 | App opened at an unknown path | The dashboard is shown and the address is `/`. No extra history entry is created. |
| N3 | `WorkspaceEvent.tabSelected/editOpened/backToRoutes/routeCreated/cityRoutesViewed` changes `tab` | The address becomes `tab.path`, with one new browser history entry. |
| N4 | Browser back or forward to `/X` | The workspace receives `tabSelected(X)` and nothing else changes. |
| N5 | Sidebar item equal to the current screen | No event, no history entry, no transition. |
| N6 | Any screen change | The heading and the body fade through in ≤ 300 ms. The scroll offset is kept (clamped). |
| N7 | Screen change with unsaved edits | The edits are kept, the dirty flag is kept, and there is no leave warning. |

## Leave warning (`AppBrowserService.leaveWarning`)

| Workspace dirty | `beforeunload` listener | Reload / close / external navigation |
|---|---|---|
| true | registered | the browser asks for confirmation |
| false | removed | no confirmation |
