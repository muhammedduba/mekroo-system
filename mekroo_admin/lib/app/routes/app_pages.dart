import 'package:auto_route/auto_route.dart';

import 'app_pages.gr.dart';

part 'app_routes.dart';

@AutoRouterConfig(replaceInRouteName: 'Page|Screen,Route')
class AppPages extends RootStackRouter {
  @override
  RouteType get defaultRouteType => const RouteType.material();

  /// The shell screens, in the [WorkspaceTabEnum] order (the tabs index is the enum index).
  static final List<PageRouteInfo> shellTabs = [
    const DashboardRoute(),
    const RoutesRoute(),
    const RouteEditRoute(),
    const CitiesRoute(),
    const SettingsRoute(),
  ];

  @override
  List<AutoRoute> get routes => [
    /// The frame (sidebar, header, heading, banners, footer) with one address per screen
    AutoRoute(
      page: ShellRoute.page,
      path: AppRoutes.home,
      initial: true,
      children: [
        AutoRoute(page: DashboardRoute.page, path: AppRoutes.dashboard),
        AutoRoute(page: RoutesRoute.page, path: AppRoutes.routes),
        AutoRoute(page: RouteEditRoute.page, path: AppRoutes.routeEdit),
        AutoRoute(page: CitiesRoute.page, path: AppRoutes.cities),
        AutoRoute(page: SettingsRoute.page, path: AppRoutes.settings),
      ],
    ),

    /// Unknown URLs land on the dashboard
    RedirectRoute(path: AppRoutes.any, redirectTo: AppRoutes.home),
  ];
}
