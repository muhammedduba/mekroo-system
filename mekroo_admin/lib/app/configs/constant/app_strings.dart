/// Single source of truth for every translatable text in the app.
///
/// Each constant is a translation key, resolved at the call site with `.tr`:
/// `Text(AppStrings.appName.tr)`. Keys with `@params` are resolved with `.trParams`:
/// `AppStrings.routesCount.trParams({'count': '3'})`.
/// The same constants are used as keys inside the translation maps.
/// Values are copied character for character from `reference/web/app/page.tsx` and `layout.tsx`.
abstract class AppStrings {
  //region Meta
  static const String metaTitle = 'metaTitle';
  static const String metaDescription = 'metaDescription';
  //endregion Meta

  //region General
  static const String appName = 'appName';
  static const String avatarInitial = 'avatarInitial';
  //endregion General

  //region Sidebar
  static const String brandName = 'brandName';
  static const String brandCaption = 'brandCaption';
  static const String workspaceName = 'workspaceName';
  static const String workspaceCaption = 'workspaceCaption';
  static const String navLabel = 'navLabel';
  static const String navDashboard = 'navDashboard';
  static const String navRoutes = 'navRoutes';
  static const String navCities = 'navCities';
  static const String navSettings = 'navSettings';
  static const String sideTipTitle = 'sideTipTitle';
  static const String sideTipText = 'sideTipText';
  static const String sideTipLink = 'sideTipLink';
  static const String profileName = 'profileName';
  static const String profileCaption = 'profileCaption';
  //endregion Sidebar

  //region Header
  static const String breadcrumbRoot = 'breadcrumbRoot';
  static const String screenEdit = 'screenEdit';
  static const String saveStateUnsaved = 'saveStateUnsaved';
  static const String saveStateSaved = 'saveStateSaved';
  static const String saveStateInitial = 'saveStateInitial';
  //endregion Header

  //region Page headings
  static const String eyebrow = 'eyebrow';
  static const String headingDashboardTitle = 'headingDashboardTitle';
  static const String headingDashboardSubtitle = 'headingDashboardSubtitle';
  static const String headingEditTitle = 'headingEditTitle';
  static const String headingEditSubtitle = 'headingEditSubtitle';
  static const String headingRoutesTitle = 'headingRoutesTitle';
  static const String headingRoutesSubtitle = 'headingRoutesSubtitle';
  static const String headingCitiesTitle = 'headingCitiesTitle';
  static const String headingCitiesSubtitle = 'headingCitiesSubtitle';
  static const String headingSettingsTitle = 'headingSettingsTitle';
  static const String headingSettingsSubtitle = 'headingSettingsSubtitle';
  //endregion Page headings

  //region Actions
  static const String exportData = 'exportData';
  static const String saveChanges = 'saveChanges';
  static const String saving = 'saving';
  //endregion Actions

  //region Banners
  static const String signIn = 'signIn';
  static const String sampleBadge = 'sampleBadge';
  static const String sampleText = 'sampleText';
  //endregion Banners

  //region Dashboard stats
  static const String statRoutesLabel = 'statRoutesLabel';
  static const String statRoutesCaption = 'statRoutesCaption';
  static const String statCitiesLabel = 'statCitiesLabel';
  static const String statCitiesCaption = 'statCitiesCaption';
  static const String statPointsLabel = 'statPointsLabel';
  static const String statPointsCaption = 'statPointsCaption';
  static const String statActiveLabel = 'statActiveLabel';
  static const String statActiveCaption = 'statActiveCaption';
  //endregion Dashboard stats

