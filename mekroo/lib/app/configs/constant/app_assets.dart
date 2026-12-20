abstract class AppAssets {
  static const String _assets = 'assets';

  ///region Subfolder assets
  // static const String _icons = '$_assets/icons';
  static const String _images = '$_assets/images';
  // static const String _svgs = '$_assets/svgs';

  ///region Icons

  ///region Image
  static const String splashFloor = '$_images/splash_floor.png';
  static const String splashVan = '$_images/splash_van.png';
  static const String splashVanShadow = '$_images/splash_van_shadow.png';
  static const String onboardingVan = '$_images/onboarding_van.png';
  static const String welcomeVan = '$_images/welcome_van.png';

  /// Data of the in-app mock server (lines and stations of every governorate).
  static const String mockGovernorateLines = '$_assets/mock/governorate_lines.json';
  static const String syriaFlag = '$_images/syria_flag.png';
  static const String syriaEmblem = '$_images/syria_emblem.png';

  ///region Map
  /// OpenFreeMap "positron" style with Arabic first labels.
  static const String mapStyle = '$_assets/map/map_style.json';

  ///region Svgs
}
