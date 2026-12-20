import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/constant/app_urls.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/features/shell/design/controller/shell_controller.dart';
import 'package:mekroo_admin/app/features/shell/design/controller/shell_event.dart';

import '../../../helpers/fake_browser_service.dart';
import '../../../helpers/workspace_harness.dart';

/// Records the addresses the shell asks for.
class _RecordingRouter extends Fake implements StackRouter {
  final List<String> paths = [];

  @override
  Future<void> navigatePath(String path, {bool includePrefixMatches = false, OnNavigationFailure? onFailure}) async {
    paths.add(path);
  }
}

class _Shell {
  final workspace = WorkspaceHarness();
  final router = _RecordingRouter();
  final browser = FakeBrowserService();

  late final controller = ShellController(router, workspace.controller, browser);

  /// Loads the workspace, starts the shell and reports the first screen like the tabs router.
  Future<void> start({WorkspaceTabEnum firstTab = WorkspaceTabEnum.dashboard}) async {
    await workspace.load();
    controller.on(event: ShellEvent.started());
    controller.on(event: ShellEvent.routeChanged(firstTab));
    await pumpEventQueue();
  }
}

void main() {
  setUpArabic();

  test('a screen shown by the router becomes the workspace screen, without asking the router again', () async {
    final shell = _Shell();
    await shell.start();

    shell.controller.on(event: ShellEvent.routeChanged(WorkspaceTabEnum.cities));
    await pumpEventQueue();

    expect(shell.controller.state.value.routedTab, WorkspaceTabEnum.cities);
    expect(shell.workspace.state.tab, WorkspaceTabEnum.cities);
    expect(shell.router.paths, isEmpty);
  });

  test('browser back / forward only changes the screen (add mode and selection untouched)', () async {
    final shell = _Shell();
    await shell.start(firstTab: WorkspaceTabEnum.edit);
    await shell.workspace.on(WorkspaceEvent.addModeToggled());
    final before = shell.workspace.state;

    shell.controller.on(event: ShellEvent.routeChanged(WorkspaceTabEnum.routes));
    await pumpEventQueue();

    expect(shell.workspace.state.tab, WorkspaceTabEnum.routes);
    expect(shell.workspace.state.isAdding, before.isAdding);
    expect(shell.workspace.state.selectedRouteId, before.selectedRouteId);
    expect(shell.workspace.state.cityId, before.cityId);
  });

  test('screen changes made by the app become one address each', () async {
    final shell = _Shell();
    await shell.start();

    await shell.workspace.on(WorkspaceEvent.editOpened());
    expect(shell.router.paths, ['/routes/edit']);

    // The router confirms; nothing more is asked
    shell.controller.on(event: ShellEvent.routeChanged(WorkspaceTabEnum.edit));
    await shell.workspace.on(WorkspaceEvent.backToRoutes());
    expect(shell.router.paths, ['/routes/edit', '/routes']);

    shell.controller.on(event: ShellEvent.routeChanged(WorkspaceTabEnum.routes));
    await shell.workspace.on(WorkspaceEvent.cityRoutesViewed('damascus'));
    expect(shell.router.paths, ['/routes/edit', '/routes'], reason: 'already on the routes screen');

    shell.controller.on(event: ShellEvent.navItemPressed(WorkspaceTabEnum.cities));
    await pumpEventQueue();
    expect(shell.router.paths.last, '/cities');

    shell.controller.on(event: ShellEvent.routeChanged(WorkspaceTabEnum.cities));
    await shell.workspace.on(WorkspaceEvent.routeCreated(name: 'دائري جنوبي', code: 'A/2'));
    expect(shell.router.paths.last, '/routes/edit');
  });

  test('choosing the current screen in the sidebar does nothing', () async {
    final shell = _Shell();
    await shell.start();
    final before = shell.workspace.state;

    shell.controller.on(event: ShellEvent.navItemPressed(WorkspaceTabEnum.dashboard));
    await pumpEventQueue();

    expect(shell.workspace.state, before);
    expect(shell.router.paths, isEmpty);
  });

  test('nothing is sent to the router before the tabs report their first screen', () async {
    final shell = _Shell();
    await shell.workspace.load();
    shell.controller.on(event: ShellEvent.started());

    await shell.workspace.on(WorkspaceEvent.tabSelected(WorkspaceTabEnum.settings));
    expect(shell.router.paths, isEmpty);
  });

  test('the leave warning follows unsaved edits', () async {
    final shell = _Shell();
    await shell.start();
    expect(shell.browser.isLeaveWarning, isFalse);

    await shell.workspace.on(WorkspaceEvent.transferChanged(5));
    expect(shell.browser.leaveWarnings, [true]);

    // Unrelated changes write nothing
    await shell.workspace.on(WorkspaceEvent.searchChanged('A'));
    expect(shell.browser.leaveWarnings, [true]);

    await shell.workspace.on(WorkspaceEvent.saveRequested());
    expect(shell.browser.leaveWarnings, [true, false]);
  });

  test('export and save are forwarded to the workspace', () async {
    final shell = _Shell();
    await shell.start();
    await shell.workspace.on(WorkspaceEvent.transferChanged(4));

    shell.controller.on(event: ShellEvent.exportPressed());
    expect(shell.workspace.downloads.files.single.fileName, 'mekroo-network.json');

    shell.controller.on(event: ShellEvent.savePressed());
    await pumpEventQueue();
    expect(shell.workspace.state.revision, 1);
    expect(shell.workspace.state.dirty, isFalse);
  });

  test('the side-tip link opens the app design in a new tab, sign-in replaces the page', () async {
    final shell = _Shell();
    await shell.start();

    shell.controller.on(event: ShellEvent.appDesignPressed());
    shell.controller.on(event: ShellEvent.signInPressed());

    expect(shell.browser.newTabs, [AppUrls.appDesign]);
    expect(shell.browser.windowPaths, [AppUrls.signIn]);
  });

  testWidgets('the brand scrolls the page back to the top', (tester) async {
    final shell = _Shell();
    await tester.runAsync(shell.start);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          controller: shell.controller.scrollController,
          child: const SizedBox(height: 5000),
        ),
      ),
    );
    shell.controller.scrollController.jumpTo(1200);

    shell.controller.on(event: ShellEvent.brandPressed(duration: const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    expect(shell.controller.scrollController.offset, 0);

    shell.controller.scrollController.jumpTo(800);
    shell.controller.on(event: ShellEvent.brandPressed(duration: Duration.zero));
    expect(shell.controller.scrollController.offset, 0);
  });
}
