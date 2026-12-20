/// Single source of truth for every translatable text in the app.
///
/// Each constant is a translation key, resolved at the call site with `.tr`:
/// `Text(AppStrings.appName.tr)`.
/// The same constants are used as keys inside the translation maps.
abstract class AppStrings {
  //region General
  static const String welcome = 'welcome';
  static const String appName = 'appName';
  //endregion General

  //region Onboarding
  static const String onboardingTitle1 = 'onboardingTitle1';
  static const String onboardingTitle2 = 'onboardingTitle2';
  static const String onboardingTitle3 = 'onboardingTitle3';
  static const String next = 'next';
  static const String start = 'start';
  static const String back = 'back';
  static const String skip = 'skip';
  //endregion Onboarding

  //region Welcome & City Selection
  static const String welcomeToMekroo = 'welcomeToMekroo';
  static const String selectCityToContinue = 'selectCityToContinue';
  static const String city = 'city';
  static const String selectCity = 'selectCity';
  static const String continueText = 'continueText';
  static const String contactSupport = 'contactSupport';
  static const String supportEmailSubject = 'supportEmailSubject';
  static const String supportEmailBody = 'supportEmailBody';
  //endregion Welcome & City Selection

  //region Syrian Governorates
  static const String cityAleppo = 'cityAleppo';
  static const String cityDamascus = 'cityDamascus';
  static const String cityRifDimashq = 'cityRifDimashq';
  static const String cityHoms = 'cityHoms';
  static const String cityHama = 'cityHama';
  static const String cityLatakia = 'cityLatakia';
  static const String cityTartus = 'cityTartus';
  static const String cityIdlib = 'cityIdlib';
  static const String cityDaraa = 'cityDaraa';
  static const String cityAsSuwayda = 'cityAsSuwayda';
  static const String cityQuneitra = 'cityQuneitra';
  static const String cityDeirEzZor = 'cityDeirEzZor';
  static const String cityRaqqa = 'cityRaqqa';
  static const String cityAlHasakah = 'cityAlHasakah';
  //endregion Syrian Governorates

  //region Home Map
  static const String goTo = 'goTo';
  static const String details = 'details';
  static const String directions = 'directions';
  static const String locateMe = 'locateMe';
  static const String myLocation = 'myLocation';
  static const String clear = 'clear';
  static const String close = 'close';
  //endregion Home Map

  //region Home Search & Directions
  static const String recent = 'recent';
  static const String yourLocation = 'yourLocation';
  static const String chooseOnMap = 'chooseOnMap';
  static const String startPoint = 'startPoint';
  static const String toPlace = 'toPlace';
  static const String swap = 'swap';
  static const String noResults = 'noResults';
  static const String pinnedLocation = 'pinnedLocation';
  static const String moveMapToChoose = 'moveMapToChoose';
  static const String confirmLocation = 'confirmLocation';
  //endregion Home Search & Directions

  //region Route Details
  /// Params: `@count`.
  static const String transferStations = 'transferStations';
  static const String minutesShort = 'minutesShort';
  static const String minutes = 'minutes';
  static const String walk = 'walk';
  static const String routeTimeHint = 'routeTimeHint';

  /// Params: `@value`.
  static const String distanceMeters = 'distanceMeters';

  /// Params: `@value`.
  static const String distanceKilometers = 'distanceKilometers';
  //endregion Route Details

  //region Info
  static const String aboutProject = 'aboutProject';

  /// Params: `@version`.
  static const String appVersion = 'appVersion';
  static const String sendSuggestion = 'sendSuggestion';
  static const String offlineMaps = 'offlineMaps';
  static const String rateApp = 'rateApp';
  static const String shareApp = 'shareApp';
  static const String comingSoon = 'comingSoon';
  //endregion Info

  //region Suggestion
  static const String suggestionNote = 'suggestionNote';
  static const String name = 'name';
  static const String nameHint = 'nameHint';
  static const String email = 'email';
  static const String emailHint = 'emailHint';
  static const String invalidEmail = 'invalidEmail';
  static const String suggestionTitle = 'suggestionTitle';
  static const String suggestionTitleHint = 'suggestionTitleHint';
  static const String message = 'message';
  static const String messageHint = 'messageHint';
  static const String send = 'send';
  static const String suggestionSent = 'suggestionSent';
  //endregion Suggestion

  //region Location
  static const String locationServiceDisabled = 'locationServiceDisabled';
  static const String locationPermissionDenied = 'locationPermissionDenied';
  static const String locationPermissionDeniedForever = 'locationPermissionDeniedForever';
  static const String locationUnavailable = 'locationUnavailable';
  static const String locationOutsideSupportedArea = 'locationOutsideSupportedArea';
  //endregion Location

  //region Api
  static const String connectionTimeout = 'connectionTimeout';
  static const String receiveTimeout = 'receiveTimeout';
  static const String sendTimeout = 'sendTimeout';
  static const String badRequest = 'badRequest';
  static const String unauthorized = 'unauthorized';
  static const String forbidden = 'forbidden';
  static const String notFound = 'notFound';
  static const String internalServerError = 'internalServerError';
  static const String badGateway = 'badGateway';
  static const String serviceUnavailable = 'serviceUnavailable';
  static const String noInternetConnection = 'noInternetConnection';
  static const String unknownError = 'unknownError';
  //endregion Api

  //region Error
  static const String errorTitle = 'errorTitle';
  static const String somethingWentWrong = 'somethingWentWrong';
  //endregion Error

  //region Actions
  static const String retry = 'retry';
  static const String cancel = 'cancel';
  static const String ok = 'ok';
  //endregion Actions

  //region Pagination
  static const String rowsPerPage = 'rowsPerPage';
  //endregion Pagination

  //region Validation
  static const String passwordLength = 'passwordLength';
  static const String passwordUppercase = 'passwordUppercase';
  static const String passwordLowercase = 'passwordLowercase';
  static const String passwordNumber = 'passwordNumber';
  static const String passwordSpecialChar = 'passwordSpecialChar';
  //endregion Validation
}
