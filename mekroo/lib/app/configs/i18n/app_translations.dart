import 'dart:ui';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/storage/app_preference_storage.dart';
import 'translations/ar_sa_translations.dart';
import 'translations/en_us_translations.dart';

class AppTranslations extends Translations {
  static const String arabicLang = 'ar';
  static const String arabicCountry = 'SA';
  static const String arabicLocale = '${arabicLang}_$arabicCountry';

  static const String englishLang = 'en';
  static const String englishCountry = 'US';
  static const String englishLocale = '${englishLang}_$englishCountry';

  /// Arabic is the default language of the app.
  static const String defaultLocale = arabicLocale;

  static const Locale fallbackLocale = Locale(arabicLang, arabicCountry);
  static const List<Locale> supportedLocales = [
    Locale(arabicLang, arabicCountry),
    Locale(englishLang, englishCountry),
  ];

  @override
  Map<String, Map<String, String>> get keys => {
        arabicLocale: arSA,
        englishLocale: enUS,
      };

  static Locale getAppLocale() {
    final String locale = AppPreferenceStorage.getLanguage() ?? defaultLocale;
    return _getLocale(locale);
  }

  static Future<void> changeLocale(String locale) async {
    await AppPreferenceStorage.saveLanguage(locale);
    return Get.updateLocale(_getLocale(locale));
  }

  static Locale _getLocale(String locale) {
    final parts = locale.split('_');
    return Locale(
      parts.first,
      parts.length > 1 ? parts.last : '',
    );
  }
}
