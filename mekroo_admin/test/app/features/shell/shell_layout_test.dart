import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_pressable_layout.dart';
import 'package:mekroo_admin/app/features/dashboard/design/page/dashboard_page.dart';
import 'package:mekroo_admin/app/features/shell/design/page/views/shell_header_view.dart';
import 'package:mekroo_admin/app/features/shell/design/page/views/shell_sidebar_view.dart';

import '../../../helpers/pump_app.dart';

/// Expected frame per width: sidebar width, header height, title size, full sidebar content, content side padding.
final _frames = {
  650.0: (sidebar: 0.0, header: 60.0, title: 22.0, full: false, padding: 12.0),
  1000.0: (sidebar: 74.0, header: 76.0, title: 27.0, full: false, padding: 18.0),
  1200.0: (sidebar: 185.0, header: 76.0, title: 27.0, full: true, padding: 18.0),
  1550.0: (sidebar: 224.0, header: 76.0, title: 27.0, full: true, padding: 30.0),
};

void main() {
  tearDown(Get.reset);

  for (final MapEntry(key: width, value: frame) in _frames.entries) {
    testWidgets('the frame matches globals.css at $width px', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpShellAt(tester, width: width);

      // Sidebar width and the main area next to it
      expect(tester.getSize(find.byType(ShellSidebarView)), Size(frame.sidebar, kTestHeight));
      final header = tester.getRect(find.byType(ShellHeaderView));
      expect(header.right, width - frame.sidebar);
      expect(header.left, 0);
      expect(header.height, frame.header);

      // Parts hidden at ≤1000
      final full = frame.full ? findsOneWidget : findsNothing;
      expect(find.text(AppStrings.brandName.tr), full);
      expect(find.text(AppStrings.workspaceName.tr), full);
      expect(find.text(AppStrings.navLabel.tr), full);
      expect(find.text(AppStrings.sideTipTitle.tr), full);
      expect(find.text(AppStrings.profileName.tr), full);
      expect(find.text(AppStrings.navCities.tr), full);

      // Icons-only nav keeps its names for screen readers (not on phones: no sidebar there)
      if (width == 1000) {
        for (final key in [
          AppStrings.navDashboard,
          AppStrings.navRoutes,
          AppStrings.navCities,
          AppStrings.navSettings,
        ]) {
          expect(
            find.descendant(of: find.byType(ShellSidebarView), matching: find.bySemanticsLabel(key.tr)),
            findsOneWidget,
          );
        }
      }

      // Title size
      final title = tester.widget<Text>(find.text(AppStrings.headingDashboardTitle.tr));
      expect(title.style!.fontSize, frame.title);

      // Actions: stacked at ≤1000 only, in a row on phones and wider screens
      final export = tester.getCenter(find.text(AppStrings.exportData.tr));
      final save = tester.getCenter(find.text(AppStrings.saveChanges.tr));
      if (width == 1000) {
        expect(save.dy, greaterThan(export.dy));
      } else {
        expect(save.dy, moreOrLessEquals(export.dy, epsilon: 1));
      }

      // Banners and the screen are blocks: the full content width
      final contentWidth = width - frame.sidebar - 2 * frame.padding;
      final sample = find.ancestor(of: find.textContaining(AppStrings.sampleText.tr), matching: find.byType(Container));
      expect(tester.getSize(sample.first).width, contentWidth);
      expect(tester.getSize(find.byType(DashboardPage)).width, contentWidth);

      // Footer tagline hidden on phones
      expect(find.text(AppStrings.footerTagline.tr), width == 650 ? findsNothing : findsOneWidget);
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  }

  testWidgets('a short window scrolls the sidebar instead of overflowing (deviation D3)', (tester) async {
    await pumpShellAt(tester, height: 500);

    expect(tester.takeException(), isNull);
    final sidebarScroll = find.descendant(of: find.byType(ShellSidebarView), matching: find.byType(Scrollable));
    expect(tester.state<ScrollableState>(sidebarScroll.first).position.maxScrollExtent, greaterThan(0));
  });

  testWidgets('resizing animates the sidebar width without overflow', (tester) async {
    await pumpShellAt(tester, width: 1300);
    setViewport(tester, 900);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final mid = tester.getSize(find.byType(ShellSidebarView)).width;
    expect(mid, inExclusiveRange(74, 224));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(ShellSidebarView)).width, 74);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tab follows the original document order: sidebar first, then the heading actions', (tester) async {
    await pumpShellAt(tester);

    final expected = [
      '${AppStrings.brandName.tr} ${AppStrings.brandCaption.tr}',
      AppStrings.navDashboard.tr,
      AppStrings.navRoutes.tr,
      AppStrings.navCities.tr,
      AppStrings.navSettings.tr,
      AppStrings.sideTipLink.tr,
      AppStrings.exportData.tr,
      AppStrings.saveChanges.tr,
    ];

    final visited = <String?>[];
    for (var i = 0; i < expected.length; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final context = FocusManager.instance.primaryFocus?.context;
      visited.add(context?.findAncestorWidgetOfExactType<AppPressableLayout>()?.semanticsLabel);
    }
    expect(visited, expected);
  });
}
