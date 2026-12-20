import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/constant/app_urls.dart';
import 'package:mekroo_admin/app/configs/enums/app_map_mode_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/app_pressable_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

import '../../../../helpers/map_test_host.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('no banner while tiles load fine', (tester) async {
    await pumpMap(tester);
    expect(find.text(AppStrings.mapTilesError.tr), findsNothing);
  });

  testWidgets('a failed tile shows the error banner, 70px down and 15px from both sides', (tester) async {
    await pumpMap(tester, tileProvider: FailingTileProvider());
    await tester.pump();

    final banner = find.ancestor(
      of: find.text(AppStrings.mapTilesError.tr),
      matching: find.byWidgetPredicate((widget) => widget is Container && widget.color == AppColors.mapErrorBackground),
    );
    final map = tester.getRect(find.byType(AppMapLayout));
    final rect = tester.getRect(banner);
    expect(rect.top - map.top, 70);
    expect(rect.left - map.left, 15);
    expect(map.right - rect.right, 15);

    // It stays (the original never clears it)
    await tester.pump(const Duration(seconds: 2));
    expect(banner, findsOneWidget);
  });

  testWidgets('the banner is drawn over the tools, like the DOM order: a press there is a press on the map', (
    tester,
  ) async {
    await pumpMap(tester, tileProvider: FailingTileProvider());
    await tester.pump();
    final zoomOut = tester.getRect(find.byTooltip(AppStrings.zoomOut.tr));
    final banner = tester.getRect(
      find.ancestor(
        of: find.text(AppStrings.mapTilesError.tr),
        matching: find.byWidgetPredicate(
          (widget) => widget is Container && widget.color == AppColors.mapErrorBackground,
        ),
      ),
    );
    // The lower part of "تصغير", under the banner (70px down, the button ends at 92)
    expect(banner.top, lessThan(zoomOut.bottom));
    final covered = Offset(zoomOut.center.dx, (banner.top + zoomOut.bottom) / 2);
    final zoom = mapCamera(tester).zoom;

    await tester.tapAt(covered);
    await tester.pumpAndSettle();
    expect(mapCamera(tester).zoom, zoom, reason: 'the covered zoom-out button must not get the press');

    // A drag that starts on the banner pans the map
    final center = mapCamera(tester).center;
    await tester.dragFrom(covered, const Offset(100, 0));
    await tester.pumpAndSettle();
    expect(mapCamera(tester).center, isNot(center));
  });

  for (final mode in AppMapModeEnum.values) {
    testWidgets('${mode.name}: the hint says what the pointer does', (tester) async {
      await pumpMap(tester, mode: mode);
      expect(find.text(mode.noteKey.tr), findsOneWidget);
    });
  }

  testWidgets('the attribution opens the OpenStreetMap copyright page in a new tab', (tester) async {
    final (browser, _) = await pumpMap(tester);

    await tester.tap(find.text(AppStrings.attribution.tr));

    expect(browser.newTabs, [AppUrls.mapAttribution]);
  });

  testWidgets('the tools are named buttons reached with Tab and pressed with Enter', (tester) async {
    await pumpMap(tester);

    String? focused() => FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<AppPressableLayout>()
        ?.semanticsLabel;

    final visited = <String?>[];
    for (var i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      visited.add(focused());
    }
    expect(visited, [AppStrings.zoomIn.tr, AppStrings.zoomOut.tr, AppStrings.centerCity.tr, AppStrings.attribution.tr]);

    // Back to "تكبير", then Enter
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    }
    await tester.pump();
    expect(focused(), AppStrings.zoomIn.tr);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(mapCamera(tester).zoom, 15);
  });

  testWidgets('a failed tile is requested again when its view comes back (009 FR-026)', (tester) async {
    final provider = _CountingFailingTileProvider();
    await pumpMap(tester, tileProvider: provider);
    await tester.pump();
    expect(provider.requests.values, everyElement(1));

    // 400px aside: the tiles of one edge leave the view but stay in the kept margin, then come back. Without
    // the eviction, a failed tile kept in the margin would never be asked for again.
    final controller = tester.widget<FlutterMap>(find.byType(FlutterMap)).mapController!;
    final start = controller.camera.center;
    controller.move(controller.camera.screenOffsetToLatLng(const Offset(400 + 400, 300)), controller.camera.zoom);
    await tester.pump();
    await tester.pump();
    controller.move(start, controller.camera.zoom);
    await tester.pump();
    await tester.pump();

    expect(provider.requests.values.where((count) => count >= 2), isNotEmpty);
  });
}

/// Failing tiles that count their requests by `z/x/y`.
class _CountingFailingTileProvider extends FailingTileProvider {
  final Map<String, int> requests = {};

  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    final key = '${coordinates.z}/${coordinates.x}/${coordinates.y}';
    requests[key] = (requests[key] ?? 0) + 1;
    return super.getImage(coordinates, options);
  }
}
