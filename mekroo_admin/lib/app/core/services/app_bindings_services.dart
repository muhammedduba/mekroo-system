import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/core/services/browser/app_browser_service.dart';
import 'package:mekroo_admin/app/core/services/download/app_file_download_service.dart';
import 'package:mekroo_admin/app/core/services/map/app_map_camera_service.dart';
import 'package:mekroo_admin/app/core/services/messages/app_messages_service.dart';
import 'package:mekroo_admin/app/features/cities/design/controller/cities_controller.dart';
import 'package:mekroo_admin/app/features/dashboard/design/controller/dashboard_controller.dart';
import 'package:mekroo_admin/app/features/network/data/repository/network_api_repository.dart';
import 'package:mekroo_admin/app/features/network/data/repository/network_repository.dart';
import 'package:mekroo_admin/app/features/routes/edit/design/controller/route_edit_controller.dart';
import 'package:mekroo_admin/app/features/routes/list/design/controller/routes_controller.dart';
import 'package:mekroo_admin/app/features/settings/design/controller/settings_controller.dart';
import 'package:mekroo_admin/app/features/shell/design/controller/shell_controller.dart';
import 'package:mekroo_admin/app/routes/app_pages.dart';

/// Central DI Service that initializes global dependencies and registers feature bindings.
class AppBindingsServices extends Bindings {
  @override
  void dependencies() {
    /// ***  Core Global Controllers *** ///

    /// Navigation
    Get.put<AppPages>(AppPages(), permanent: true);

    /// Messages (toast & confirmation), file download, and the browser (leave warning, external links)
    Get.put<AppMessagesService>(AppMessagesServiceImpl(Get.find<AppPages>()), permanent: true);
    Get.put<AppFileDownloadService>(AppFileDownloadService(), permanent: true);
    Get.put<AppBrowserService>(AppBrowserService(), permanent: true);

    /// Map tiles: one provider for every map, so they share its HTTP client (and the browser cache)
    if (!Get.isRegistered<TileProvider>()) Get.put<TileProvider>(NetworkTileProvider(), permanent: true);

    /// Network data
    // /api/network: the in-app mock server answers it until the real one is deployed (AppUrls.useMockServer).
    Get.lazyPut<NetworkRepository>(() => NetworkApiRepository(), fenix: true);

    /// Workspace: the network being edited and the screen selection, for the whole session
    Get.put<WorkspaceController>(
      WorkspaceController(
        Get.find<NetworkRepository>(),
        Get.find<AppMessagesService>(),
        Get.find<AppFileDownloadService>(),
      ),
      permanent: true,
    );

    /// Route map view kept between the routes screen and the editor
    Get.put<AppMapCameraService>(AppMapCameraService(Get.find<WorkspaceController>()), permanent: true);

    /// *** Feature DI Bindings *** ///

    /// Shell (sidebar, header, page heading, banners, footer)
    Get.lazyPut<ShellController>(
      () => ShellController(Get.find<AppPages>(), Get.find<WorkspaceController>(), Get.find<AppBrowserService>()),
      fenix: true,
    );

    /// Dashboard (stat cards and network charts)
    Get.lazyPut<DashboardController>(() => DashboardController(Get.find<WorkspaceController>()), fenix: true);

    /// Routes screen (toolbar, route list, map area, summary)
    Get.lazyPut<RoutesController>(
      () => RoutesController(Get.find<WorkspaceController>(), Get.find<AppMapCameraService>()),
      fenix: true,
    );

    /// Route editor (back button, editable map, details form and points)
    Get.lazyPut<RouteEditController>(
      () => RouteEditController(
        Get.find<WorkspaceController>(),
        Get.find<AppMapCameraService>(),
        Get.find<AppBrowserService>(),
      ),
      fenix: true,
    );

    /// Cities screen (table and new-city modal)
    Get.lazyPut<CitiesController>(() => CitiesController(Get.find<WorkspaceController>()), fenix: true);

    /// Trip settings screen (transfer time and export)
    Get.lazyPut<SettingsController>(() => SettingsController(Get.find<WorkspaceController>()), fenix: true);
  }
}
