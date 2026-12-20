import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_layout.dart';
import 'package:mekroo_admin/app/features/routes/list/design/page/views/route_card_view.dart';
import 'package:mekroo_admin/app/features/routes/list/design/page/views/route_list_view.dart';
import 'package:mekroo_admin/app/features/routes/list/design/page/views/route_summary_view.dart';
import 'package:mekroo_admin/app/features/routes/list/design/page/views/routes_toolbar_view.dart';
import 'package:mekroo_admin/app/features/routes/shared/design/views/route_map_area_view.dart';

import '../../../../helpers/pump_app.dart';

Rect _rect(WidgetTester tester, Finder finder) => tester.getRect(finder);

Finder _card(String name) => find.ancestor(of: find.text(name), matching: find.byType(RouteCardView));

void main() {
  tearDown(Get.reset);

  // width: (list, summary) column widths, or null when the pane is full width
  final expected = {
    1550.0: (list: 220.0, summary: 286.0, frameMin: 720.0, summaryMax: 800.0),
    1200.0: (list: 180.0, summary: 250.0, frameMin: 670.0, summaryMax: 750.0),
    1000.0: (list: 170.0, summary: null, frameMin: 670.0, summaryMax: null),
    650.0: (list: null, summary: null, frameMin: 670.0, summaryMax: null),
  };

  for (final MapEntry(key: width, value: spec) in expected.entries) {
    testWidgets('the panes at $width px follow .editor.view-screen', (tester) async {
      await pumpShellAt(tester, path: '/routes', width: width);

      final list = _rect(tester, find.byType(RouteListView));
      final map = _rect(tester, find.byType(RouteMapAreaView));
      final summary = _rect(tester, find.byType(RouteSummaryView));

      if (spec.list != null) {
        // The list on the right, the map next to it
        expect(list.width, spec.list);
        expect(list.left, closeTo(map.right, 0.01));
        expect(list.height, map.height);
      } else {
        // ≤650: one column, the cards in a strip above the map
        expect(list.width, map.width);
        expect(map.top, closeTo(list.bottom, 0.01));
        expect(map.height, greaterThanOrEqualTo(500));
      }

      if (spec.summary != null) {
        expect(summary.width, spec.summary);
        expect(map.left, closeTo(summary.right, 0.01));
        expect(summary.height, lessThanOrEqualTo(spec.summaryMax! + 0.001));
        expect(list.height, greaterThanOrEqualTo(spec.frameMin - 2));
        // The row is as tall as its tallest pane; the summary stops at its cap and scrolls
        expect(map.height, list.height);
      } else {
        // ≤1000: the summary under the list and the map, full width
        expect(summary.top, closeTo(map.bottom, 0.01));
        expect(summary.width, closeTo(width <= 650 ? map.width : list.width + map.width, 0.01));
      }

      // The map fills its pane above the bottom bar, at least its own minimum
      expect(tester.getSize(find.byType(AppMapLayout)).height, greaterThanOrEqualTo(width <= 650 ? 440 : 450));
      expect(tester.takeException(), isNull);
    });

    testWidgets('cards and the bottom bar at $width px', (tester) async {
      await pumpShellAt(tester, path: '/routes', width: width);
      final card = _rect(tester, _card('دائري شمالي'));
      final code = _rect(tester, find.descendant(of: _card('دائري شمالي'), matching: find.text('A/1')));
      final isLaptopDown = width <= 1200;

      if (isLaptopDown) {
        // `.route-card .code {position:absolute; left:8px; bottom:8px}` (+1px border)
        expect(code.left - card.left, closeTo(9, 0.01));
        expect(card.bottom - code.bottom, closeTo(9, 0.01));
      } else {
        expect(card.bottom - code.bottom, greaterThan(20));
      }

      // The bottom bar hides time and km at ≤1200 (the summary keeps its own "29 دقيقة")
      final minutes = find.text(AppStrings.minutes.trParams({'minutes': '29'}));
      expect(minutes, isLaptopDown ? findsOneWidget : findsNWidgets(2));

      if (width <= 650) {
        // Two cards share the strip: `width:100%` shrinking together
        final other = _rect(tester, _card('باص القلعة'));
        expect(other.top, card.top);
        expect(card.left - other.right, closeTo(8, 0.01));
        expect(card.width, other.width);
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('toolbar: the top margin collapses with the 20px above, and the search is 260px', (tester) async {
    await pumpShellAt(tester, path: '/routes');

    final padding = tester.widget<Padding>(
      find.descendant(of: find.byType(RoutesToolbarView), matching: find.byType(Padding)).first,
    );
    expect(padding.padding, const EdgeInsets.only(top: 2, bottom: 16));
    final search = find.ancestor(of: find.text(AppStrings.searchPlaceholder.tr), matching: find.byType(SizedBox));
    expect(tester.getSize(search.last).width, 260);
  });

  testWidgets('toolbar at 650 px: stacked, the search 65% wide, the button at the far end', (tester) async {
    await pumpShellAt(tester, path: '/routes', width: 650);

    final toolbar = _rect(tester, find.byType(RoutesToolbarView));
    final search = find.ancestor(of: find.text(AppStrings.searchPlaceholder.tr), matching: find.byType(SizedBox));
    final button = _rect(tester, find.text(AppStrings.newRoute.tr));
    final select = _rect(tester, find.text('حلب').first);

    expect(tester.getSize(search.last).width, closeTo(toolbar.width * 0.65, 0.01));
    expect(button.left, lessThan(toolbar.left + 120));
    expect(select.bottom, lessThan(button.top));
  });

  testWidgets('no overflow at 360 px', (tester) async {
    await pumpShellAt(tester, path: '/routes', width: 360);
    expect(tester.takeException(), isNull);
  });
}
