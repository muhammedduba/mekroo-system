import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_pin_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_scene.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

import '../../../../helpers/map_test_host.dart';

Rect _rect(WidgetTester tester, Finder finder) => tester.getRect(finder);

/// The box decorated with [color] around the text [text] (a pressable or overlay container).
Rect _box(WidgetTester tester, String text, Color color) {
  final box = find.ancestor(
    of: find.text(text),
    matching: find.byWidgetPredicate(
      (widget) => widget is Container && (widget.color ?? (widget.decoration as BoxDecoration?)?.color) == color,
    ),
  );
  return tester.getRect(box.first);
}

void main() {
  tearDown(Get.reset);

  testWidgets('pins sit where the original project() puts them, numbered from the origin', (tester) async {
    await pumpMap(tester);
    final scene = demoScene();
    final map = _rect(tester, find.byType(AppMapLayout));
    final center = project(scene.cityCenter, mapDefaultZoom);

    final pins = find.byType(AppMapPinLayout);
    expect(pins, findsNWidgets(7));
    for (var i = 0; i < 7; i++) {
      final expected = project(scene.points[i].point, mapDefaultZoom) - center + map.center;
      final actual = tester.getCenter(pins.at(i));
      expect((actual - expected).distance, lessThan(1), reason: 'pin ${i + 1}');
      expect(tester.widget<AppMapPinLayout>(pins.at(i)).number, i + 1);
      expect(tester.getSize(pins.at(i)), const Size(24, 24));
    }
  });

  testWidgets('only the first and the last pin carry their name', (tester) async {
    await pumpMap(tester);
    final labels = tester.widgetList<AppMapPinLayout>(find.byType(AppMapPinLayout)).map((pin) => pin.label).toList();

    expect(labels.first, 'ساحة الجامعة');
    expect(labels.last, 'مشفى الرازي');
    expect(labels.sublist(1, 6), everyElement(isNull));

    // Its bottom is 21px above the pin center, centered over it
    final label = _rect(tester, find.ancestor(of: find.text('ساحة الجامعة'), matching: find.byType(Container)).first);
    final pin = tester.getCenter(find.byType(AppMapPinLayout).first);
    expect(label.bottom, closeTo(pin.dy - 21, 0.01));
    expect(label.center.dx, closeTo(pin.dx, 0.01));
  });

  testWidgets('one point: one pin, one label, no line', (tester) async {
    await pumpMap(tester, scene: demoScene(points: 1));

    expect(find.byType(AppMapPinLayout), findsOneWidget);
    expect(find.text('ساحة الجامعة'), findsOneWidget);
    expect(find.byType(PolylineLayer), findsNothing);
  });

  testWidgets('no route: no line and no pins', (tester) async {
    final city = demoScene();
    await pumpMap(
      tester,
      scene: AppMapScene(cityId: city.cityId, cityName: city.cityName, cityCenter: city.cityCenter),
    );

    expect(find.byType(PolylineLayer), findsNothing);
    expect(find.byType(AppMapPinLayout), findsNothing);
    expect(find.text('حلب'), findsOneWidget);
  });

  testWidgets('the line: white 9px casing under the 5px route color, round joins, flat ends', (tester) async {
    await pumpMap(tester);
    final scene = demoScene();
    final layer = tester.widget<PolylineLayer>(find.byType(PolylineLayer));

    expect(layer.polylines.map((line) => (line.color, line.strokeWidth)), [(AppColors.white, 9.0), (scene.color, 5.0)]);
    for (final line in layer.polylines) {
      expect(line.points, scene.points.map((p) => p.point).toList());
      expect(line.strokeJoin, StrokeJoin.round);
      expect(line.strokeCap, StrokeCap.butt);
    }
  });

  testWidgets('overlays at their CSS positions', (tester) async {
    await pumpMap(tester);
    final map = _rect(tester, find.byType(AppMapLayout));

    final label = _box(tester, AppStrings.mapTitle.tr, AppColors.white);
    expect(label.top - map.top, 18);
    expect(map.right - label.right, 17);

    final tools = [
      for (final title in [AppStrings.zoomIn, AppStrings.zoomOut, AppStrings.centerCity])
        _rect(tester, find.descendant(of: find.byTooltip(title.tr), matching: find.byType(AnimatedContainer))),
    ];
    expect(tools.first.left - map.left, 16);
    expect(tools.first.top - map.top, 18);
    for (var i = 0; i < 3; i++) {
      expect(tools[i].size, const Size(36, 37));
      if (i > 0) expect(tools[i].top, tools[i - 1].bottom);
    }

    final note = _box(tester, AppStrings.mapNoteView.tr, AppColors.mapNoteBackground);
    expect(map.bottom - note.bottom, 30);
    expect(note.center.dx, closeTo(map.center.dx, 0.01));

    final attribution = _box(tester, AppStrings.attribution.tr, AppColors.attributionBackground);
    expect(attribution.right, map.right);
    expect(attribution.bottom, map.bottom);
    // `.map {direction:ltr}`: "©" stays in front of the text
    expect(tester.widget<Text>(find.text(AppStrings.attribution.tr)).textDirection, TextDirection.ltr);
  });

  testWidgets('the phone preview hides the label and the hint, not the tools and attribution', (tester) async {
    await pumpMap(tester, isPreview: true);

    expect(find.text(AppStrings.mapTitle.tr), findsNothing);
    expect(find.text(AppStrings.mapNoteView.tr), findsNothing);
    expect(find.byTooltip(AppStrings.zoomIn.tr), findsOneWidget);
    expect(find.text(AppStrings.attribution.tr), findsOneWidget);
  });

  for (final (width, height) in [(650.0, 440.0), (1000.0, 500.0), (1200.0, 450.0), (1550.0, 450.0)]) {
    testWidgets('in a page it is at least ${height}px tall at $width px', (tester) async {
      await pumpMap(
        tester,
        width: width,
        wrap: (map) => SingleChildScrollView(child: map),
      );

      expect(tester.getSize(find.byType(AppMapLayout)).height, height);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the camera starts on the city at zoom 14', (tester) async {
    await pumpMap(tester);
    final camera = mapCamera(tester);

    expect(camera.zoom, 14);
    expect(camera.center, const LatLng(36.205, 37.138));
  });
}
