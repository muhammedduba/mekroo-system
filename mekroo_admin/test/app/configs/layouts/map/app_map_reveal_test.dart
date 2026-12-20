import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_reveal.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_scene.dart';

import '../../../../helpers/map_test_host.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  tearDown(Get.reset);

  test('another route is revealed, an edit of the same route is not', () {
    final route = demoScene();
    final moved = AppMapScene(
      cityId: route.cityId,
      cityName: route.cityName,
      cityCenter: route.cityCenter,
      color: route.color,
      points: [...route.points.skip(1), route.points.first],
    );
    final empty = AppMapScene(cityId: route.cityId, cityName: route.cityName, cityCenter: route.cityCenter);

    expect(AppMapReveal.isNewRoute(empty, route), isTrue);
    expect(AppMapReveal.isNewRoute(route, moved), isFalse);
    expect(AppMapReveal.isNewRoute(route, empty), isFalse);
  });

  test('pins spring in along the line, in travel order, and rest at their size', () {
    final reveal = AppMapReveal(demoScene().points);
    final starts = [for (var i = 0; i < 7; i++) reveal.pinStart(i)];

    expect(starts, orderedEquals([...starts]..sort()));
    expect(reveal.pinScale(6, starts[6] - 1), 0);
    final scales = [for (var t = 0.0; t < AppConstants.mapRevealPinDuration; t += 10) reveal.pinScale(0, starts[0] + t)];
    expect(scales.reduce((a, b) => a > b ? a : b), greaterThan(1), reason: 'A spring overshoots');
    expect(reveal.pinScale(0, reveal.duration.inMilliseconds.toDouble()), 1);
  });

  testWidgets('a comet draws the line from the origin, then the map rests on the plain route', (tester) async {
    final scene = demoScene();
    await pumpAtWidth(
      tester,
      SizedBox(width: 800, height: 600, child: AppMapLayout(scene: scene, tileProvider: PendingTileProvider())),
    );
    await tester.pump(const Duration(milliseconds: AppConstants.mapRevealDelay + 500));

    final drawing = tester.widget<PolylineLayer>(find.byType(PolylineLayer)).polylines.last.points;
    expect(drawing.first, scene.points.first.point);
    expect(drawing.length, lessThan(scene.points.length + 1));
    expect(find.byType(AppMapGlowLayout), findsWidgets, reason: 'The comet head');

    await tester.pumpAndSettle();
    expect(tester.widget<PolylineLayer>(find.byType(PolylineLayer)).polylines.last.points, [
      for (final point in scene.points) point.point,
    ]);
    expect(find.byType(AppMapGlowLayout), findsNothing);
    final scales = tester.widgetList<AppMapPinEntranceLayout>(find.byType(AppMapPinEntranceLayout));
    expect(scales.every((pin) => pin.scale == 1), isTrue);
  });

  testWidgets('with reduced motion the route shows at once', (tester) async {
    await pumpAtWidth(
      tester,
      SizedBox(width: 800, height: 600, child: AppMapLayout(scene: demoScene(), tileProvider: PendingTileProvider())),
      disableAnimations: true,
    );
    await tester.pump();
    expect(find.byType(AppMapGlowLayout), findsNothing);
    expect(tester.widget<PolylineLayer>(find.byType(PolylineLayer)).polylines.last.points, hasLength(7));
  });
}
