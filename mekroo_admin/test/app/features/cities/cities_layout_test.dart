import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/layouts/app_auto_table_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_icon_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_number_field_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_panel_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_text_field_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/utils/app_auto_table_util.dart';

import '../../../helpers/pump_app.dart';

/// Column contents measured in Chrome (contracts/cities-settings-ui.md), padding included. Our text widths equal
/// Chrome's, so the columns are what the browser gives at the same table width.
const _mins = [66.44, 75.14, 104.09, 164.59];
const _maxes = [210.0, 96.64, 464.0, 190.59];

/// `@media(max-width:1200px) .button`: the view button is 110 wide.
const _minsLaptop = [66.44, 75.14, 104.09, 150.0];
const _maxesLaptop = [210.0, 96.64, 464.0, 176.0];

Finder get _panel => find.byType(AppPanelLayout);

Finder get _names => find.byWidgetPredicate((w) => w is AppTextFieldLayout && w.semanticsLabel == 'اسم المدينة');

Finder _coordinate(String label) =>
    find.byWidgetPredicate((w) => w is AppNumberFieldLayout && w.semanticsLabel == label);

Finder get _views => find.widgetWithText(AppButtonLayout, 'عرض المسارات');

Finder get _deletes => find.byWidgetPredicate((w) => w is AppIconButtonLayout && w.tooltip == 'حذف المدينة');

