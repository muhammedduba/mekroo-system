import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_css_line_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_color_field_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_number_field_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_text_field_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_layout.dart';
import 'package:mekroo_admin/app/features/routes/edit/design/page/views/route_point_card_view.dart';
import 'package:mekroo_admin/app/features/routes/shared/design/views/route_details_pane_view.dart';
import 'package:mekroo_admin/app/features/routes/shared/design/views/route_editor_frame_view.dart';
import 'package:mekroo_admin/app/features/routes/shared/design/views/route_map_area_view.dart';

import '../../../../helpers/network_builders.dart';
import '../../../../helpers/pump_app.dart';

Rect _rect(WidgetTester tester, Finder finder) => tester.getRect(finder);

Finder get _details => find.byType(RouteDetailsPaneView);

Finder get _cards => find.byType(RoutePointCardView);

/// The labelled field whose label is [label].
Finder _field(String label) => find.ancestor(of: find.text(label), matching: find.byType(Column)).first;

void main() {
  tearDown(Get.reset);

  // width: details column width (null when it moves under the map), frame minimum, map minimum
  final expected = {
    1550.0: (details: 360.0, mapMin: 350.0, frameMin: 720.0, map: 650.0),
    1200.0: (details: 300.0, mapMin: 280.0, frameMin: 670.0, map: 650.0),
    1000.0: (details: null, mapMin: null, frameMin: 670.0, map: 650.0),
    650.0: (details: null, mapMin: null, frameMin: 670.0, map: 450.0),
  };

  for (final MapEntry(key: width, value: spec) in expected.entries) {
    testWidgets('the panes at $width px follow .editor.edit-screen', (tester) async {
      await pumpShellAt(tester, path: '/routes/edit', width: width);

      final frame = _rect(tester, find.byType(RouteEditorFrameView));
      final map = _rect(tester, find.byType(RouteMapAreaView));
      final details = _rect(tester, _details);

      expect(frame.height, greaterThanOrEqualTo(spec.frameMin));
      expect(tester.getSize(find.byType(AppMapLayout)).height, greaterThanOrEqualTo(spec.map));

      if (spec.details != null) {
        // The map on the right, the details next to it; the 7 demo points pass the 850px cap
        expect(details.width, spec.details);
        expect(map.left, closeTo(details.right, 0.01));
        expect(map.width, greaterThanOrEqualTo(spec.mapMin!));
        expect(details.height, closeTo(850, 0.001));
        expect(map.height, details.height);
        final scroll = find.descendant(
          of: find.descendant(of: _details, matching: find.byType(SingleChildScrollView)),
          matching: find.byType(Scrollable),
        );
        expect(tester.state<ScrollableState>(scroll.first).position.maxScrollExtent, greaterThan(0));
      } else {
        // ≤1000: the details under the map, full width, no cap
        expect(details.top, closeTo(map.bottom, 0.01));
        expect(details.width, closeTo(map.width, 0.01));
        expect(details.height, greaterThan(850));
        expect(find.descendant(of: _details, matching: find.byType(SingleChildScrollView)), findsNothing);
      }

      if (width <= 650) {
        // `.edit-screen .map-area {height:520px}`: the map and the bar fit in it
        expect(map.height, 520);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('toolbar and form rows at $width px', (tester) async {
      await pumpShellAt(tester, path: '/routes/edit', width: width);
      final back = _rect(tester, find.widgetWithText(AppButtonLayout, AppStrings.backToRoutes.tr));
      final indicator = tester.widget<Text>(find.text(AppStrings.editIndicator.tr));
      final frame = _rect(tester, find.byType(RouteEditorFrameView));

      if (width <= 650) {
        // Stacked: the back button full width, the indicator under it at 9px
        expect(back.width, closeTo(frame.width, 0.01));
        expect(_rect(tester, find.text(AppStrings.editIndicator.tr)).top, greaterThan(back.bottom));
        expect(indicator.style?.fontSize, 9);
      } else {
        expect(back.right, closeTo(frame.right, 0.01));
        expect(indicator.style?.fontSize, 10);
      }

      // `.two-col`: code | colour, then status | speed 10px below; equal columns 10px apart
      final code = _rect(tester, find.widgetWithText(AppTextFieldLayout, AppStrings.routeCode.tr));
      final color = _rect(tester, find.byType(AppColorFieldLayout));
      final status = _rect(tester, _field(AppStrings.routeStatus.tr));
      final speed = _rect(tester, find.widgetWithText(AppNumberFieldLayout, AppStrings.routeSpeed.tr));
      expect(code.top, color.top);
      expect(code.width, closeTo(color.width, 0.01));
      expect(code.left - color.right, closeTo(10, 0.01));
      expect(status.top, speed.top);
      // The row is as tall as its tallest field (the 35px colour box)
      expect(color.bottom, greaterThanOrEqualTo(code.bottom));
      expect(status.top - color.bottom, closeTo(10, 0.01));

      // The name label: 14px down to the first row (and 10px above it at ≤650)
      final name = _rect(tester, find.widgetWithText(AppTextFieldLayout, AppStrings.routeName.tr));
      expect(code.top - name.bottom, closeTo(14, 0.01));
      expect(tester.takeException(), isNull);
    });

    testWidgets('point cards at $width px: one column, bottom-up, 16px apart', (tester) async {
      await pumpShellAt(tester, path: '/routes/edit', width: width);

      final rects = [for (final element in _cards.evaluate()) tester.getRect(find.byWidget(element.widget))];
      expect(rects, hasLength(7));
      for (var i = 1; i < rects.length; i++) {
        expect(rects[i].left, rects[0].left);
        expect(rects[i].width, rects[0].width);
        expect(rects[i].top - rects[i - 1].bottom, closeTo(16, 0.01));
      }

      // `.hint` 15px + the first card's 8px; the last card's 8px + the note's 17px
      // The `p.hint` box (its CSS line, not the text's whole-pixel one)
      final hint = _rect(
        tester,
        find.ancestor(of: find.text(AppStrings.reorderHint.tr), matching: find.byType(AppCssLineLayout)),
      );
      expect(rects.first.top - hint.bottom, closeTo(23, 0.01));
      final note = cssTextRect(tester, find.text(AppStrings.estimateNote.tr));
      expect(note.top - rects.last.bottom, closeTo(25, 0.01));
    });
  }

  testWidgets('a long route at 1550: the details stop at 850px and scroll', (tester) async {
    await pumpShellAt(
      tester,
      path: '/routes/edit',
      configure: (harness) => harness.repository.seed(testNetwork([testLine('long', points: 20)]), 1),
    );

    expect(_rect(tester, _details).height, closeTo(850, 0.001));
    expect(_cards, findsNWidgets(20));
  });

  testWidgets('no overflow at 360 px', (tester) async {
    await pumpShellAt(tester, path: '/routes/edit', width: 360);
    expect(tester.takeException(), isNull);
  });
}