  //region Charts
  static const String chartCitiesTitle = 'chartCitiesTitle';
  static const String chartCitiesSubtitle = 'chartCitiesSubtitle';
  static const String chartCitiesAria = 'chartCitiesAria';
  static const String chartAriaSeparator = 'chartAriaSeparator';
  static const String chartCitiesCaption = 'chartCitiesCaption';
  static const String chartReadinessTitle = 'chartReadinessTitle';
  static const String chartReadinessSubtitle = 'chartReadinessSubtitle';
  static const String donutAria = 'donutAria';
  static const String percent = 'percent';
  static const String donutLabel = 'donutLabel';
  static const String chartReadinessEmpty = 'chartReadinessEmpty';
  static const String chartDurationsTitle = 'chartDurationsTitle';
  static const String chartDurationsSubtitle = 'chartDurationsSubtitle';
  static const String chartDurationsAria = 'chartDurationsAria';
  static const String chartDurationsEmpty = 'chartDurationsEmpty';
  static const String chartDurationsCaption = 'chartDurationsCaption';
  static const String overviewTitle = 'overviewTitle';
  static const String overviewSubtitle = 'overviewSubtitle';
  static const String overviewTotalLength = 'overviewTotalLength';
  static const String overviewAveragePoints = 'overviewAveragePoints';
  static const String overviewNeedPoints = 'overviewNeedPoints';
  static const String unitKm = 'unitKm';
  static const String unitPoint = 'unitPoint';
  static const String unitRoute = 'unitRoute';
  static const String openRoutes = 'openRoutes';
  static const String dashboardNote = 'dashboardNote';
  //endregion Charts

  //region Routes toolbar & list
  static const String backToRoutes = 'backToRoutes';
  static const String chooseCity = 'chooseCity';
  static const String routesCount = 'routesCount';
  static const String searchPlaceholder = 'searchPlaceholder';
  static const String newRoute = 'newRoute';
  static const String editIndicator = 'editIndicator';
  static const String listHeading = 'listHeading';
  static const String pointsCount = 'pointsCount';
  static const String minutesApprox = 'minutesApprox';
  static const String statusActive = 'statusActive';
  static const String statusDraft = 'statusDraft';
  static const String routesEmpty = 'routesEmpty';
  static const String listFooter = 'listFooter';
  //endregion Routes toolbar & list

  //region Map
  static const String mapTitle = 'mapTitle';
  static const String mapLabelSeparator = 'mapLabelSeparator';
  static const String zoomIn = 'zoomIn';
  static const String zoomOut = 'zoomOut';
  static const String centerCity = 'centerCity';
  static const String pinDragHint = 'pinDragHint';
  static const String mapNoteAdd = 'mapNoteAdd';
  static const String mapNoteEdit = 'mapNoteEdit';
  static const String mapNoteView = 'mapNoteView';
  static const String mapTilesError = 'mapTilesError';
  static const String attribution = 'attribution';
  static const String mapBottomMeta = 'mapBottomMeta';
  static const String minutes = 'minutes';
  static const String km = 'km';
  static const String preview = 'preview';
  //endregion Map

  //region Route summary
  static const String summaryTitle = 'summaryTitle';
  static const String summaryCode = 'summaryCode';
  static const String summaryTime = 'summaryTime';
  static const String summaryDistance = 'summaryDistance';
  static const String summaryPoints = 'summaryPoints';
  static const String editRoute = 'editRoute';
  static const String pointsSequence = 'pointsSequence';
  static const String pointsSequenceHint = 'pointsSequenceHint';
  static const String roleOrigin = 'roleOrigin';
  static const String roleDestination = 'roleDestination';
  static const String roleStop = 'roleStop';
  static const String noPointsYet = 'noPointsYet';
  //endregion Route summary

  //region Route editor
  static const String detailsTitle = 'detailsTitle';
  static const String deleteRoute = 'deleteRoute';
  static const String confirmDeleteRoute = 'confirmDeleteRoute';
  static const String routeName = 'routeName';
  static const String routeCode = 'routeCode';
  static const String routeColor = 'routeColor';
  static const String routeStatus = 'routeStatus';
  static const String routeSpeed = 'routeSpeed';
  static const String activationNeedsPoints = 'activationNeedsPoints';
  static const String selectRouteEmpty = 'selectRouteEmpty';
  //endregion Route editor

