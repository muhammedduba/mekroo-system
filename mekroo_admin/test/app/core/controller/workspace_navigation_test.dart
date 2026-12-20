import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';

import '../../../helpers/workspace_harness.dart';

void main() {
  setUpArabic();

  late WorkspaceHarness harness;
  setUp(() async {
    harness = WorkspaceHarness();
    await harness.load();
  });

  test('tabs: select, open the editor and go back (add mode off)', () async {
    await harness.on(WorkspaceEvent.tabSelected(WorkspaceTabEnum.cities));
    expect(harness.state.tab, WorkspaceTabEnum.cities);

    await harness.on(WorkspaceEvent.addModeToggled());
    await harness.on(WorkspaceEvent.editOpened());
    expect(harness.state.tab, WorkspaceTabEnum.edit);
    expect(harness.state.isAdding, isFalse);

    await harness.on(WorkspaceEvent.addModeToggled());
    expect(harness.state.isAdding, isTrue);
    await harness.on(WorkspaceEvent.backToRoutes());
    expect(harness.state.tab, WorkspaceTabEnum.routes);
    expect(harness.state.isAdding, isFalse);
  });

  test('changing the city selects its first route (or none) and leaves add mode', () async {
    await harness.on(WorkspaceEvent.addModeToggled());
    await harness.on(WorkspaceEvent.cityChanged('damascus'));
    expect(harness.state.currentCity!.id, 'damascus');
    expect(harness.state.selectedRouteId, isNull);
    expect(harness.state.isAdding, isFalse);

    await harness.on(WorkspaceEvent.cityChanged('aleppo'));
    expect(harness.state.selectedRouteId, 'a1');
  });

  test('search filters the current city routes by "name code"', () async {
    await harness.on(WorkspaceEvent.searchChanged('A/6'));
    expect(harness.state.visibleRoutes.map((r) => r.name), ['باص القلعة']);

    await harness.on(WorkspaceEvent.searchChanged('شمال'));
    expect(harness.state.visibleRoutes.map((r) => r.name), ['دائري شمالي']);

    await harness.on(WorkspaceEvent.searchChanged(''));
    expect(harness.state.visibleRoutes.length, 2);
  });

  test('selecting a route card leaves add mode', () async {
    await harness.on(WorkspaceEvent.addModeToggled());
    await harness.on(WorkspaceEvent.routeSelected('a6'));
    expect(harness.state.currentRoute!.id, 'a6');
    expect(harness.state.isAdding, isFalse);
  });

  test('a route of another city is not the current route', () async {
    await harness.on(WorkspaceEvent.cityChanged('damascus'));
    await harness.on(WorkspaceEvent.routeSelected('a1'));
    expect(harness.state.currentRoute, isNull);
  });

  test('"عرض المسارات" opens the routes of that city', () async {
    await harness.on(WorkspaceEvent.tabSelected(WorkspaceTabEnum.cities));
    await harness.on(WorkspaceEvent.cityRoutesViewed('damascus'));
    expect(harness.state.cityId, 'damascus');
    expect(harness.state.selectedRouteId, isNull);
    expect(harness.state.tab, WorkspaceTabEnum.routes);

    await harness.on(WorkspaceEvent.cityRoutesViewed('aleppo'));
    expect(harness.state.selectedRouteId, 'a1');
  });

  test('a toast clears after 4 s; a different message restarts the 4 s; the same one does not', () {
    fakeAsync((async) {
      final controller = WorkspaceHarness().controller;

      controller.on(event: WorkspaceEvent.toastShown('أ'));
      async.elapse(const Duration(seconds: 3));
      controller.on(event: WorkspaceEvent.toastShown('أ'));
      async.elapse(const Duration(milliseconds: 1001));
      expect(controller.state.value.toast, '', reason: 'the same message did not restart the timer');

      controller.on(event: WorkspaceEvent.toastShown('أ'));
      async.elapse(const Duration(seconds: 3));
      controller.on(event: WorkspaceEvent.toastShown('ب'));
      async.elapse(const Duration(seconds: 3));
      expect(controller.state.value.toast, 'ب', reason: 'a different message restarted the 4 s');
      async.elapse(const Duration(seconds: 1));
      expect(controller.state.value.toast, '');
    });
  });
}
