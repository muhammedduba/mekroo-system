import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';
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

  test('name, code and color update the current route and mark the workspace dirty', () async {
    await harness.on(WorkspaceEvent.routeNameChanged('دائري شمالي الجديد'));
    await harness.on(WorkspaceEvent.routeCodeChanged('A/10'));
    await harness.on(WorkspaceEvent.routeColorChanged('#ff0000'));

    final a1 = harness.route('a1');
    expect(a1.name, 'دائري شمالي الجديد');
    expect(a1.code, 'A/10');
    expect(a1.color, '#ff0000');
    expect(harness.route('a6').name, 'باص القلعة');
    expect(harness.state.dirty, isTrue);
  });

  test('speed is clamped to 1..120', () async {
    await harness.on(WorkspaceEvent.routeSpeedChanged(500));
    expect(harness.route('a1').speed, 120);
    await harness.on(WorkspaceEvent.routeSpeedChanged(0));
    expect(harness.route('a1').speed, 1);
  });

  test('activation needs two points: refused with the toast, otherwise applied', () async {
    await harness.on(WorkspaceEvent.routeCreated(name: 'دائري جنوبي', code: 'A/2'));
    final before = harness.state.data;

    await harness.on(WorkspaceEvent.routeStatusChanged(RouteStatusEnum.active));
    expect(harness.messages.toasts.last, 'أضف نقطتين على الأقل لتفعيل المسار');
    expect(harness.state.data, before);

    await harness.on(WorkspaceEvent.routeSelected('a1'));
    await harness.on(WorkspaceEvent.routeStatusChanged(RouteStatusEnum.active));
    expect(harness.route('a1').status, RouteStatusEnum.active);
  });

  test('an update with no current route still marks dirty and changes nothing', () async {
    await harness.on(WorkspaceEvent.cityChanged('damascus'));
    final before = harness.state.data;

    await harness.on(WorkspaceEvent.routeNameChanged('x'));
    expect(harness.state.data, before);
    expect(harness.state.dirty, isTrue);
  });

  test('deleting the route asks the original question; confirm removes it and clears the selection', () async {
    await harness.on(WorkspaceEvent.routeDeleteRequested());

    expect(harness.messages.questions.single, 'حذف هذا المسار وجميع نقاطه؟');
    expect(harness.state.data.routes.map((r) => r.id), ['a6']);
    expect(harness.state.selectedRouteId, isNull);
    expect(harness.state.dirty, isTrue);
  });

  test('declining the deletion changes nothing', () async {
    harness.messages.answers.add(false);
    await harness.on(WorkspaceEvent.routeDeleteRequested());

    expect(harness.state.data.routes.length, 2);
    expect(harness.state.selectedRouteId, 'a1');
    expect(harness.state.dirty, isFalse);
  });

  test('creating a route: trimmed, defaults, selected, search cleared, add mode, edit screen', () async {
    await harness.on(WorkspaceEvent.tabSelected(WorkspaceTabEnum.routes));
    await harness.on(WorkspaceEvent.searchChanged('A/6'));
    await harness.on(WorkspaceEvent.routeCreated(name: '  دائري جنوبي ', code: ' A/2 '));

    final created = harness.state.data.routes.last;
    expect(created.id, 'new1');
    expect(created.cityId, 'aleppo');
    expect(created.name, 'دائري جنوبي');
    expect(created.code, 'A/2');
    expect(created.color, '#34a853');
    expect(created.status, RouteStatusEnum.draft);
    expect(created.speed, 20);
    expect(created.nodes, isEmpty);

    expect(harness.state.selectedRouteId, 'new1');
    expect(harness.state.search, '');
    expect(harness.state.isAdding, isTrue);
    expect(harness.state.tab, WorkspaceTabEnum.edit);
    expect(harness.state.dirty, isTrue);
  });

  test('a route name made of spaces is ignored', () async {
    await harness.on(WorkspaceEvent.routeCreated(name: '   ', code: 'A/9'));
    expect(harness.state.data.routes.length, 2);
    expect(harness.state.dirty, isFalse);
  });
}