void main() {
  setUpAll(preloadAppFonts);
  tearDown(Get.reset);

  /// (width, panel padding, coordinate field beside its text, delete beside the button)
  const cases = [
    (width: 1550.0, padding: 24.0, fieldBeside: true, deleteBeside: true),
    (width: 1200.0, padding: 24.0, fieldBeside: false, deleteBeside: false),
    (width: 1000.0, padding: 24.0, fieldBeside: false, deleteBeside: false),
    (width: 650.0, padding: 15.0, fieldBeside: false, deleteBeside: false),
  ];

  for (final spec in cases) {
    testWidgets('the cities table at ${spec.width} px follows the browser table layout', (tester) async {
      await pumpShellAt(tester, path: '/cities', width: spec.width);
      expect(tester.takeException(), isNull);

      final panel = tester.getRect(_panel);
      final inner = panel.width - 2 - spec.padding * 2;
      final isLaptop = spec.width <= 1200;
      final columns = AppAutoTableUtil.columnWidths(
        mins: isLaptop ? _minsLaptop : _mins,
        maxes: isLaptop ? _maxesLaptop : _maxes,
        available: inner,
      );

      // The table fills the panel content box, the heading above it
      final table = tester.getRect(find.byType(AppAutoTableLayout));
      expect(table.width, closeTo(inner, 0.01));
      expect(table.right, closeTo(panel.right - 1 - spec.padding, 0.01));
      expect(table.top - tester.getRect(find.widgetWithText(AppButtonLayout, 'إضافة مدينة')).bottom, closeTo(20, 0.01));

      // Each column starts where the browser starts it: the header texts and the cells, 15px inside
      final starts = [0.0];
      for (final width in columns) {
        starts.add(starts.last + width);
      }
      final routesHeader = tester.getRect(find.text('عدد المسارات'));
      expect(routesHeader.top - table.top, closeTo(15, 0.01), reason: '`th` padding');
      expect(routesHeader.height > tester.getRect(find.text('المدينة')).height, isLaptop, reason: 'wraps at ≤1200');
      for (final (index, header) in ['المدينة', 'عدد المسارات', 'مركز الخريطة', 'إدارة'].indexed) {
        final rect = tester.getRect(find.text(header));
        expect(table.right - rect.right, closeTo(starts[index] + 15, 0.1), reason: header);
        expect(rect.center.dy, closeTo(routesHeader.center.dy, 0.01), reason: 'centred in the header row');
      }

      final name = tester.getRect(_names.first);
      expect(table.right - name.right, closeTo(15, 0.01));
      expect(name.width, closeTo(columns[0] - 30 < 180 ? columns[0] - 30 : 180, 0.1));
      expect(table.right - tester.getRect(find.text('2')).right, closeTo(starts[1] + 15, 0.1));

      // Coordinates: two equal columns; the field beside its text when the label is wide enough
      final latText = tester.getRect(find.text('خط العرض').first);
      final lat = tester.getRect(_coordinate('خط العرض').first);
      final lng = tester.getRect(_coordinate('خط الطول').first);
      final label = (columns[2] - 30 - 10) / 2;
      expect(table.right - latText.right, closeTo(starts[2] + 15, 0.1));
      if (spec.fieldBeside) {
        expect(lat.right, closeTo(latText.left, 0.1), reason: 'on the text line');
        expect(lat.top, lessThan(latText.top));
        expect(lat.width, 180);
      } else {
        expect(lat.right, closeTo(latText.right, 0.1), reason: 'under the text');
        expect(lat.top, greaterThan(latText.bottom));
        expect(lat.width, closeTo(label < 180 ? label : 180, 0.1));
      }
      expect(
        table.right - tester.getRect(find.text('خط الطول').first).right,
        closeTo(starts[2] + 15 + label + 10, 0.1),
      );
      expect(lng.top, lat.top);

      // Manage: the button, then the delete beside it (on its baseline) or under it on the right
      final view = tester.getRect(_views.first);
      final delete = tester.getRect(_deletes.first);
      expect(table.right - view.right, closeTo(starts[3] + 15, 0.1));
      if (spec.deleteBeside) {
        expect(view.left - delete.right, closeTo(10, 0.1));
        expect(delete.top - view.top, inInclusiveRange(1.5, 3), reason: 'Chrome: 2px lower');
      } else {
        expect(delete.right, closeTo(view.right, 0.1));
        expect(delete.top, closeTo(view.bottom, 0.01));
      }

      // Every cell of a row is centred in it
      final rowCentre = name.center.dy;
      expect(tester.getRect(find.text('2')).center.dy, closeTo(rowCentre, 0.6));
      final manage = spec.deleteBeside ? view.center.dy : (view.top + delete.bottom) / 2;
      expect(manage, closeTo(rowCentre, 0.6));

      // Chrome's heights: header 15 + line(s) + 15 + ½, rows ½ + 18 + content + 18 + ½, the last ½ outside
      final header = isLaptop ? 56.5 : 43.5;
      final row = isLaptop ? 116.0 : 102.0;
      expect(table.height, closeTo(header + 2 * row + 0.5, 0.01));
      expect(name.top - table.top, closeTo(header + 0.5 + 18 + (row - 37 - 40) / 2, 0.01), reason: 'the 40px field');
      expect(lat.height, 38);

      // The second row follows, the same height
      final second = tester.getRect(_names.at(1));
      expect(second.top, greaterThan(name.bottom));
      expect(tester.getRect(_deletes.at(1)).top - delete.top, closeTo(second.top - name.top, 0.01));
    });
  }

  testWidgets('narrow phones: the table keeps its narrowest columns and the whole panel scrolls sideways', (
    tester,
  ) async {
    await pumpShellAt(tester, path: '/cities', width: 360);
    expect(tester.takeException(), isNull);

    final panel = tester.getRect(_panel);
    final table = tester.getRect(find.byType(AppAutoTableLayout));
    expect(table.width, closeTo(_minsLaptop.reduce((a, b) => a + b), 0.1));
    expect(table.right, closeTo(panel.right - 1 - 15, 0.01), reason: 'starts from the right');
    expect(tester.getRect(_names.first).width, closeTo(36.44, 0.1));
    expect(table.height, closeTo(56.5 + 2 * 130 + 0.5, 0.01), reason: 'the coordinate labels wrap their text');

    // `overflow:auto`: the padding scrolls too, and the content is clipped at the border
    final scroll = tester.state<ScrollableState>(find.descendant(of: _panel, matching: find.byType(Scrollable)).first);
    expect(scroll.position.maxScrollExtent, closeTo(table.width + 30 - (panel.width - 2), 0.1));

    // The heading keeps the panel width and scrolls away with the table
    final heading = tester.getRect(find.widgetWithText(AppButtonLayout, 'إضافة مدينة'));
    scroll.position.jumpTo(scroll.position.maxScrollExtent);
    await tester.pump();
    expect(
      tester.getRect(find.widgetWithText(AppButtonLayout, 'إضافة مدينة')).left - heading.left,
      closeTo(scroll.position.maxScrollExtent, 0.01),
    );
    expect(tester.getRect(find.byType(AppAutoTableLayout)).left, closeTo(panel.left + 1 + 15, 0.1));
  });

  testWidgets('the panel and table use the CSS colours', (tester) async {
    await pumpShellAt(tester, path: '/cities', width: 1550);

    final header = tester.widget<Text>(find.text('عدد المسارات'));
    expect(header.style!.color, AppColors.tableHeader);
    expect(header.style!.fontSize, 10);
    expect(header.style!.fontWeight, FontWeight.w700);
    expect(tester.widget<Text>(find.text('2')).style!.fontSize, 13);
    expect(
      tester.widget<TextField>(find.descendant(of: _names.first, matching: find.byType(TextField))).style!.fontSize,
      13,
    );
    expect(
      tester
          .widget<TextField>(find.descendant(of: _coordinate('خط العرض').first, matching: find.byType(TextField)))
          .style!
          .fontSize,
      11,
    );
  });
}
