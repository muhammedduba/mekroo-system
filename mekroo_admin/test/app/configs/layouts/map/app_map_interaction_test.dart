import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/app_map_mode_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_pin_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_scene.dart';

import '../../../../helpers/map_test_host.dart';

Offset _pin(WidgetTester tester, int number) => tester.getCenter(find.byType(AppMapPinLayout).at(number - 1));

/// A free spot of the map, away from pins and overlays.
Offset _free(WidgetTester tester) => tester.getRect(find.byType(AppMapLayout)).center + const Offset(0, 120);

/// The screen position of [point] in global coordinates.
Offset _onScreen(WidgetTester tester, LatLng point) =>
    tester.getTopLeft(find.byType(AppMapLayout)) + mapCamera(tester).latLngToScreenOffset(point);

Future<void> _mouse(WidgetTester tester, Offset from, List<Offset> moves) async {
  final gesture = await tester.startGesture(from, kind: PointerDeviceKind.mouse, buttons: kPrimaryButton);
  for (final move in moves) {
    await gesture.moveBy(move);
    await tester.pump();
  }
  await gesture.up();
  await tester.pump();
}

void main() {
  tearDown(Get.reset);

  for (final mode in [AppMapModeEnum.editable, AppMapModeEnum.adding]) {
    testWidgets('${mode.name}: dragging a pin reports every move at the pointer, without panning', (tester) async {
      final (_, events) = await pumpMap(tester, mode: mode);
      final center = mapCamera(tester).center;
      final start = _pin(tester, 3);

      await _mouse(tester, start, const [Offset(2, 0), Offset(30, 10)]);

      expect(events.moves.map((move) => move.$1), ['p2', 'p2']);
      expect((_onScreen(tester, events.moves.last.$2) - (start + const Offset(32, 10))).distance, lessThan(0.01));
      expect(mapCamera(tester).center, center);
      expect(events.adds, isEmpty);
    });
  }

  testWidgets('read only: dragging a pin moves nothing, not even the map', (tester) async {
    final (_, events) = await pumpMap(tester);
    final center = mapCamera(tester).center;

    await _mouse(tester, _pin(tester, 3), const [Offset(30, 10)]);

    expect(events.moves, isEmpty);
    expect(mapCamera(tester).center, center);
  });

  for (final mode in AppMapModeEnum.values) {
    testWidgets('${mode.name}: a click (4px at most) adds at the click only in add mode', (tester) async {
      final (_, events) = await pumpMap(tester, mode: mode);
      final spot = _free(tester);

      await _mouse(tester, spot, const [Offset(2, 2)]);

      if (mode == AppMapModeEnum.adding) {
        expect(events.adds, hasLength(1));
        expect((_onScreen(tester, events.adds.single) - (spot + const Offset(2, 2))).distance, lessThan(0.01));
      } else {
        expect(events.adds, isEmpty);
      }
    });

    testWidgets('${mode.name}: a drag over 4px pans and adds nothing', (tester) async {
      final (_, events) = await pumpMap(tester, mode: mode);
      final center = mapCamera(tester).center;

      await _mouse(tester, _free(tester), const [Offset(3, 2), Offset(40, 0)]);

      expect(mapCamera(tester).center, isNot(center));
      expect(events.adds, isEmpty);
      expect(events.moves, isEmpty);
    });
  }

  testWidgets('add mode: presses on a pin, a tool or the attribution add nothing', (tester) async {
    final (browser, events) = await pumpMap(tester, mode: AppMapModeEnum.adding);

    await _mouse(tester, _pin(tester, 1), const []);
    await _mouse(tester, tester.getCenter(find.byTooltip(AppStrings.centerCity.tr)), const []);
    await _mouse(tester, tester.getCenter(find.text(AppStrings.attribution.tr)), const []);

    expect(events.adds, isEmpty);
    expect(browser.newTabs, hasLength(1));
  });

  testWidgets('a press on the map label or the hint still starts a pan (only controls are excluded)', (tester) async {
    final (_, events) = await pumpMap(tester, mode: AppMapModeEnum.adding);
    final center = mapCamera(tester).center;

    await _mouse(tester, tester.getCenter(find.text(AppStrings.mapTitle.tr)), const [Offset(-40, 20)]);
    expect(mapCamera(tester).center, isNot(center));

    // A click on the hint (it never catches the pointer) adds there
    await _mouse(tester, tester.getCenter(find.text(AppStrings.mapNoteAdd.tr)), const []);
    expect(events.adds, hasLength(1));
  });

  testWidgets('of two pins at the same place, the later one takes the press', (tester) async {
    final scene = demoScene();
    final point = scene.points.first.point;
    final (_, events) = await pumpMap(
      tester,
      mode: AppMapModeEnum.editable,
      scene: AppMapScene(
        cityId: scene.cityId,
        cityName: scene.cityName,
        cityCenter: scene.cityCenter,
        color: scene.color,
        points: [
          AppMapPoint(id: 'a', name: 'أ', point: point),
          AppMapPoint(id: 'b', name: 'ب', point: point),
        ],
      ),
    );

    await _mouse(tester, _pin(tester, 1), const [Offset(10, 0)]);
    expect(events.moves.single.$1, 'b');
  });

  testWidgets('a secondary-button drag does nothing', (tester) async {
    final (_, events) = await pumpMap(tester, mode: AppMapModeEnum.editable);
    final center = mapCamera(tester).center;

    final gesture = await tester.startGesture(
      _pin(tester, 2),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await gesture.moveBy(const Offset(40, 0));
    await gesture.up();
    await tester.pump();

    expect(events.moves, isEmpty);
    expect(mapCamera(tester).center, center);
  });

  testWidgets('tooltips: the drag hint when pins can move, the name otherwise', (tester) async {
    await pumpMap(tester, mode: AppMapModeEnum.editable);
    expect(find.byTooltip(AppStrings.pinDragHint.trParams({'name': 'الفيض'})), findsOneWidget);
    Get.reset();

    await pumpMap(tester);
    expect(find.byTooltip('الفيض'), findsOneWidget);
  });

  for (final mode in AppMapModeEnum.values) {
    testWidgets('${mode.name}: cursors (map ${mode.cursor}, pins move)', (tester) async {
      await pumpMap(tester, mode: mode);
      final cursors = tester.widgetList<MouseRegion>(find.byType(MouseRegion)).map((region) => region.cursor);

      expect(cursors.where((cursor) => cursor == mode.cursor), isNotEmpty);
      expect(cursors.where((cursor) => cursor == SystemMouseCursors.move), hasLength(7));
      expect(mode.cursor, mode == AppMapModeEnum.adding ? SystemMouseCursors.precise : SystemMouseCursors.grab);
    });
  }
}
