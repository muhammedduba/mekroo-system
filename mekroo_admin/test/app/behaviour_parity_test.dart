import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_icon_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_select_layout.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/features/routes/edit/design/page/views/route_point_card_view.dart';

import '../helpers/network_builders.dart';
import '../helpers/pump_app.dart';
import '../helpers/reference_reader.dart';

/// The behaviour checklist (specs/009-polish-and-parity/contracts/polish-ui.md §6): the original's rules,
/// each driven through the screens of the real app, with the expected values of the original's own code.
WorkspaceController get _workspace => Get.find<WorkspaceController>();

Finder _icon(String tooltip) =>
    find.byWidgetPredicate((widget) => widget is AppIconButtonLayout && widget.tooltip == tooltip);

/// The point card holding the name field [name].
Finder _pointCard(String name) =>
    find.ancestor(of: find.widgetWithText(TextField, name), matching: find.byType(RoutePointCardView));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

/// Chooses [label] in the editor's status select.
Future<void> _chooseStatus(WidgetTester tester, String label) async {
  final status = find.descendant(
    of: find.byWidgetPredicate((widget) => widget is AppSelectLayout),
    matching: find.byWidgetPredicate((widget) => widget is DropdownButton),
  );
  await _tap(tester, status);
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

List<String> _a1Nodes() =>
    _workspace.state.value.data.routes.firstWhere((r) => r.code == 'A/1').nodes.map((n) => n.name).toList();

void main() {
  setUpAll(preloadAppFonts);
  tearDown(Get.reset);

  testWidgets('1. A/1 on the dashboard: 29 in the durations chart, 13.2 km in all', (tester) async {
    await pumpShellAt(tester, height: 1600);
    expect(find.text('29'), findsWidgets);
    expect(find.textContaining('13.2'), findsOneWidget);
  });

  testWidgets('1. A/1 on the routes screen: 29 minutes and 8.3 km on the card, summary, bar and preview', (
    tester,
  ) async {
    await pumpShellAt(tester, path: '/routes', height: 1600);
    // The card, then the summary and the map's bottom bar
    expect(find.text('29 دقيقة تقريبًا', findRichText: true), findsOneWidget);
    expect(find.text('29 دقيقة', findRichText: true), findsNWidgets(2));
    expect(find.text('8.3 كم', findRichText: true), findsNWidgets(2));

    // The phone preview
    await _tap(tester, find.text(AppStrings.preview.tr));
    expect(find.textContaining('29 دقيقة تقريبًا · 8.3 كم', findRichText: true), findsOneWidget);
  });

  testWidgets('2. "تحريك لأعلى" raises the point in the stored and exported order', (tester) async {
    final harness = await pumpShellAt(tester, path: '/routes/edit', height: 1600);
    expect(_a1Nodes().take(2), ['ساحة الجامعة', 'أدونيس']);

    // The origin (drawn at the bottom) moves up: nodes[0] and nodes[1] swap
    await _tap(tester, find.descendant(of: _pointCard('ساحة الجامعة'), matching: _icon(AppStrings.moveUp.tr)));
    expect(_a1Nodes().take(2), ['أدونيس', 'ساحة الجامعة']);

    await _tap(tester, find.widgetWithText(AppButtonLayout, AppStrings.exportData.tr));
    final exported = jsonDecode(harness.downloads.files.single.text) as Map<String, dynamic>;
    final a1 = (exported['routes'] as List).cast<Map<String, dynamic>>().firstWhere((r) => r['code'] == 'A/1');
    expect((a1['nodes'] as List).take(2).map((n) => n['name']), ['أدونيس', 'ساحة الجامعة']);
  });

  testWidgets('3. deleting a point that leaves fewer than 2 makes an active route a draft', (tester) async {
    await pumpShellAt(tester, path: '/routes/edit', height: 1600);
    await _chooseStatus(tester, AppStrings.statusActive.tr);
    RouteStatusEnum status() => _workspace.state.value.currentRoute!.status;
    expect(status(), RouteStatusEnum.active);

    // 7 → 2 points: still active
    for (var i = 0; i < 5; i++) {
      await _tap(tester, _icon(AppStrings.deletePoint.tr));
    }
    expect(_workspace.state.value.currentRoute!.nodes, hasLength(2));
    expect(status(), RouteStatusEnum.active);

    // 2 → 1: draft
    await _tap(tester, _icon(AppStrings.deletePoint.tr));
    expect(_workspace.state.value.currentRoute!.nodes, hasLength(1));
    expect(status(), RouteStatusEnum.draft);
  });

  testWidgets('4. a route with fewer than 2 points cannot be activated', (tester) async {
    await pumpShellAt(
      tester,
      path: '/routes/edit',
      height: 1600,
      configure: (harness) => harness.repository.seed(testNetwork([testLine('r1', code: 'R/1', points: 1)]), 1),
    );
    await _chooseStatus(tester, AppStrings.statusActive.tr);

    expect(find.text(AppStrings.activationNeedsPoints.tr), findsOneWidget);
    expect(_workspace.state.value.currentRoute!.status, RouteStatusEnum.draft);
    await tester.pump(const Duration(milliseconds: AppConstants.toastDuration));
    await tester.pumpAndSettle();
  });

  testWidgets('5. a city with routes cannot be deleted', (tester) async {
    await pumpShellAt(tester, path: '/cities');
    // Aleppo has routes
    await _tap(tester, _icon(AppStrings.deleteCity.tr));
    expect(find.text(AppStrings.deleteCityHasRoutes.tr), findsOneWidget);
    expect(_workspace.state.value.data.cities, hasLength(2));
    await tester.pump(const Duration(milliseconds: AppConstants.toastDuration));
    await tester.pumpAndSettle();
  });

  testWidgets('5. the last city cannot be deleted', (tester) async {
    await pumpShellAt(
      tester,
      path: '/cities',
      configure: (harness) => harness.repository.seed(testNetwork(const [], cities: const [testAleppo]), 1),
    );
    await _tap(tester, _icon(AppStrings.deleteCity.tr));
    expect(find.text(AppStrings.deleteCityLast.tr), findsOneWidget);
    expect(_workspace.state.value.data.cities, hasLength(1));
    await tester.pump(const Duration(milliseconds: AppConstants.toastDuration));
    await tester.pumpAndSettle();
  });

  testWidgets('6, 7. the save-state pill and the leave warning follow unsaved edits', (tester) async {
    final harness = await pumpShellAt(tester, path: '/settings');
    expect(find.text(AppStrings.saveStateInitial.tr), findsOneWidget);
    expect(harness.browser.isLeaveWarning, isFalse);

    await tester.enterText(find.byType(TextField), '7');
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.saveStateUnsaved.tr), findsOneWidget);
    expect(harness.browser.isLeaveWarning, isTrue);

    await _tap(tester, find.widgetWithText(AppButtonLayout, AppStrings.saveChanges.tr));
    expect(find.text(AppStrings.saveStateSaved.tr), findsOneWidget);
    expect(harness.browser.isLeaveWarning, isFalse);
    await tester.pump(const Duration(milliseconds: AppConstants.toastDuration));
    await tester.pumpAndSettle();
  });

  testWidgets('8. each save sends the current revision and gets it + 1', (tester) async {
    await pumpShellAt(tester, path: '/settings');
    expect(_workspace.state.value.revision, 0);

    for (final expected in [1, 2]) {
      await tester.enterText(find.byType(TextField), '$expected');
      await tester.pumpAndSettle();
      await _tap(tester, find.widgetWithText(AppButtonLayout, AppStrings.saveChanges.tr));
      expect(_workspace.state.value.revision, expected);
      await tester.pump(const Duration(milliseconds: AppConstants.toastDuration));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('9. a 409 shows the original message and keeps the edits unsaved', (tester) async {
    await pumpShellAt(tester, path: '/settings', configure: (harness) => harness.repository.simulateConflict = true);
    await tester.enterText(find.byType(TextField), '7');
    await tester.pumpAndSettle();
    await _tap(tester, find.widgetWithText(AppButtonLayout, AppStrings.saveChanges.tr));

    expect(find.text('تغيرت البيانات في نافذة أخرى. أعد تحميل الصفحة قبل الحفظ.'), findsOneWidget);
    expect(_workspace.state.value.dirty, isTrue);
    expect(find.text(AppStrings.saveStateUnsaved.tr), findsOneWidget);
  });

  testWidgets('10. the export file is byte-identical to the original exportData()', (tester) async {
    final harness = await pumpShellAt(tester);
    await _tap(tester, find.widgetWithText(AppButtonLayout, AppStrings.exportData.tr));

    final file = harness.downloads.files.single;
    expect(file.fileName, 'mekroo-network.json');
    // Produced by Node from the original page code (specs/002-network-data T028)
    expect(file.text, ReferenceReader.project('test/fixtures/demo_export.json'));
    expect(
      utf8.encode(file.text),
      hasLength(utf8.encode(ReferenceReader.project('test/fixtures/demo_export.json')).length),
    );
    // Keyboard and mouse leave nothing pending
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  });
}
