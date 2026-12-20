import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/i18n/app_translations.dart';
import 'package:mekroo_admin/app/configs/layouts/app_css_line_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/configs/theme/app_theme.dart';
import 'package:mekroo_admin/app.dart';
import 'package:mekroo_admin/app/core/services/app_bindings_services.dart';
import 'package:mekroo_admin/app/core/services/browser/app_browser_service.dart';
import 'package:mekroo_admin/app/core/services/download/app_file_download_service.dart';
import 'package:mekroo_admin/app/features/network/data/repository/network_fake_repository.dart';
import 'package:mekroo_admin/app/features/network/data/repository/network_repository.dart';
import 'package:flutter_map/flutter_map.dart';

import 'fake_browser_service.dart';
import 'fake_download_service.dart';
import 'map_test_host.dart';

/// The four widths every screen is tested at (Constitution VII).
const List<double> kParityWidths = [650, 1000, 1200, 1550];

/// Viewport height used with [kParityWidths].
const double kTestHeight = 900;

/// Sizes the test view like a browser viewport of [width] CSS px.
void setViewport(WidgetTester tester, double width, {double height = kTestHeight}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.reset);
}

/// Pumps [child] inside the app chrome (ar_SA, RTL, theme, BotToast) at [width].
Future<void> pumpAtWidth(
  WidgetTester tester,
  Widget child, {
  double width = 1550,
  double height = kTestHeight,
  bool disableAnimations = false,
}) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  setViewport(tester, width, height: height);

  await tester.pumpWidget(
    GetMaterialApp(
      theme: AppTheme.lightTheme,
      translations: AppTranslations(),
      locale: AppTranslations.fallbackLocale,
      fallbackLocale: AppTranslations.fallbackLocale,
      supportedLocales: AppTranslations.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: BotToastInit(),
      navigatorObservers: [BotToastNavigatorObserver()],
      home: MediaQuery(
        data: MediaQueryData(
          size: Size(width, height),
          disableAnimations: disableAnimations,
          textScaler: TextScaler.noScaling,
        ),
        child: Scaffold(body: Center(child: child)),
      ),
    ),
  );
  await tester.pump();
}

/// Settles the real app: first frames, then the workspace load through the demo data source (it has latency).
Future<void> settleApp(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: AppConstants.duration400));
  await tester.pumpAndSettle();
}

/// Loads the bundled fonts like `main.dart` does before the first frame. Call it from `setUpAll` in tests that
/// measure text widths (table columns): a weight not loaded yet is measured with the test font.
Future<void> preloadAppFonts() async {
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
}

/// Test doubles of the real app started by [pumpShellAt].
class ShellHarness {
  ShellHarness({Duration latency = Duration.zero}) : repository = NetworkFakeRepository(latency: latency);

  final NetworkFakeRepository repository;
  final browser = FakeBrowserService();
  final downloads = FakeDownloadService();

  /// Registers the doubles before the app bindings, which then keep them.
  void register() {
    Get.put<NetworkRepository>(repository, permanent: true);
    Get.put<AppBrowserService>(browser, permanent: true);
    Get.put<AppFileDownloadService>(downloads, permanent: true);
    // Offline map tiles: screens with a map never reach the network in tests
    Get.put<TileProvider>(PendingTileProvider(), permanent: true);
    AppBindingsServices().dependencies();
  }
}

/// Boots the real app at the address [path] and [width], with a data source answering after [latency]
/// (none by default), a fake browser and fake downloads. [configure] runs before the app starts
/// (seed or fail the data source).
Future<ShellHarness> pumpShellAt(
  WidgetTester tester, {
  String path = '/',
  double width = 1550,
  double height = kTestHeight,
  bool disableAnimations = false,
  Duration latency = Duration.zero,
  void Function(ShellHarness harness)? configure,
}) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  setViewport(tester, width, height: height);

  final dispatcher = tester.binding.platformDispatcher;
  dispatcher.defaultRouteNameTestValue = path;
  addTearDown(dispatcher.clearDefaultRouteNameTestValue);
  if (disableAnimations) {
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
  }

  final harness = ShellHarness(latency: latency);
  configure?.call(harness);
  harness.register();

  await tester.pumpWidget(const App());
  await settleApp(tester);
  return harness;
}

/// The box of a text as the browser draws its element: the [AppCssLineLayout] around it when its CSS line
/// height is fractional (the text itself sits on Flutter's whole-pixel line inside), else the text.
Rect cssTextRect(WidgetTester tester, Finder text) {
  final line = find.ancestor(of: text, matching: find.byType(AppCssLineLayout));
  return tester.getRect(line.evaluate().isEmpty ? text : line.first);
}
