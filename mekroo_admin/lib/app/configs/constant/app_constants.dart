abstract class AppConstants {
  /// API Constant
  static const int receiveUrlTimeout = 60;
  static const int connectUrlTimeout = 60;
  static const int maxExceptionMessageLength = 100;

  /// Constant Global widget
  static const String emptyText = '';

  /// The space between inline texts (`{error} <a>`, `<span>…</span> text`).
  static const String space = ' ';

  /// Constant opacity
  static const double opacity00 = 0.0;
  static const double opacity01 = 1.0;
  static const double opacityGlow = 0.55;

  /// `button:disabled` opacity.
  static const double opacityDisabled = 0.4;

  /// Hover opacity of the brand and the underlined sign-in link (none in the original: deviation D1 of 009).
  static const double opacityLinkHover = 0.85;

  /// Placeholder text: the CSS sets no `::placeholder` color, so the browser default (field text at 54%) applies.
  static const double placeholderOpacity = 0.54;

  /// Constant duration
  static const int duration00 = 0;
  static const int duration100 = 100;
  static const int duration150 = 150;
  static const int duration200 = 200;
  static const int duration250 = 250;
  static const int duration300 = 300;
  static const int duration400 = 400;
  static const int duration4000 = 4000;

  /// Motion (milliseconds). The original has no animation; these are the Constitution IV additions.
  static const int pressDuration = 120;
  static const int pressReleaseDuration = 360;
  static const int hoverDuration = duration150;
  static const int dialogDuration = duration200;
  static const int toastAnimationDuration = duration250;

  /// Shell: screen fade-through, sidebar width, banners in/out and the save-state pill.
  static const int screenTransitionDuration = duration300;
  static const int sidebarDuration = duration250;
  static const int bannerDuration = duration250;
  static const int saveStateDuration = duration200;

  /// Fade-through: share of the duration used by the outgoing screen, and the incoming screen start scale.
  static const double fadeThroughSplit = 0.35;
  static const double fadeThroughStartScale = 0.98;

  /// The incoming screen also sharpens from a light blur and rises this far (px), like text in the Claude app.
  static const double fadeThroughBlur = 6;
  static const double fadeThroughRise = 10;

  /// Below this sigma a blur is not drawn at all.
  static const double blurVisible = 0.2;

  /// Dashboard: count-up, bar growth and donut sweep, and the slide of the tall chart panels
  /// (fraction of their height).
  static const int valueAnimationDuration = 800;
  static const double panelSlideOffset = 0.06;

  /// Delay before a native-like `title` tooltip shows.
  static const int tooltipWaitDuration = duration400;

  /// With reduced motion, movement is removed and fades are capped to this.
  static const int reducedFadeDuration = duration150;

  /// Toast lifetime: `setTimeout(() => U(''), 4000)`.
  /// Route reveal on the map (deviation D2 of the motion work): a comet draws the line from the origin,
  /// each pin springs in as it passes, then a light rides the route once.
  static const int mapRevealDelay = 120;
  static const int mapRevealDrawMin = 900;
  static const int mapRevealDrawMax = 1600;
  static const int mapRevealDrawPerPoint = 70;
  static const int mapRevealPinDuration = 520;
  static const int mapRevealTravelDelay = 300;
  static const int mapRevealTravelDuration = 1800;
  static const int mapRevealCometTail = 4;
  static const double mapRevealCometTailStep = 0.025;

  /// Spring of the pins and pressed controls: settles in about one wave.
  static const double springDamping = 6;
  static const double springFrequency = 1.15;

  /// Sidebar highlight flowing between nav items: whole time, share taken by the leading edge, and when it
  /// starts melting into the new item.
  static const int navGlideDuration = 420;
  static const double navGlideLead = 0.6;
  static const double navGlideFade = 0.7;

  /// Hover light on the cards: fade time, light size (share of the card), strength, and the 3D lean
  /// toward the pointer (radians at the card edge) with its perspective.
  static const int spotlightDuration = 260;
  static const double spotlightReach = 0.9;
  static const double spotlightOpacity = 0.09;
  static const double spotlightTilt = 0.06;
  static const double spotlightPerspective = 0.0012;

  /// Mock server answer time (ms), so loading and saving show like with a server.
  static const int mockServerMinLatency = 180;
  static const int mockServerMaxLatency = 420;

  static const int toastDuration = duration4000;

  /// Delay between two list items appearing, and how many items get staggered.
  static const int listStaggerDelay = 40;
  static const int listStaggerMaxItems = 8;

  /// Press feedback scale, dialog entry scale and toast entry slide (px).
  static const double pressScale = 0.97;
  static const double dialogStartScale = 0.96;
  static const double toastSlideOffset = 12;

  /// Rest scale, and the entrance slide of list items (fraction of their height).
  static const double scaleFull = 1.0;
  static const double fadeSlideOffset = 0.2;
  static const double fadeSlideEnd = 0.0;

  /// Network limits (server Zod schema & docs/03-DATA-AND-BEHAVIOR.md).
  static const int maxCities = 200;
  static const int maxRoutes = 2000;
  static const int maxPoints = 1000;

  /// Field clamps & steps (page.tsx onChange handlers and inputs).
  static const double speedMin = 1;
  static const double speedMax = 120;
  static const double stopMin = 0;
  static const double stopMax = 60;
  static const double stopStep = 0.5;
  static const double transferMin = 0;
  static const double transferMax = 60;
  static const double latMin = -85;
  static const double latMax = 85;
  static const double lngMin = -180;
  static const double lngMax = 180;
  static const double latLngStepPoint = 0.00001;
  static const double latLngStepCity = 0.0001;
  static const int nameMaxLength = 100;
  static const int codeMaxLength = 20;

  /// Activation needs at least this many points.
  static const int minActivePoints = 2;

  /// Map zoom (MapCanvas).
  static const double mapZoomMin = 5;
  static const double mapZoomMax = 18;
  static const double mapZoomDefault = 14;
  static const double mapZoomStep = 1;

  /// A press becomes a drag past this many px (`Math.abs(dx) + Math.abs(dy) > 4`).
  static const double mapDragThreshold = 4;

  /// Camera glide of the zoom tools and re-centering; farther than this many map sizes it jumps.
  static const int mapCameraDuration = duration300;
  static const double mapFarJumpViewports = 2;

  /// Sent with tile requests where the platform allows it (the OpenStreetMap usage policy).
  static const String mapPackageName = 'mekroo_admin';

  /// New items defaults (page.tsx). The route color is data (`#rrggbb` string), the same value as AppColors.brand.
  static const String defaultRouteColor = '#34a853';
  static const double defaultRouteSpeed = 20;
  static const double defaultPointStop = 0.5;
  static const double defaultCityLat = 34.73;
  static const double defaultCityLng = 36.71;

  /// Export file (page.tsx `exportData`).
  static const String exportFileName = 'mekroo-network.json';
  static const String jsonMimeType = 'application/json';
  static const String jsonIndent = '  ';

  /// Dashboard (NetworkCharts): `durations.slice(0, 6)`, the `max(1, …)` floor of the bar scales,
  /// `Math.round(ratio * 100)`, and the grids (`.stats` 4 or 2 columns, `.dashboard-grid` 1.3fr 1fr).
  static const int durationsLimit = 6;
  static const int chartScaleFloor = 1;
  static const int percentScale = 100;
  static const int statsColumns = 4;
  static const int statsColumnsMobile = 2;
  static const double chartPrimaryFlex = 13;
  static const double chartSecondaryFlex = 10;

  /// Phone preview (`.phone {max-height:90vh}`, 85vh at ≤650).
  static const double phoneMaxHeightFactor = 0.9;
  static const double phoneMaxHeightFactorMobile = 0.85;

  /// `.search {width:65%}` at ≤650.
  static const double searchWidthFactorMobile = 0.65;

  /// The `@limit` of the number field messages (`min` / `max`).
  static const String limitParam = 'limit';

  /// How long the required-field bubble stays (the browser hides its own after a few seconds).
  static const int fieldRequiredDuration = duration4000;

  /// Editor motion: point cards sliding to a new place, growing in / shrinking out, and the coordinates disclosure.
  static const int listMoveDuration = duration250;
  static const int listPresenceDuration = duration250;
  static const int disclosureDuration = duration200;

  /// Disclosure marker: pointing to the inline end when closed, down when open (quarter turns).
  static const double disclosureTurnsOpen = 0.25;
  static const double disclosureTurnsClosedLtr = 0;
  static const double disclosureTurnsClosedRtl = 0.5;

  /// Haversine earth radius (km).
  static const double earthRadiusKm = 6371;
}
