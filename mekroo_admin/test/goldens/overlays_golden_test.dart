@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/core/error/app_failures.dart';

import '../helpers/golden_helpers.dart';
import '../helpers/pump_app.dart';

/// The overlays and states at 650 and 1600 (contracts §5): both modals, the confirmation, the phone preview, the
/// error banner and a toast, after their motion settled.
void main() {
  setUpAll(loadGoldenFonts);
  tearDown(Get.reset);

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  Future<void> match(String name, double width) =>
      expectLater(find.byType(App), matchesGoldenFile(goldenFile(name, width)));

  for (final width in kGoldenOverlayWidths) {
    final w = width.toInt();

    testWidgets('new-route modal at $w', (tester) async {
      await pumpGolden(tester, path: '/routes', width: width, height: kGoldenOverlayHeight);
      await tapAndSettle(tester, find.text(AppStrings.newRoute.tr));
      await match('new_route_modal', width);
    });

    testWidgets('new-city modal at $w', (tester) async {
      await pumpGolden(tester, path: '/cities', width: width, height: kGoldenOverlayHeight);
      await tapAndSettle(tester, find.text(AppStrings.addCity.tr));
      await match('new_city_modal', width);
    });

    testWidgets('confirmation at $w', (tester) async {
      await pumpGolden(tester, path: '/routes/edit', width: width, height: kGoldenOverlayHeight);
      await tapAndSettle(tester, find.byTooltip(AppStrings.deleteRoute.tr));
      await match('confirmation', width);
    });

    testWidgets('phone preview at $w', (tester) async {
      await pumpGolden(tester, path: '/routes', width: width, height: kGoldenOverlayHeight);
      await tapAndSettle(tester, find.text(AppStrings.preview.tr));
      await match('phone_preview', width);
    });

    testWidgets('error banner at $w', (tester) async {
      await pumpShellAt(
        tester,
        width: width,
        height: kGoldenOverlayHeight,
        disableAnimations: true,
        // The server's own Arabic message (translations are not registered yet when the harness is configured)
        configure: (harness) => harness.repository.failure = UnauthorizedFailure(message: 'يرجى تسجيل الدخول'),
      );
      await tester.pumpAndSettle();
      await match('error_banner', width);
    });

    testWidgets('toast at $w', (tester) async {
      await pumpGolden(tester, path: '/cities', width: width, height: kGoldenOverlayHeight);
      // Aleppo has routes: the guard toast
      await tapAndSettle(tester, find.byTooltip(AppStrings.deleteCity.tr));
      await match('toast', width);
      await tester.pump(const Duration(milliseconds: AppConstants.toastDuration));
      await tester.pumpAndSettle();
    });
  }
}
