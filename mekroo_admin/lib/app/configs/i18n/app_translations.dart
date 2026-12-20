import 'dart:ui';

import 'package:get/get.dart';

import 'translations/ar_sa_translations.dart';

/// Arabic (Saudi Arabia) is the only language: the original dashboard has no other.
class AppTranslations extends Translations {
  static const String arabicLang = 'ar';
  static const String arabicCountry = 'SA';
  static const String arabicLocale = '${arabicLang}_$arabicCountry';

  static const Locale fallbackLocale = Locale(arabicLang, arabicCountry);
  static const List<Locale> supportedLocales = [fallbackLocale];

  @override
  Map<String, Map<String, String>> get keys => {arabicLocale: arSA};

  static Locale getAppLocale() => fallbackLocale;
}
