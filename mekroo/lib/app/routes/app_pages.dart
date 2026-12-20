import 'package:auto_route/auto_route.dart';
import 'package:mekroo/app/configs/animations/app_page_transitions.dart';
import 'package:mekroo/app/configs/animations/app_sheet_route.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';

import 'app_pages.gr.dart';

part 'app_routes.dart';

@AutoRouterConfig(replaceInRouteName: 'Page|Screen,Route')
class AppPages extends RootStackRouter {
  @override
  RouteType get defaultRouteType => const RouteType.material();

  @override
  List<AutoRoute> get routes => [
    /// Splash page route
    AutoRoute(page: SplashRoute.page, path: AppRoutes.splash, initial: true),

    /// Onboarding page route
    AutoRoute(page: OnboardingRoute.page, path: AppRoutes.onboarding),

    /// Welcome page route
    AutoRoute(page: WelcomeRoute.page, path: AppRoutes.welcome),

    /// Home map page route
    AutoRoute(page: HomeMapRoute.page, path: AppRoutes.home),

    /// Home search & directions page route (rises and sharpens over the map)
    CustomRoute(
      page: HomeSearchRoute.page,
      path: AppRoutes.homeSearch,
      transitionsBuilder: AppRevealTransitions.rise,
      duration: const Duration(milliseconds: AppConstants.duration400),
      reverseDuration: const Duration(milliseconds: AppConstants.duration250),
    ),

    /// Info (details) sheet over the map
    CustomRoute(
      page: InfoDetailsRoute.page,
      path: AppRoutes.info,
      customRouteBuilder: AppSheetRoute.builder(),
    ),

    /// Send a suggestion sheet, stacked over the details sheet
    CustomRoute(
      page: InfoSuggestionRoute.page,
      path: AppRoutes.infoSuggestion,
      customRouteBuilder: AppSheetRoute.builder(depth: 1),
    ),
  ];
}
