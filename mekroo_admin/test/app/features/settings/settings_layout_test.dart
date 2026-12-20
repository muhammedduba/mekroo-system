import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_number_field_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_panel_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/features/settings/design/page/views/settings_info_box_view.dart';

import '../../../helpers/pump_app.dart';

Rect _rect(WidgetTester tester, Finder finder) => tester.getRect(finder.first);

Rect _text(WidgetTester tester, String key) => cssTextRect(tester, find.text(key.tr));

void main() {
  setUpAll(preloadAppFonts);
  tearDown(Get.reset);

  for (final width in kParityWidths) {
    testWidgets('the settings panel at $width px resolves the CSS margins', (tester) async {
      await pumpShellAt(tester, path: '/settings', width: width);
      expect(tester.takeException(), isNull);

      final padding = width <= 650 ? 15.0 : 24.0;
      final panel = _rect(tester, find.byType(AppPanelLayout));
      final content = _rect(tester, find.byType(Scaffold).first);

      // `.settings {max-width:800px}` on the right of the content
      expect(panel.width, lessThanOrEqualTo(800));
      if (width >= 1200) expect(panel.width, 800);
      expect(panel.right, greaterThan(content.left));

      final title = _text(tester, AppStrings.transferTitle);
      expect(title.top - panel.top, closeTo(1 + padding, 0.01));
      expect(panel.right - title.right, closeTo(1 + padding, 0.01));

      // h2 margin 0.83em, then p; the label's 25px wins over the p's 12px
      final text = _text(tester, AppStrings.transferText);
      expect(text.top - title.bottom, closeTo(15.77, 0.01));
      final label = _text(tester, AppStrings.transferLabel);
      expect(label.top - text.bottom, closeTo(25, 0.01));
      expect(panel.right - label.right, closeTo(1 + padding, 0.01));

      // The field: 280px at most, 7px under its label
      final field = _rect(tester, find.byType(AppNumberFieldLayout));
      expect(field.width, 280);
      expect(field.right, closeTo(label.right, 0.01));

      // `.info-box`: 28px around it, 20px padding, its p margins inside
      final info = _rect(tester, find.byType(SettingsInfoBoxView));
      expect(info.top - field.bottom, closeTo(28, 0.01));
      expect(info.width, closeTo(panel.width - 2 - padding * 2, 0.01));
      final infoTitle = _text(tester, AppStrings.infoTitle);
      expect(infoTitle.top - info.top, closeTo(20, 0.01));
      final formula = _text(tester, AppStrings.infoFormula);
      expect(formula.top - infoTitle.bottom, closeTo(14, 0.01));
      final transfer = _text(tester, AppStrings.infoTransfer);
      expect(transfer.top - formula.bottom, closeTo(12, 0.01));
      expect(info.bottom - transfer.bottom, closeTo(12 + 20, 0.01));

      // h3 (1.17em), its 1em margin, p, then the export button
      final mobile = _text(tester, AppStrings.mobileTitle);
      expect(mobile.top - info.bottom, closeTo(28, 0.01));
      final mobileText = _text(tester, AppStrings.mobileText);
      expect(mobileText.top - mobile.bottom, closeTo(15.21, 0.01));
      final export = _rect(tester, find.widgetWithText(AppButtonLayout, AppStrings.exportNetwork.tr));
      expect(export.top - mobileText.bottom, closeTo(12, 0.01));
      expect(panel.right - export.right, closeTo(1 + padding, 0.01));
      expect(panel.bottom - export.bottom, closeTo(1 + padding, 0.01));
      // Chrome: 503.16 at 1550, 501.16 at 1200 (a 39px button), to its 1/64px layout unit; the paragraphs keep their 22.8px lines
      if (width >= 1200) expect(panel.height, closeTo(width > 1200 ? 503.16 : 501.16, 0.05));
    });
  }

  testWidgets('no overflow from 360 px', (tester) async {
    await pumpShellAt(tester, path: '/settings', width: 360);
    expect(tester.takeException(), isNull);
    expect(_rect(tester, find.byType(AppNumberFieldLayout)).width, 280);
  });

  testWidgets('texts and the info box use the CSS styles', (tester) async {
    await pumpShellAt(tester, path: '/settings');

    final title = tester.widget<Text>(find.text(AppStrings.transferTitle.tr));
    expect(title.style!.fontSize, 19);
    expect(title.style!.fontWeight, FontWeight.w700);
    final paragraph = tester.widget<Text>(find.text(AppStrings.transferText.tr));
    expect(paragraph.style!.fontSize, 12);
    expect(paragraph.style!.height, 1.9);
    expect(paragraph.style!.color, AppColors.paragraph);
    expect(tester.widget<Text>(find.text(AppStrings.infoTitle.tr)).style!.fontSize, 14);
    expect(tester.widget<Text>(find.text(AppStrings.mobileTitle.tr)).style!.fontSize, 15.21);
    expect(tester.widget<Text>(find.text(AppStrings.transferLabel.tr)).style!.fontSize, 11);

    final box = tester.widget<Container>(
      find.descendant(of: find.byType(SettingsInfoBoxView), matching: find.byType(Container)).first,
    );
    final decoration = box.decoration! as BoxDecoration;
    expect(decoration.color, AppColors.infoBoxBackground);
    expect(decoration.borderRadius, BorderRadius.circular(10));
  });
}
