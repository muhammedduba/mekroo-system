import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/animations/app_fade_through.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/constant/app_urls.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_live_dot_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/core/error/app_failures.dart';
import 'package:mekroo_admin/app/features/shell/design/page/views/shell_header_view.dart';
import 'package:mekroo_admin/app/features/shell/design/page/views/shell_nav_item_view.dart';
import 'package:mekroo_admin/app/features/shell/design/page/views/shell_page_heading_view.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/reference_reader.dart';

WorkspaceController get _workspace => Get.find<WorkspaceController>();

Color _pillDot(WidgetTester tester) => tester
    .widget<AppLiveDotLayout>(
      find.descendant(of: find.byType(ShellHeaderView), matching: find.byType(AppLiveDotLayout)),
    )
    .color;

/// The heading save button, whatever its label.
final _saveFinder = find.byWidgetPredicate(
  (w) => w is AppButtonLayout && (w.label == AppStrings.saveChanges.tr || w.label == AppStrings.saving.tr),
);

Future<void> _edit(WidgetTester tester) async {
  _workspace.on(event: WorkspaceEvent.transferChanged(9));
  await tester.pumpAndSettle();
}

void main() {
  tearDown(Get.reset);

  group('save-state pill and actions (US3)', () {
    testWidgets('initial, then unsaved after an edit', (tester) async {
      await pumpShellAt(tester);

      expect(find.text(AppStrings.saveStateInitial.tr), findsOneWidget);
      expect(_pillDot(tester), AppColors.live);

      await _edit(tester);
      expect(find.text(AppStrings.saveStateUnsaved.tr), findsOneWidget);
      expect(_pillDot(tester), AppColors.unsaved);
    });

    testWidgets('saving disables the button and reads "جارٍ الحفظ…", then everything is saved', (tester) async {
      await pumpShellAt(tester, latency: const Duration(milliseconds: 300));
      await _edit(tester);

      await tester.tap(find.text(AppStrings.saveChanges.tr));
      await tester.pump();
      expect(find.text(AppStrings.saving.tr), findsOneWidget);
      expect(tester.widget<AppButtonLayout>(_saveFinder).onPressed, isNull);

      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.saveStateSaved.tr), findsOneWidget);
      expect(_pillDot(tester), AppColors.live);
      expect(tester.widget<AppButtonLayout>(_saveFinder).onPressed, isNotNull);

      // Toast at the bottom center, gone after 4 s
      final toast = find.text(AppStrings.savedSuccessfully.tr);
      expect(toast, findsOneWidget);
      final toastRow = find.ancestor(of: toast, matching: find.byType(Row)).first;
      expect(tester.getCenter(toastRow).dx, moreOrLessEquals(775, epsilon: 1));
      expect(tester.getBottomLeft(toast).dy, greaterThan(kTestHeight - 100));
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(toast, findsNothing);
    });

    testWidgets('export downloads the original file and changes nothing else', (tester) async {
      final harness = await pumpShellAt(tester);

      await tester.tap(find.text(AppStrings.exportData.tr));
      await tester.pumpAndSettle();

      final file = harness.downloads.files.single;
      expect(file.fileName, 'mekroo-network.json');
      expect(file.mimeType, 'application/json');
      expect(file.text, ReferenceReader.project('test/fixtures/demo_export.json'));
      expect(find.text(AppStrings.saveStateInitial.tr), findsOneWidget);
    });
  });

  group('banners, links and motion (US4)', () {
    testWidgets('a failed load shows the error with the sign-in link, and the sample banner', (tester) async {
      final harness = await pumpShellAt(
        tester,
        configure: (harness) => harness.repository.failure = UnauthorizedFailure(message: 'يرجى تسجيل الدخول'),
      );

      expect(find.textContaining('يرجى تسجيل الدخول'), findsOneWidget);
      expect(find.text(AppStrings.signIn.tr), findsOneWidget);
      expect(find.textContaining(AppStrings.sampleText.tr), findsOneWidget);
      expect(tester.widget<AppButtonLayout>(_saveFinder).onPressed, isNull);

      await tester.tap(find.text(AppStrings.signIn.tr));
      expect(harness.browser.windowPaths, [AppUrls.signIn]);
    });

    testWidgets('a conflict on save shows its message without the sign-in link', (tester) async {
      await pumpShellAt(tester, configure: (harness) => harness.repository.simulateConflict = true);
      await _edit(tester);

      await tester.tap(find.text(AppStrings.saveChanges.tr));
      await tester.pumpAndSettle();

      expect(find.textContaining(AppStrings.conflict.tr), findsOneWidget);
      expect(find.text(AppStrings.signIn.tr), findsNothing);
      expect(find.text(AppStrings.saveStateUnsaved.tr), findsOneWidget);
    });

    testWidgets('the first successful save collapses the sample banner', (tester) async {
      await pumpShellAt(tester);
      expect(find.textContaining(AppStrings.sampleText.tr), findsOneWidget);

      await _edit(tester);
      await tester.tap(find.text(AppStrings.saveChanges.tr));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // Still collapsing: its content stays while it shrinks
      expect(find.textContaining(AppStrings.sampleText.tr), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.textContaining(AppStrings.sampleText.tr), findsNothing);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('the side-tip link opens the app design in a new tab', (tester) async {
      final harness = await pumpShellAt(tester);

      await tester.tap(find.text(AppStrings.sideTipLink.tr));
      expect(harness.browser.newTabs, [AppUrls.appDesign]);
    });

    testWidgets('with reduced motion the screens only fade (no scale)', (tester) async {
      await pumpShellAt(tester, disableAnimations: true);

      await tester.tap(find.byWidgetPredicate((w) => w is ShellNavItemView && w.label == AppStrings.navCities.tr));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      final heading = find.descendant(of: find.byType(ShellPageHeadingView), matching: find.byType(AppFadeThrough));
      expect(find.descendant(of: heading, matching: find.byType(ScaleTransition)), findsNothing);
      expect(find.descendant(of: heading, matching: find.byType(FadeTransition)), findsWidgets);

      // Capped fade: done well before the normal 300 ms
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump();
      expect(find.text(AppStrings.headingDashboardTitle.tr), findsNothing);
      await tester.pumpAndSettle();
    });
  });
}