  //region Points
  static const String routePoints = 'routePoints';
  static const String addPoint = 'addPoint';
  static const String finishAdding = 'finishAdding';
  static const String addHint = 'addHint';
  static const String reorderHint = 'reorderHint';
  static const String pointName = 'pointName';
  static const String deletePoint = 'deletePoint';
  static const String moveUp = 'moveUp';
  static const String moveDown = 'moveDown';
  static const String coordinatesAndStop = 'coordinatesAndStop';
  static const String latitude = 'latitude';
  static const String longitude = 'longitude';
  static const String stopMinutes = 'stopMinutes';
  static const String newPointName = 'newPointName';
  static const String estimateNote = 'estimateNote';
  //endregion Points

  //region Modals
  static const String addRouteTitle = 'addRouteTitle';
  static const String cityName = 'cityName';
  static const String cityNamePlaceholder = 'cityNamePlaceholder';
  static const String routeNamePlaceholder = 'routeNamePlaceholder';
  static const String routeCodePlaceholder = 'routeCodePlaceholder';
  static const String createCity = 'createCity';
  static const String createRoute = 'createRoute';

  /// The browser's own message for an empty `required` field (Arabic Chrome).
  static const String fieldRequired = 'fieldRequired';

  /// The browser's messages for an `<input type="number">` (Arabic Chrome); `@limit` is the `min` / `max`.
  static const String fieldBadNumber = 'fieldBadNumber';
  static const String fieldRangeOverflow = 'fieldRangeOverflow';
  static const String fieldRangeUnderflow = 'fieldRangeUnderflow';
  //endregion Modals

  //region Phone preview
  static const String phoneClock = 'phoneClock';
  static const String previewSummary = 'previewSummary';
  static const String previewOrigin = 'previewOrigin';
  static const String previewDestination = 'previewDestination';
  static const String previewNote = 'previewNote';
  //endregion Phone preview

  //region Cities
  static const String addCity = 'addCity';
  static const String columnCity = 'columnCity';
  static const String columnRoutes = 'columnRoutes';
  static const String columnCenter = 'columnCenter';
  static const String columnManage = 'columnManage';
  static const String viewRoutes = 'viewRoutes';
  static const String deleteCity = 'deleteCity';
  static const String deleteCityHasRoutes = 'deleteCityHasRoutes';
  static const String deleteCityLast = 'deleteCityLast';
  static const String confirmDeleteCity = 'confirmDeleteCity';
  //endregion Cities

  //region Settings
  static const String transferTitle = 'transferTitle';
  static const String transferText = 'transferText';
  static const String transferLabel = 'transferLabel';
  static const String infoTitle = 'infoTitle';
  static const String infoFormula = 'infoFormula';
  static const String infoTransfer = 'infoTransfer';
  static const String mobileTitle = 'mobileTitle';
  static const String mobileText = 'mobileText';
  static const String exportNetwork = 'exportNetwork';
  //endregion Settings

  //region Footer
  static const String footerText = 'footerText';
  static const String footerTagline = 'footerTagline';
  //endregion Footer

  //region Toasts & confirmations
  static const String savedSuccessfully = 'savedSuccessfully';
  //endregion Toasts & confirmations

  //region Dialog
  // Not in the original: the browser confirm() had its own buttons (in-app dialog deviation).
  static const String confirmYes = 'confirmYes';
  static const String confirmCancel = 'confirmCancel';
  //endregion Dialog

  //region Errors
  static const String loadFailed = 'loadFailed';

  // Not in the original: fallbacks of typed failures when the server sends no `error` (wording of route.ts where it exists).
  static const String badRequest = 'badRequest';
  static const String unauthorized = 'unauthorized';
  static const String forbidden = 'forbidden';
  static const String notFound = 'notFound';
  static const String conflict = 'conflict';
  static const String internalServerError = 'internalServerError';
  static const String timeout = 'timeout';
  static const String noInternetConnection = 'noInternetConnection';
  static const String unknownError = 'unknownError';

  // Server message of route.ts (integrity check), replayed by the demo data source.
  static const String invalidNetwork = 'invalidNetwork';
  //endregion Errors
}
