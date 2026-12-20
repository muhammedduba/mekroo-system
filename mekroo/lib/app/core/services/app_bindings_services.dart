import 'package:get/get.dart';
import 'package:mekroo/app/core/controller/network/network_controller.dart';
import 'package:mekroo/app/core/controller/theme/theme_controller.dart';
import 'package:mekroo/app/core/services/location/app_location_service.dart';
import 'package:mekroo/app/features/home/data/repository/home_fake_repository.dart';
import 'package:mekroo/app/features/home/data/repository/home_repository.dart';
import 'package:mekroo/app/features/home/map/design/controller/home_map_controller.dart';
import 'package:mekroo/app/features/home/search/design/controller/home_search_controller.dart';
import 'package:mekroo/app/features/info/data/repository/info_fake_repository.dart';
import 'package:mekroo/app/features/info/data/repository/info_repository.dart';
import 'package:mekroo/app/features/info/details/design/controller/info_details_controller.dart';
import 'package:mekroo/app/features/info/suggestion/design/controller/info_suggestion_controller.dart';
import 'package:mekroo/app/features/onboarding/design/controller/onboarding_controller.dart';
import 'package:mekroo/app/features/splash/design/controller/splash_controller.dart';
import 'package:mekroo/app/features/welcome/design/controller/welcome_controller.dart';
import 'package:mekroo/app/routes/app_pages.dart';

/// Central DI Service that initializes global dependencies and registers feature bindings.
class AppBindingsServices extends Bindings {
  @override
  void dependencies() {
    /// ***  Core Global Controllers *** ///

    /// Network
    Get.put<NetworkController>(NetworkController(), permanent: true);

    /// Theme
    Get.put<ThemeController>(ThemeController(), permanent: true);

    /// Navigation
    Get.put<AppPages>(AppPages(), permanent: true);

    /// *** Feature DI Bindings *** ///

    /// Splash page
    Get.lazyPut<SplashController>(
      () => SplashController(Get.find<AppPages>()),
      fenix: true,
    );

    /// On Boarding
    Get.lazyPut<OnboardingController>(
      () => OnboardingController(Get.find<AppPages>()),
      fenix: true,
    );

    /// Welcome
    Get.lazyPut<WelcomeController>(
      () => WelcomeController(Get.find<AppPages>()),
      fenix: true,
    );

    /// Location
    Get.lazyPut<AppLocationService>(
      () => AppLocationService(),
      fenix: true,
    );

    /// Home data
    // TODO(backend): register the API implementation of HomeRepository instead of the fake one.
    Get.lazyPut<HomeRepository>(
      () => HomeFakeRepository(),
      fenix: true,
    );

    /// Home map
    Get.lazyPut<HomeMapController>(
      () => HomeMapController(
        Get.find<AppPages>(),
        Get.find<HomeRepository>(),
        Get.find<AppLocationService>(),
      ),
      fenix: true,
    );

    /// Home search & directions
    Get.lazyPut<HomeSearchController>(
      () => HomeSearchController(
        Get.find<AppPages>(),
        Get.find<HomeRepository>(),
        Get.find<AppLocationService>(),
      ),
      fenix: true,
    );

    /// Info data
    // TODO(backend): register the API implementation of InfoRepository instead of the fake one.
    Get.lazyPut<InfoRepository>(
      () => InfoFakeRepository(),
      fenix: true,
    );

    /// Info details
    Get.lazyPut<InfoDetailsController>(
      () => InfoDetailsController(Get.find<AppPages>()),
      fenix: true,
    );

    /// Info suggestion
    Get.lazyPut<InfoSuggestionController>(
      () => InfoSuggestionController(Get.find<AppPages>(), Get.find<InfoRepository>()),
      fenix: true,
    );
  }
}
