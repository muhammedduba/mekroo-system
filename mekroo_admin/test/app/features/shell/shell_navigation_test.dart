import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/features/cities/design/page/cities_page.dart';
import 'package:mekroo_admin/app/features/dashboard/design/page/dashboard_page.dart';
import 'package:mekroo_admin/app/features/routes/edit/design/page/route_edit_page.dart';
import 'package:mekroo_admin/app/features/routes/list/design/page/routes_page.dart';
import 'package:mekroo_admin/app/features/settings/design/page/settings_page.dart';
import 'package:mekroo_admin/app/features/shell/design/page/views/shell_nav_item_view.dart';
import 'package:mekroo_admin/app/routes/app_pages.dart';

import '../../../helpers/pump_app.dart';

WorkspaceController get _workspace => Get.find<WorkspaceController>();

String get _address => Get.find<AppPages>().urlState.path;

ShellNavItemView _navItem(WidgetTester tester, String labelKey) => tester.widget<ShellNavItemView>(
  find.byWidgetPredicate((widget) => widget is ShellNavItemView && widget.label == labelKey.tr),
);

/// What the browser engine sends on back / forward / a typed address.
Future<void> _browserGoTo(WidgetTester tester, String path) async {
  final message = const JSONMethodCodec().encodeMethodCall(
    MethodCall('pushRouteInformation', {'location': path, 'state': null}),
  );
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage('flutter/navigation', message, (_) {});
  await tester.pumpAndSettle();
}

void main() {
  tearDown(Get.reset);

  final screens = {
    WorkspaceTabEnum.dashboard: DashboardPage,
    WorkspaceTabEnum.routes: RoutesPage,
    WorkspaceTabEnum.edit: RouteEditPage,
    WorkspaceTabEnum.cities: CitiesPage,
    WorkspaceTabEnum.settings: SettingsPage,
  };

  for (final MapEntry(key: tab, value: page) in screens.entries) {
    testWidgets('opening ${tab.path} shows that screen (N1)', (tester) async {
      await pumpShellAt(tester, path: tab.path);

      expect(find.byType(page), findsOneWidget);
      expect(_workspace.state.value.tab, tab);
      expect(_address, tab.path);
      // The edit screen title is also its breadcrumb name
      expect(find.text(tab.titleKey.tr), tab == WorkspaceTabEnum.edit ? findsNWidgets(2) : findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the edit screen keeps "المسارات" active without its dot', (tester) async {
    await pumpShellAt(tester, path: WorkspaceTabEnum.edit.path);

    final routes = _navItem(tester, AppStrings.navRoutes);
    expect(routes.isActive, isTrue);
    expect(routes.isCurrent, isFalse);
    expect(_navItem(tester, AppStrings.navDashboard).isActive, isFalse);

    // Breadcrumb and title both read "تعديل المسار"
    expect(AppStrings.screenEdit.tr, AppStrings.headingEditTitle.tr);
    expect(find.text(AppStrings.screenEdit.tr), findsNWidgets(2));
  });

  testWidgets('an unknown address shows the dashboard at / (N2)', (tester) async {
    await pumpShellAt(tester, path: '/abc');

    expect(find.byType(DashboardPage), findsOneWidget);
    expect(_address, '/');
  });

  testWidgets('the sidebar opens a screen and its address; the heading fades through (N3, N6)', (tester) async {
    await pumpShellAt(tester);

    await tester.tap(find.text(AppStrings.navCities.tr));
    // One frame to start the transition, then its 300 ms
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(find.text(AppStrings.headingDashboardTitle.tr), findsNothing);
    expect(find.text(AppStrings.headingCitiesTitle.tr), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.byType(CitiesPage), findsOneWidget);
    expect(_address, '/cities');
    expect(_navItem(tester, AppStrings.navCities).isCurrent, isTrue);
  });

  testWidgets('browser back and forward change only the screen (N4)', (tester) async {
    await pumpShellAt(tester, path: WorkspaceTabEnum.edit.path);
    _workspace.on(event: WorkspaceEvent.addModeToggled());
    await tester.pumpAndSettle();
    final before = _workspace.state.value;

    await _browserGoTo(tester, '/routes');
    expect(find.byType(RoutesPage), findsOneWidget);
    expect(_workspace.state.value.tab, WorkspaceTabEnum.routes);
    expect(_workspace.state.value.isAdding, before.isAdding);
    expect(_workspace.state.value.selectedRouteId, before.selectedRouteId);

    await _browserGoTo(tester, '/routes/edit');
    expect(find.byType(RouteEditPage), findsOneWidget);
    expect(_workspace.state.value.tab, WorkspaceTabEnum.edit);
    expect(_workspace.state.value.isAdding, isTrue);
  });

  testWidgets('a screen opened by an action in the app updates the address', (tester) async {
    await pumpShellAt(tester, path: WorkspaceTabEnum.cities.path);

    _workspace.on(event: WorkspaceEvent.cityRoutesViewed('aleppo'));
    await tester.pumpAndSettle();

    expect(find.byType(RoutesPage), findsOneWidget);
    expect(_address, '/routes');
    expect(_navItem(tester, AppStrings.navRoutes).isCurrent, isTrue);
  });

  testWidgets('choosing the current screen changes nothing (N5)', (tester) async {
    await pumpShellAt(tester);
    final before = _workspace.state.value;

    await tester.tap(find.byWidgetPredicate((w) => w is ShellNavItemView && w.label == AppStrings.navDashboard.tr));
    await tester.pumpAndSettle();

    expect(_workspace.state.value, before);
    expect(_address, '/');
  });

  testWidgets('unsaved edits survive screen changes, with no leave warning reset (N7)', (tester) async {
    final harness = await pumpShellAt(tester);
    _workspace.on(event: WorkspaceEvent.transferChanged(7));
    await tester.pumpAndSettle();

    await tester.tap(find.text(AppStrings.navSettings.tr));
    await tester.pumpAndSettle();
    await _browserGoTo(tester, '/');

    expect(_workspace.state.value.dirty, isTrue);
    expect(_workspace.state.value.data.transfer, 7);
    expect(harness.browser.leaveWarnings, [true]);
  });
}
