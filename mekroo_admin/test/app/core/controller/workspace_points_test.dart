import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';

import '../../../helpers/workspace_harness.dart';

void main() {
  setUpArabic();

  late WorkspaceHarness harness;
  setUp(() async {
    harness = WorkspaceHarness();
    await harness.load();
  });

  List<String> ids() => harness.route('a1').nodes.map((n) => n.id).toList();

  test('a map click appends "نقطة 8" with stop 0.5 and a new id', () async {
    await harness.on(WorkspaceEvent.pointAdded(lat: 36.2, lng: 37.1));

    final added = harness.route('a1').nodes.last;
    expect(harness.route('a1').nodes.length, 8);
    expect(added.id, 'new1');
    expect(added.name, 'نقطة 8');
    expect(added.lat, 36.2);
    expect(added.lng, 37.1);
    expect(added.stop, 0.5);
    expect(harness.state.dirty, isTrue);
  });

  test('without a current route the map adds and moves nothing (and stays clean)', () async {
    await harness.on(WorkspaceEvent.cityChanged('damascus'));
    final before = harness.state.data;

    await harness.on(WorkspaceEvent.pointAdded(lat: 33.5, lng: 36.2));
    await harness.on(WorkspaceEvent.pointMoved(pointId: 'p0', lat: 1, lng: 1));
    expect(harness.state.data, before);
    expect(harness.state.dirty, isFalse);
  });

  test('dragging a pin moves the point', () async {
    await harness.on(WorkspaceEvent.pointMoved(pointId: 'p2', lat: 36.21, lng: 37.14));
    final moved = harness.route('a1').nodes[2];
    expect((moved.lat, moved.lng), (36.21, 37.14));
  });

  test('renaming a point', () async {
    await harness.on(WorkspaceEvent.pointRenamed(pointId: 'p0', name: 'الجامعة'));
    expect(harness.route('a1').nodes.first.name, 'الجامعة');
  });

  test('deleting a point of an active 2-point route demotes it to draft', () async {
    for (final id in ['p6', 'p5', 'p4', 'p3', 'p2']) {
      await harness.on(WorkspaceEvent.pointDeleted(id));
    }
    await harness.on(WorkspaceEvent.routeStatusChanged(RouteStatusEnum.active));
    expect(harness.route('a1').status, RouteStatusEnum.active);

    await harness.on(WorkspaceEvent.pointDeleted('p1'));
    expect(ids(), ['p0']);
    expect(harness.route('a1').status, RouteStatusEnum.draft);
  });

  test('deleting a point of an active 3-point route keeps it active', () async {
    for (final id in ['p6', 'p5', 'p4', 'p3']) {
      await harness.on(WorkspaceEvent.pointDeleted(id));
    }
    await harness.on(WorkspaceEvent.routeStatusChanged(RouteStatusEnum.active));
    await harness.on(WorkspaceEvent.pointDeleted('p2'));
    expect(harness.route('a1').status, RouteStatusEnum.active);
  });

  test('"move up" swaps with the next index, "move down" with the previous one', () async {
    await harness.on(WorkspaceEvent.pointsReordered(index: 0, step: 1));
    expect(ids().take(3), ['p1', 'p0', 'p2']);

    await harness.on(WorkspaceEvent.pointsReordered(index: 1, step: -1));
    expect(ids().take(3), ['p0', 'p1', 'p2']);
  });

  test('moving the destination up or the origin down is ignored', () async {
    final before = harness.state.data;
    await harness.on(WorkspaceEvent.pointsReordered(index: 6, step: 1));
    await harness.on(WorkspaceEvent.pointsReordered(index: 0, step: -1));
    expect(harness.state.data, before);
  });

  test('latitude, longitude and stop are clamped', () async {
    await harness.on(WorkspaceEvent.pointLatChanged(pointId: 'p0', lat: 90));
    await harness.on(WorkspaceEvent.pointLngChanged(pointId: 'p0', lng: -200));
    await harness.on(WorkspaceEvent.pointStopChanged(pointId: 'p0', stop: 75));

    final point = harness.route('a1').nodes.first;
    expect(point.lat, 85);
    expect(point.lng, -180);
    expect(point.stop, 60);

    await harness.on(WorkspaceEvent.pointStopChanged(pointId: 'p0', stop: -1));
    expect(harness.route('a1').nodes.first.stop, 0);
  });
}
