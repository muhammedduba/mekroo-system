import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';

import '../../../helpers/workspace_harness.dart';

void main() {
  setUpArabic();

  late WorkspaceHarness harness;
  setUp(() async {
    harness = WorkspaceHarness();
    await harness.load();
  });

  test('creating a city appends it and makes it current', () async {
    await harness.on(WorkspaceEvent.cityCreated(name: ' حمص ', lat: 34.73, lng: 36.71));

    final city = harness.state.data.cities.last;
    expect(city.id, 'new1');
    expect(city.name, 'حمص');
    expect((city.lat, city.lng), (34.73, 36.71));
    expect(harness.state.cityId, 'new1');
    expect(harness.state.currentCity, city);
    expect(harness.state.dirty, isTrue);
  });

  test('an empty city name is ignored', () async {
    await harness.on(WorkspaceEvent.cityCreated(name: '  ', lat: 0, lng: 0));
    expect(harness.state.data.cities.length, 2);
  });

  test('renaming and moving a city center (clamped)', () async {
    await harness.on(WorkspaceEvent.cityRenamed(cityId: 'damascus', name: 'دمشق القديمة'));
    await harness.on(WorkspaceEvent.cityLatChanged(cityId: 'damascus', lat: -95));
    await harness.on(WorkspaceEvent.cityLngChanged(cityId: 'damascus', lng: 181));

    final damascus = harness.state.data.cities[1];
    expect(damascus.name, 'دمشق القديمة');
    expect(damascus.lat, -85);
    expect(damascus.lng, 180);
  });

  test('a city with routes cannot be deleted', () async {
    await harness.on(WorkspaceEvent.cityDeleteRequested('aleppo'));

    expect(harness.messages.toasts.single, 'احذف مسارات المدينة أولًا');
    expect(harness.messages.questions, isEmpty);
    expect(harness.state.data.cities.length, 2);
  });

  test('the last city cannot be deleted', () async {
    await harness.on(WorkspaceEvent.cityDeleteRequested('damascus'));
    expect(harness.state.data.cities.length, 1);

    await harness.on(WorkspaceEvent.routeDeleteRequested());
    await harness.on(WorkspaceEvent.routeSelected('a6'));
    await harness.on(WorkspaceEvent.routeDeleteRequested());
    await harness.on(WorkspaceEvent.cityDeleteRequested('aleppo'));

    expect(harness.messages.toasts.last, 'يجب الإبقاء على مدينة واحدة');
    expect(harness.state.data.cities.length, 1);
  });

  test('deleting asks "حذف المدينة؟": confirm removes it, decline keeps it', () async {
    harness.messages.answers.add(false);
    await harness.on(WorkspaceEvent.cityDeleteRequested('damascus'));
    expect(harness.messages.questions.single, 'حذف المدينة؟');
    expect(harness.state.data.cities.length, 2);

    await harness.on(WorkspaceEvent.cityDeleteRequested('damascus'));
    expect(harness.state.data.cities.map((c) => c.id), ['aleppo']);
  });

  test('deleting the current city falls back to the first city', () async {
    await harness.on(WorkspaceEvent.cityChanged('damascus'));
    await harness.on(WorkspaceEvent.cityDeleteRequested('damascus'));

    expect(harness.state.cityId, 'damascus');
    expect(harness.state.currentCity!.id, 'aleppo');
  });

  test('transfer is stored as typed (not clamped) and marks dirty', () async {
    await harness.on(WorkspaceEvent.transferChanged(90));
    expect(harness.state.data.transfer, 90);
    expect(harness.state.dirty, isTrue);
  });
}
