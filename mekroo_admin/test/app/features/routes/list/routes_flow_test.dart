import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_layout.dart';
import 'package:mekroo_admin/app/configs/utils/app_geo_util.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_demo_data.dart';
import 'package:mekroo_admin/app/features/routes/list/design/page/views/route_card_view.dart';
import 'package:mekroo_admin/app/features/routes/list/design/page/views/route_summary_view.dart';
import 'package:mekroo_admin/app/routes/app_pages.dart';

import '../../../../helpers/network_builders.dart';
import '../../../../helpers/pump_app.dart';

WorkspaceController get _workspace => Get.find<WorkspaceController>();

Finder get _summary => find.byType(RouteSummaryView);

/// The summary texts matching [texts], from the top of the pane down.
List<String> _orderIn(WidgetTester tester, Finder within, List<String> texts) {
  final found = [
    for (final text in texts)
      if (find.descendant(of: within, matching: find.text(text)).evaluate().isNotEmpty)
        (text, tester.getTopLeft(find.descendant(of: within, matching: find.text(text)).first).dy),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  return [for (final item in found) item.$1];
}

void main() {
  tearDown(Get.reset);

  testWidgets('choosing a card selects the route everywhere: card, map, bottom bar, summary', (tester) async {
    await pumpShellAt(tester, path: '/routes');

    await tester.tap(find.text('باص القلعة'));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<RouteCardView>(find.ancestor(of: find.text('باص القلعة'), matching: find.byType(RouteCardView)))
          .isSelected,
      isTrue,
    );
    expect(tester.widget<AppMapLayout>(find.byType(AppMapLayout)).scene.points, hasLength(4));
    expect(find.descendant(of: _summary, matching: find.text('باص القلعة')), findsOneWidget);
    expect(find.text(AppStrings.mapBottomMeta.trParams({'code': 'A/6', 'count': '4'})), findsOneWidget);
  });

  testWidgets('another city: its first route (none), an empty list and summary, the map on that city', (tester) async {
    await pumpShellAt(tester, path: '/routes');

    await tester.tap(find.text('حلب').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('دمشق').last);
    await tester.pumpAndSettle();

    expect(_workspace.state.value.cityId, 'damascus');
    expect(find.text(AppStrings.routesEmpty.tr), findsOneWidget);
    expect(find.text(AppStrings.selectRouteEmpty.tr), findsOneWidget);
    expect(find.text(AppStrings.preview.tr), findsNothing);
    final map = tester.widget<AppMapLayout>(find.byType(AppMapLayout));
    expect(map.scene.cityId, 'damascus');
    expect(map.scene.points, isEmpty);
    expect(find.text(AppStrings.routesCount.trParams({'count': '0'})), findsOneWidget);
  });

  testWidgets('the search filters the list and the counts, and keeps the hidden selection', (tester) async {
    await pumpShellAt(tester, path: '/routes');

    await tester.enterText(find.byType(TextField), 'A/6');
    await tester.pumpAndSettle();

    expect(find.byType(RouteCardView), findsOneWidget);
    expect(find.text(AppStrings.routesCount.trParams({'count': '1'})), findsOneWidget);
    expect(find.descendant(of: _summary, matching: find.text('دائري شمالي')), findsOneWidget);
  });

  testWidgets('"تعديل المسار" opens the editor with add mode off', (tester) async {
    await pumpShellAt(tester, path: '/routes');

    await tester.tap(find.text(AppStrings.editRoute.tr));
    await tester.pumpAndSettle();

    expect(Get.find<AppPages>().urlState.path, '/routes/edit');
    expect(_workspace.state.value.isAdding, isFalse);
  });

  testWidgets('the summary lists the points from the destination down to the origin', (tester) async {
    await pumpShellAt(tester, path: '/routes', height: 1600);
    final route = NetworkDemoData.network.routes.first;
    final names = [for (final node in route.nodes) node.name];

    expect(_orderIn(tester, _summary, names), names.reversed.toList());
    expect(find.descendant(of: _summary, matching: find.text(AppStrings.roleDestination.tr)), findsOneWidget);
    expect(find.descendant(of: _summary, matching: find.text(AppStrings.roleOrigin.tr)), findsOneWidget);
    expect(find.descendant(of: _summary, matching: find.text(AppStrings.roleStop.tr)), findsNWidgets(5));
    expect(_orderIn(tester, _summary, [AppStrings.roleDestination.tr, AppStrings.roleOrigin.tr]), [
      AppStrings.roleDestination.tr,
      AppStrings.roleOrigin.tr,
    ]);

    // The facts use the shared formulas
    expect(
      find.descendant(of: _summary, matching: find.text(AppStrings.minutes.trParams({'minutes': '${route.minutes}'}))),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: _summary,
        matching: find.text(AppStrings.km.trParams({'km': AppGeoUtil.formatKm(route.distanceKm)})),
      ),
      findsOneWidget,
    );
    expect(find.descendant(of: _summary, matching: find.text('7')), findsWidgets);
  });

  testWidgets('one point is the origin; no points shows its message', (tester) async {
    await pumpShellAt(
      tester,
      path: '/routes',
      configure: (harness) => harness.repository.seed(
        testNetwork([testLine('one', name: 'خط نقطة', points: 1), testLine('none', name: 'خط فارغ', points: 0)]),
        1,
      ),
    );

    expect(find.descendant(of: _summary, matching: find.text(AppStrings.roleOrigin.tr)), findsOneWidget);
    expect(find.descendant(of: _summary, matching: find.text(AppStrings.roleDestination.tr)), findsNothing);

    await tester.tap(find.text('خط فارغ').first);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.noPointsYet.tr), findsOneWidget);
  });

  testWidgets('a tall summary stops at 750px and scrolls inside', (tester) async {
    await pumpShellAt(
      tester,
      path: '/routes',
      width: 1200,
      configure: (harness) => harness.repository.seed(testNetwork([testLine('long', points: 20)]), 1),
    );

    expect(tester.getSize(_summary).height, 750);
    final scroll = find.descendant(of: _summary, matching: find.byType(Scrollable));
    expect(tester.state<ScrollableState>(scroll.first).position.maxScrollExtent, greaterThan(0));
  });
}
