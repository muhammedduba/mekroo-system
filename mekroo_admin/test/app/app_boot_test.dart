import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/features/dashboard/design/page/dashboard_page.dart';
import 'package:mekroo_admin/app/features/shell/design/page/shell_page.dart';

import '../helpers/pump_app.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('the app boots in Arabic RTL on the shell with the original background, font and title', (tester) async {
    await pumpShellAt(tester);

    final page = find.byType(ShellPage);
    expect(page, findsOneWidget);
    expect(find.byType(DashboardPage), findsOneWidget);
    expect(Directionality.of(tester.element(page)), TextDirection.rtl);
    expect(Get.locale, const Locale('ar', 'SA'));

    final scaffold = tester.widget<Scaffold>(find.descendant(of: page, matching: find.byType(Scaffold)).first);
    expect(scaffold.backgroundColor, AppColors.background);

    final textStyle = DefaultTextStyle.of(tester.element(find.byType(DashboardPage))).style;
    expect(textStyle.fontFamily, contains('Alexandria'));
    expect(textStyle.fontSize, 13);
    expect(textStyle.color, AppColors.text);

    expect(MediaQuery.textScalerOf(tester.element(page)), TextScaler.noScaling);
    expect(tester.widget<Title>(find.byType(Title)).title, 'مكروو | إدارة المسارات');
  });

  for (final width in kParityWidths) {
    testWidgets('the shell fills the viewport with the background at $width px', (tester) async {
      await pumpShellAt(tester, width: width);

      final scaffold = find.descendant(of: find.byType(ShellPage), matching: find.byType(Scaffold)).first;
      expect(tester.getSize(scaffold), Size(width, kTestHeight));
      expect(tester.widget<Scaffold>(scaffold).backgroundColor, AppColors.background);
      expect(tester.takeException(), isNull);
    });
  }
}
