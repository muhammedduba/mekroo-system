import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';
import 'package:mekroo_admin/app/features/dashboard/design/page/dashboard_page.dart';
import 'package:mekroo_admin/app/routes/app_pages.dart';
import 'package:mekroo_admin/app/routes/app_pages.gr.dart';

import '../../helpers/pump_app.dart';

void main() {
  tearDown(Get.reset);

  test('the shell is the initial route at / with one child per screen, in the tab order', () {
    final router = AppPages();
    final shell = router.routes.firstWhere((route) => route.initial);
    expect(shell.name, ShellRoute.name);
    expect(shell.path, AppRoutes.home);

    final children = shell.children!;
    expect(children.map((route) => route.name), AppPages.shellTabs.map((route) => route.routeName));
    expect(children.length, WorkspaceTabEnum.values.length);
    for (final tab in WorkspaceTabEnum.values) {
      final childPath = children[tab.index].path;
      expect(childPath.isEmpty ? AppRoutes.home : '${AppRoutes.home}$childPath', tab.path);
    }
  });

  test('every address maps back to its screen, unknown ones to the dashboard', () {
    for (final tab in WorkspaceTabEnum.values) {
      expect(WorkspaceTabEnum.fromPath(tab.path), tab);
    }
    expect(WorkspaceTabEnum.fromPath('/does-not-exist'), WorkspaceTabEnum.dashboard);
    expect(WorkspaceTabEnum.fromPath('/cities/'), WorkspaceTabEnum.cities);
  });

  test('the start address is normalized before the router reads it (no history entry for a redirect)', () {
    expect(WorkspaceTabEnum.knownPathOf('/'), '/');
    expect(WorkspaceTabEnum.knownPathOf('/routes/edit'), '/routes/edit');
    expect(WorkspaceTabEnum.knownPathOf('/cities/'), '/cities');
    expect(WorkspaceTabEnum.knownPathOf('/abc'), '/');
    expect(WorkspaceTabEnum.knownPathOf('/routes/abc'), '/');
    expect(WorkspaceTabEnum.edit.navTab, WorkspaceTabEnum.routes);
    expect(WorkspaceTabEnum.navItems, [
      WorkspaceTabEnum.dashboard,
      WorkspaceTabEnum.routes,
      WorkspaceTabEnum.cities,
      WorkspaceTabEnum.settings,
    ]);
  });

  testWidgets('an unknown URL lands on the dashboard at /', (tester) async {
    await pumpShellAt(tester);

    final router = Get.find<AppPages>();
    await router.navigatePath('/does-not-exist');
    await tester.pumpAndSettle();

    expect(find.byType(DashboardPage), findsOneWidget);
    expect(router.urlState.path, AppRoutes.home);
    expect(tester.takeException(), isNull);
  });
}
