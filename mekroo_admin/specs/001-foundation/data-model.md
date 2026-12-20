# Data Model: Foundation

This phase has no business data; network models arrive in phase 002. Its "entities" are the
catalogues and plumbing types every later phase uses.

## Design token catalogues

| Catalogue | File | Shape | Source / rule |
|---|---|---|---|
| Colors | `configs/theme/app_colors.dart` | `abstract class AppColors { static const Color <role> = Color(0xAARRGGBB); // .selector prop }` | One constant per distinct hex in `globals.css` (127) plus #34a853, #32ade6 and #e7ede9 from `page.tsx`. 3- and 4-digit hex is expanded. |
| Color tints | `configs/extensions/app_color_extension.dart` | `extension AppColorExtension on Color { Color get tint15; Color get tint16; }` | Original `color + '15'` / `'16'`: same RGB, alpha 0x15 / 0x16. |
| Dimensions | `configs/constant/app_dimensions.dart` | `abstract class AppDimensions { static const double <kind><value> }` in `///region` groups | Every px and number value in the CSS. Each value is defined once per kind. |
| Constants | `configs/constant/app_constants.dart` | `static const int durationNNN`, `static const double opacityX`, limits, defaults | Durations (motion), opacities, data limits and defaults (see below). |
| Text styles | `configs/theme/app_text_style.dart` | `abstract class AppTextStyle { static TextStyle <weight><size>(BuildContext) }` + `extension AppTextStyleX on BuildContext` | CSS font sizes and weights. Code styles use Arimo. |
| Shadows | `configs/theme/app_shadows.dart` | `static List<BoxShadow> get <role>` | Every `box-shadow` in the CSS. |
| Breakpoints | `configs/constant/app_breakpoints.dart` | constants + `AppScreenEnum of(double width)` + cascading predicates + `BuildContext` extension | ≥1550 wide, 1201–1549 desktop, 1001–1200 laptop, 651–1000 tablet, ≤650 mobile. |

### Data limits and defaults (in `AppConstants`)

| Name | Value | Origin |
|---|---|---|
| `maxCities` / `maxRoutes` / `maxPoints` | 200 / 2000 / 1000 | data doc and `route.ts` |
| `speedMin` / `speedMax` | 1 / 120 | `page.tsx` clamp, `route.ts` |
| `stopMin` / `stopMax` / `stopStep` | 0 / 60 / 0.5 | `page.tsx` |
| `transferMin` / `transferMax` | 0 / 60 | data doc, settings input |
| `latMin` / `latMax` | −85 / 85 | `page.tsx` clamp |
| `lngMin` / `lngMax` | −180 / 180 | `page.tsx` clamp |
| `latLngStepPoint` / `latLngStepCity` | 0.00001 / 0.0001 | input `step` |
| `mapZoomMin` / `mapZoomMax` / `mapZoomDefault` | 5 / 18 / 14 | `MapCanvas` |
| `nameMaxLength` / `codeMaxLength` | 100 / 20 | modal inputs |
| `defaultRouteColor` | #34a853 (as `AppColors`) | new route |
| `defaultRouteSpeed` / `defaultPointStop` | 20 / 0.5 | new route, new point |
| `defaultCityLat` / `defaultCityLng` | 34.73 / 36.71 | city modal |
| `toastDuration` | 4000 ms | `setTimeout(…, 4000)` |
| `opacityDisabled` | 0.4 | `button:disabled` |
| `earthRadiusKm` | 6371 | `km()` |

## Text key

- **Key**: `static const String <camelCase> = '<camelCase>';` in `AppStrings`, inside a
  `//region <Area>` block.
- **Value**: `arSA[AppStrings.<key>]`, identical to the original text.
- **Dynamic texts**: parameters are written `@name` and resolved with `.trParams({...})`.
- **Invariants**:
  - `AppStrings` keys == `arSA` keys.
  - Every Arabic run in `page.tsx` and `layout.tsx` is contained in some value.

## Failure (`core/error/app_failures.dart`)

```text
Failure (abstract, Equatable): message: String, statusCode: int?, properties
├── BadRequestFailure          (400)
├── UnauthorizedFailure        (401)
├── ForbiddenFailure           (403)
├── NotFoundFailure            (404)
├── ConflictFailure            (409)
├── ServerFailure              (5xx; Mekroo name kept)
├── TimeoutFailure             (connect/send/receive timeout)
├── NoInternetConnectionFailure (connection error; Mekroo name kept)
├── LocalFailure               (Mekroo name kept; client-side errors)
└── UnknownFailure             (anything else)
```

The message comes from the server's `error` string, then its `message` string, then the
per-type Arabic fallback in `AppStrings`.

## StateAppEnum (`configs/enums/state_app_enum.dart`)

`initial, empty, loading, loaded, success, refreshSuccessfully, failure` is copied unchanged
from Mekroo.

## HomeState (placeholder)

| Field | Type | Default |
|---|---|---|
| `status` | `StateAppEnum` | `initial` |

`HomeEvent.started()` changes the status from `initial` to `loaded`. It exists only to
demonstrate the dispatcher pattern.
