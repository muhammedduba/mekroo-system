import 'package:mekroo_admin/app/configs/constant/app_strings.dart';

/// Screens of the original `tab` state, in the order of the shell tabs.
enum WorkspaceTabEnum {
  dashboard(
    path: '/',
    breadcrumbKey: AppStrings.navDashboard,
    titleKey: AppStrings.headingDashboardTitle,
    subtitleKey: AppStrings.headingDashboardSubtitle,
  ),
  routes(
    path: '/routes',
    breadcrumbKey: AppStrings.navRoutes,
    titleKey: AppStrings.headingRoutesTitle,
    subtitleKey: AppStrings.headingRoutesSubtitle,
  ),
  edit(
    path: '/routes/edit',
    breadcrumbKey: AppStrings.screenEdit,
    titleKey: AppStrings.headingEditTitle,
    subtitleKey: AppStrings.headingEditSubtitle,
  ),
  cities(
    path: '/cities',
    breadcrumbKey: AppStrings.navCities,
    titleKey: AppStrings.headingCitiesTitle,
    subtitleKey: AppStrings.headingCitiesSubtitle,
  ),
  settings(
    path: '/settings',
    breadcrumbKey: AppStrings.navSettings,
    titleKey: AppStrings.headingSettingsTitle,
    subtitleKey: AppStrings.headingSettingsSubtitle,
  );

  const WorkspaceTabEnum({
    required this.path,
    required this.breadcrumbKey,
    required this.titleKey,
    required this.subtitleKey,
  });

  /// Address of the screen.
  final String path;

  /// Last breadcrumb item, page title and subtitle (AppStrings keys).
  final String breadcrumbKey;
  final String titleKey;
  final String subtitleKey;

  /// Sidebar items, in the original order.
  static const List<WorkspaceTabEnum> navItems = [dashboard, routes, cities, settings];

  /// Sidebar item highlighted for this screen: the edit screen keeps "المسارات" active.
  WorkspaceTabEnum get navTab => this == edit ? routes : this;

  /// Screen of an address; unknown addresses show the dashboard.
  static WorkspaceTabEnum fromPath(String path) {
    return values.firstWhere((tab) => tab.path == knownPathOf(path), orElse: () => dashboard);
  }

  /// The screen address an address stands for: itself, without a trailing slash, or `/` when unknown.
  static String knownPathOf(String path) {
    final trimmed = path.length > 1 && path.endsWith('/') ? path.substring(0, path.length - 1) : path;
    return values.any((tab) => tab.path == trimmed) ? trimmed : dashboard.path;
  }
}
