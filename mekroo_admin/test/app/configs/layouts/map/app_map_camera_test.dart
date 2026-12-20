import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_layout.dart';

import '../../../../helpers/map_test_host.dart';

const _damascus = LatLng(33.5138, 36.2765);
const _aleppo = LatLng(36.205, 37.138);

Offset _free(WidgetTester tester) => tester.getRect(find.byType(AppMapLayout)).center + const Offset(0, 120);

/// Clicks a tool, then lets the glide take its first frame (it starts ticking on the next frame).
Future<void> _tool(WidgetTester tester, String titleKey) async {
  await tester.tap(find.byTooltip(titleKey.tr));
  await tester.pump();
}

Future<void> _pan(WidgetTester tester, Offset by) async {
  final gesture = await tester.startGesture(_free(tester), kind: PointerDeviceKind.mouse, buttons: kPrimaryButton);
  await gesture.moveBy(by);
  await gesture.up();
  await tester.pump();
}

void main() {
  tearDown(Get.reset);

  testWidgets('a drag pans by exactly the pointer distance', (tester) async {
    await pumpMap(tester);
    final before = mapCamera(tester).projectAtZoom(mapCamera(tester).center);

    await _pan(tester, const Offset(-100, 0));

    final after = mapCamera(tester).projectAtZoom(mapCamera(tester).center);
    expect(after.dx - before.dx, closeTo(100, 1e-6));
    expect(after.dy - before.dy, closeTo(0, 1e-6));
    expect(mapCamera(tester).zoom, 14);
  });

  testWidgets('zoom in glides to 15 and lands exactly on it', (tester) async {
    final (_, events) = await pumpMap(tester);

    await _tool(tester, AppStrings.zoomIn);
    await tester.pump(const Duration(milliseconds: 150));
    expect(mapCamera(tester).zoom, inExclusiveRange(14, 15));

    await tester.pump(const Duration(milliseconds: 200));
    expect(mapCamera(tester).zoom, 15);
    expect(mapCamera(tester).center, _aleppo);
    expect(events.cameras.last.$2, 15);
  });

  testWidgets('two quick clicks add up', (tester) async {
    await pumpMap(tester);

    await _tool(tester, AppStrings.zoomIn);
    await tester.pump(const Duration(milliseconds: 60));
    await _tool(tester, AppStrings.zoomIn);
    await tester.pumpAndSettle();

    expect(mapCamera(tester).zoom, 16);
  });

  testWidgets('the zoom stays between 5 and 18', (tester) async {
    await pumpMap(tester, initialZoom: 18);
    await _tool(tester, AppStrings.zoomIn);
    await tester.pumpAndSettle();
    expect(mapCamera(tester).zoom, 18);
    Get.reset();

    await pumpMap(tester, initialZoom: 5, scene: demoScene(cityId: 'other'));
    await _tool(tester, AppStrings.zoomOut);
    await tester.pumpAndSettle();
    expect(mapCamera(tester).zoom, 5);
  });

  testWidgets('"توسيط المدينة" and a focus change glide back to the city at zoom 14', (tester) async {
    await pumpMap(tester);
    await _pan(tester, const Offset(60, -30));
    await _tool(tester, AppStrings.zoomIn);
    await tester.pumpAndSettle();

    await _tool(tester, AppStrings.centerCity);
    await tester.pump(const Duration(milliseconds: 100));
    expect(mapCamera(tester).center, isNot(_aleppo));
    await tester.pumpAndSettle();
    expect(mapCamera(tester).center, _aleppo);
    expect(mapCamera(tester).zoom, 14);

    await _pan(tester, const Offset(60, -30));
    await pumpMap(tester, focus: 1);
    await tester.pumpAndSettle();
    expect(mapCamera(tester).center, _aleppo);
  });

  testWidgets('another city far away: the camera jumps there at once', (tester) async {
    await pumpMap(tester);

    await pumpMap(
      tester,
      scene: demoScene(cityId: 'damascus', center: _damascus),
    );
    await tester.pump();

    expect(mapCamera(tester).center, _damascus);
    expect(mapCamera(tester).zoom, 14);
  });

  testWidgets('with reduced motion the tools are instant', (tester) async {
    await pumpMap(tester, disableAnimations: true);

    await _tool(tester, AppStrings.zoomIn);
    await tester.pump();

    expect(mapCamera(tester).zoom, 15);
  });

  testWidgets('a press on the map stops a glide where it is', (tester) async {
    await pumpMap(tester);

    await _tool(tester, AppStrings.zoomIn);
    await tester.pump(const Duration(milliseconds: 100));
    final gesture = await tester.startGesture(_free(tester), kind: PointerDeviceKind.mouse, buttons: kPrimaryButton);
    final zoom = mapCamera(tester).zoom;
    await tester.pump(const Duration(milliseconds: 400));

    expect(zoom, inExclusiveRange(14, 15));
    expect(mapCamera(tester).zoom, zoom);
    await gesture.up();
  });

  testWidgets('a new route keeps the tiles (no tile layer rebuild)', (tester) async {
    await pumpMap(tester);
    final tiles = tester.state(find.byType(TileLayer));

    await pumpMap(tester, scene: demoScene(points: 3));

    expect(tester.state(find.byType(TileLayer)), same(tiles));
  });

  group('inside a scrolling page', () {
    late ScrollController page;

    Widget host(Widget map) => SingleChildScrollView(
      controller: page,
      child: Column(
        children: [
          SizedBox(width: 800, height: 600, child: map),
          const SizedBox(height: 2000),
        ],
      ),
    );

    setUp(() => page = ScrollController());

    testWidgets('the mouse wheel scrolls the page and never zooms the map', (tester) async {
      await pumpMap(tester, wrap: host);
      final pointer = TestPointer(1, PointerDeviceKind.mouse);

      await tester.sendEventToBinding(pointer.hover(_free(tester)));
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, 100)));
      await tester.pumpAndSettle();

      expect(page.offset, 100);
      expect(mapCamera(tester).zoom, 14);
    });

    testWidgets('a touch drag pans the map and leaves the page where it is', (tester) async {
      await pumpMap(tester, wrap: host);
      final center = mapCamera(tester).center;

      await tester.dragFrom(_free(tester), const Offset(0, -200));
      await tester.pumpAndSettle();

      expect(page.offset, 0);
      expect(mapCamera(tester).center, isNot(center));
    });
  });
}
