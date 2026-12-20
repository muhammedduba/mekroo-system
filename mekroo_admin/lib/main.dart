import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mekroo_admin/app.dart';
import 'package:mekroo_admin/app/configs/constant/app_urls.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/core/api/api_provider.dart';
import 'package:mekroo_admin/app/core/api/mock/mock_server_interceptor.dart';
import 'package:mekroo_admin/app/core/services/app_bindings_services.dart';
import 'package:mekroo_admin/app/core/services/browser/app_browser_service.dart';

Future<void> main() async {
  /// Ensures Flutter engine is initialized before using plugins or services.
  WidgetsFlutterBinding.ensureInitialized();

  /// Clean URLs (/routes/edit instead of /#/routes/edit)
  usePathUrlStrategy();

  /// Fonts are bundled under assets/google_fonts: never fetch them, and load them before the first frame
  GoogleFonts.config.allowRuntimeFetching = false;
  await GoogleFonts.pendingFonts([
    AppTextStyle.light(AppTextStyle.body.fontSize!),
    AppTextStyle.body,
    AppTextStyle.medium(AppTextStyle.body.fontSize!),
    AppTextStyle.semiBold(AppTextStyle.body.fontSize!),
    AppTextStyle.bold(AppTextStyle.body.fontSize!),
    AppTextStyle.eyebrow10,
    AppTextStyle.code600_10,
  ]);

  /// Until /api/network is deployed, a mock server in the app answers it (AppUrls.useMockServer)
  if (AppUrls.useMockServer) ApiProvider.useInterceptor(MockServerInterceptor());

  /// Init Global Bindings
  AppBindingsServices().dependencies();

  /// An unknown address (or a trailing slash) is replaced before the router reads it, so its
  /// redirect leaves no history entry that Back would return to
  final browser = Get.find<AppBrowserService>();
  final address = WorkspaceTabEnum.knownPathOf(browser.address);
  if (address != browser.address) browser.replaceAddress(address);

  runApp(const App());
}
