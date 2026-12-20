# Data Model: App Shell

The shell adds no network data. It adds UI state and some mapping tables on top of the 002
workspace.

## WorkspaceTabEnum (extended, `configs/enums/workspace_tab_enum.dart`)

The order is fixed. It is the order of the `AutoTabsRouter` children.

| Value | Path | Breadcrumb key | Title key | Subtitle key | Sidebar item |
|---|---|---|---|---|---|
| dashboard | `/` | `navDashboard` | `headingDashboardTitle` | `headingDashboardSubtitle` | dashboard |
| routes | `/routes` | `navRoutes` | `headingRoutesTitle` | `headingRoutesSubtitle` | routes |
| edit | `/routes/edit` | `screenEdit` | `headingEditTitle` | `headingEditSubtitle` | routes (no dot) |
| cities | `/cities` | `navCities` | `headingCitiesTitle` | `headingCitiesSubtitle` | cities |
| settings | `/settings` | `navSettings` | `headingSettingsTitle` | `headingSettingsSubtitle` | settings |

Getters:
- `path`, `breadcrumbKey`, `titleKey`, `subtitleKey`;
- `navTab`: `edit` → `routes`, any other value → itself;
- `static WorkspaceTabEnum fromPath(String)`;
- `static const navItems`: `[dashboard, routes, cities, settings]`.

A nav item is **active** when `tab.navTab == item`. It shows the **dot** when `tab == item`
(FR-006).

## SaveStateEnum (new, `configs/enums/save_state_enum.dart`)

| Value | Condition (in order) | Text key | Dot color |
|---|---|---|---|
| unsaved | `dirty` | `saveStateUnsaved` | `AppColors.saveStateUnsaved` (#d99936) |
| saved | `revision != 0` | `saveStateSaved` | `AppColors.liveDot` (#39aa65) |
| initial | otherwise | `saveStateInitial` | `AppColors.liveDot` (#39aa65) |

A new getter `WorkspaceState.saveState` derives it.

## ShellState (new, `features/shell/design/controller/shell_state.dart`)

| Field | Type | Default | Meaning |
|---|---|---|---|
| routedTab | `WorkspaceTabEnum?` | `null` | The tab the router last reported. `null` until the tabs router initializes. |

`defaultObj()`, `copyWith(routedTab: ValueGetter?)` and props follow the Mekroo style.

The rest of the UI reads the workspace state directly:
- `tab`, `saveState`, `canSave`, `saving`;
- `error`, `loaded`, `revision`;
- `toast`, which is shown by the 001 toast.

## ShellEvent (new, sealed)

| Factory | Sent by | Effect |
|---|---|---|
| `started()` | `onReady` | Starts the workspace workers (router sync and leave warning). |
| `routeChanged(tab)` | `ShellTabsObserver` | Sets `routedTab = tab`, then dispatches `WorkspaceEvent.tabSelected(tab)` if the workspace tab differs. |
| `navItemPressed(tab)` | sidebar | Dispatches `WorkspaceEvent.tabSelected(tab)`. Nothing happens when `tab` is already current. |
| `brandPressed()` | brand | Scrolls the main area to offset 0 (animated, or instant with reduced motion). |
| `exportPressed()` | heading | Dispatches `WorkspaceEvent.exportRequested()`. |
| `savePressed()` | heading | Dispatches `WorkspaceEvent.saveRequested()`. |
| `appDesignPressed()` | side tip | Calls `AppBrowserService.openInNewTab(AppUrls.appDesign)`. |
| `signInPressed()` | error banner | Calls `AppBrowserService.openInWindow(AppUrls.signIn)`. |

## Worker rules (ShellController)

1. **Router sync**: on every workspace state change where `tab != routedTab` and `routedTab
   != null`, navigate the root router to `tab.path`.
2. **Leave warning**: on every workspace state change, `browser.leaveWarning = dirty`. The
   value is only written when it changes.

## Responsive frame values (from `globals.css`)

| Band | Sidebar width / padding | Main offset | Header height / x-padding | Content padding |
|---|---|---|---|---|
| > 1200 | 224 / 30 × 18 | 224 | 76 / 32 | 30 30 0 |
| ≤ 1200 | 185 / 25 × 12 | 185 | 76 / 32 | 24 18 0 |
| ≤ 1000 | 74 / 24 × 10 (icons only) | 74 | 76 / 32 | 24 18 0 |
| ≤ 650 | hidden (0) | 0 | 60 / 18 | 22 12 0 |

Other frame values:
- **Content**: max width 1900, centered.
- **Title**: 27 px, or 22 px at ≤650.
- **Heading layout**: a row (space-between) by default. At ≤1000 it aligns to the top with
  the actions in a column. At ≤650 it is a column with the actions in a row.
- **Actions**: gap 10 px, or 6 px at ≤1200.
- **Buttons**: padding 11 × 14 and 11 px text, or 10 px padding and 10 px text at ≤1200.
