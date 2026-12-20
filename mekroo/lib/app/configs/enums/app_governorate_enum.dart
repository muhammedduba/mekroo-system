import 'package:latlong2/latlong.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';

/// Syrian governorates with the point the map opens on (the governorate seat).
enum AppGovernorateEnum {
  aleppo(AppStrings.cityAleppo, LatLng(36.2021, 37.1343)),
  damascus(AppStrings.cityDamascus, LatLng(33.5138, 36.2765)),
  rifDimashq(AppStrings.cityRifDimashq, LatLng(33.5711, 36.4028)),
  homs(AppStrings.cityHoms, LatLng(34.7324, 36.7137)),
  hama(AppStrings.cityHama, LatLng(35.1318, 36.7578)),
  latakia(AppStrings.cityLatakia, LatLng(35.5317, 35.7901)),
  tartus(AppStrings.cityTartus, LatLng(34.8890, 35.8866)),
  idlib(AppStrings.cityIdlib, LatLng(35.9306, 36.6339)),
  daraa(AppStrings.cityDaraa, LatLng(32.6189, 36.1021)),
  asSuwayda(AppStrings.cityAsSuwayda, LatLng(32.7090, 36.5695)),
  quneitra(AppStrings.cityQuneitra, LatLng(33.1256, 35.8243)),
  deirEzZor(AppStrings.cityDeirEzZor, LatLng(35.3359, 40.1408)),
  raqqa(AppStrings.cityRaqqa, LatLng(35.9594, 39.0079)),
  alHasakah(AppStrings.cityAlHasakah, LatLng(36.5024, 40.7477));

  const AppGovernorateEnum(this.nameKey, this.center);

  /// Translation key of the governorate name.
  final String nameKey;

  final LatLng center;

  /// Governorate saved for [nameKey], Aleppo when unknown.
  static AppGovernorateEnum fromKey(String? nameKey) {
    return values.firstWhere(
      (governorate) => governorate.nameKey == nameKey,
      orElse: () => aleppo,
    );
  }
}
