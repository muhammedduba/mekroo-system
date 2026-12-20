import 'package:mekroo/app/configs/constant/app_strings.dart';

final Map<String, String> enUS = {
  //region General
  AppStrings.welcome: 'Welcome to Mekroo',
  AppStrings.appName: 'Mekroo',
  //endregion General

  //region Onboarding
  AppStrings.onboardingTitle1: 'Discover all microbus routes',
  AppStrings.onboardingTitle2: 'Track routes on the map',
  AppStrings.onboardingTitle3: 'Contribute to update info',
  AppStrings.next: 'Next',
  AppStrings.start: 'Start',
  AppStrings.back: 'Back',
  AppStrings.skip: 'Skip',
  //endregion Onboarding

  //region Welcome & City Selection
  AppStrings.welcomeToMekroo: 'Welcome to Mekroo App',
  AppStrings.selectCityToContinue: 'Select a city to continue',
  AppStrings.city: 'City',
  AppStrings.selectCity: 'Select Governorate',
  AppStrings.continueText: 'Continue',
  AppStrings.contactSupport: 'Contact Support',
  AppStrings.supportEmailSubject: 'Technical Support - Mekroo App',
  AppStrings.supportEmailBody: 'Hello Mekroo Support Team,\n\nI would like to inquire about: ',
  //endregion Welcome & City Selection

  //region Syrian Governorates
  AppStrings.cityAleppo: 'Aleppo',
  AppStrings.cityDamascus: 'Damascus',
  AppStrings.cityRifDimashq: 'Rif Dimashq',
  AppStrings.cityHoms: 'Homs',
  AppStrings.cityHama: 'Hama',
  AppStrings.cityLatakia: 'Latakia',
  AppStrings.cityTartus: 'Tartus',
  AppStrings.cityIdlib: 'Idlib',
  AppStrings.cityDaraa: 'Daraa',
  AppStrings.cityAsSuwayda: 'As-Suwayda',
  AppStrings.cityQuneitra: 'Quneitra',
  AppStrings.cityDeirEzZor: 'Deir ez-Zor',
  AppStrings.cityRaqqa: 'Raqqa',
  AppStrings.cityAlHasakah: 'Al-Hasakah',
  //endregion Syrian Governorates

  //region Home Map
  AppStrings.goTo: 'Go to...',
  AppStrings.details: 'Details',
  AppStrings.directions: 'Directions',
  AppStrings.locateMe: 'Show my location',
  AppStrings.myLocation: 'My location',
  AppStrings.clear: 'Clear',
  AppStrings.close: 'Close',
  //endregion Home Map

  //region Home Search & Directions
  AppStrings.recent: 'Recent',
  AppStrings.yourLocation: 'Your location',
  AppStrings.chooseOnMap: 'Choose on map',
  AppStrings.startPoint: 'Starting point',
  AppStrings.toPlace: 'To..',
  AppStrings.swap: 'Swap',
  AppStrings.noResults: 'No matching results',
  AppStrings.pinnedLocation: 'Dropped pin',
  AppStrings.moveMapToChoose: 'Move the map to place the pin',
  AppStrings.confirmLocation: 'Confirm location',
  //endregion Home Search & Directions

  //region Route Details
  AppStrings.transferStations: '@count transfer stops',
  AppStrings.minutesShort: 'min',
  AppStrings.minutes: 'minutes',
  AppStrings.walk: 'Walk',
  AppStrings.routeTimeHint: 'Expected arrival time, including the average speed in the city plus extra delays at transfer points',
  AppStrings.distanceMeters: '@value m',
  AppStrings.distanceKilometers: '@value km',
  //endregion Route Details

  //region Info
  AppStrings.aboutProject: 'This is a non-profit project, made by volunteers to help improve the daily life of the citizens of our beloved Syria',
  AppStrings.appVersion: 'First beta version v@version',
  AppStrings.sendSuggestion: 'Send a suggestion',
  AppStrings.offlineMaps: 'Download maps for offline use',
  AppStrings.rateApp: 'Rate the app on the store',
  AppStrings.shareApp: 'Share the app',
  AppStrings.comingSoon: 'Coming soon',
  //endregion Info

  //region Suggestion
  AppStrings.suggestionNote: 'We receive many requests every day, so our reply may take a little while. We usually answer within 1 to 6 hours by email.',
  AppStrings.name: 'Name',
  AppStrings.nameHint: 'Enter your name',
  AppStrings.email: 'Email',
  AppStrings.emailHint: 'Enter your email here',
  AppStrings.invalidEmail: 'Invalid email address',
  AppStrings.suggestionTitle: 'Suggestion title',
  AppStrings.suggestionTitleHint: 'Enter the title of the problem here',
  AppStrings.message: 'Message',
  AppStrings.messageHint: 'Describe the problem you are facing in detail',
  AppStrings.send: 'Send',
  AppStrings.suggestionSent: 'Your suggestion was sent, thank you',
  //endregion Suggestion

  //region Location
  AppStrings.locationServiceDisabled: 'Location services are turned off, please enable them',
  AppStrings.locationPermissionDenied: 'Please allow the app to access your location',
  AppStrings.locationPermissionDeniedForever: 'Location permission is denied, enable it from the app settings',
  AppStrings.locationUnavailable: 'Could not determine your location, try again',
  AppStrings.locationOutsideSupportedArea: 'Your location is outside the supported map area',
  //endregion Location

  //region Api
  AppStrings.connectionTimeout: 'Server connection timeout',
  AppStrings.receiveTimeout: 'Server receive timeout',
  AppStrings.sendTimeout: 'Server send timeout',
  AppStrings.badRequest: 'Bad request',
  AppStrings.unauthorized: 'Unauthorized access, please login',
  AppStrings.forbidden: 'Forbidden access',
  AppStrings.notFound: 'Requested resource not found',
  AppStrings.internalServerError: 'Internal server error',
  AppStrings.badGateway: 'Bad gateway',
  AppStrings.serviceUnavailable: 'Service temporarily unavailable',
  AppStrings.noInternetConnection: 'No internet connection',
  AppStrings.unknownError: 'An unknown error occurred, please try again later',
  //endregion Api

  //region Error
  AppStrings.errorTitle: 'Error',
  AppStrings.somethingWentWrong: 'Something went wrong, please try again',
  //endregion Error

  //region Actions
  AppStrings.retry: 'Retry',
  AppStrings.cancel: 'Cancel',
  AppStrings.ok: 'OK',
  //endregion Actions

  //region Pagination
  AppStrings.rowsPerPage: 'Rows per page',
  //endregion Pagination

  //region Validation
  AppStrings.passwordLength: 'Password must be between 8 and 12 characters',
  AppStrings.passwordUppercase: 'Password must contain uppercase letter',
  AppStrings.passwordLowercase: 'Password must contain lowercase letter',
  AppStrings.passwordNumber: 'Password must contain one number',
  AppStrings.passwordSpecialChar: 'Password must contain special character',
  //endregion Validation
};
