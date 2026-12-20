import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/features/cities/design/controller/cities_controller.dart';
import 'package:mekroo_admin/app/features/cities/design/controller/cities_event.dart';
import 'package:mekroo_admin/app/features/cities/design/controller/cities_state.dart';
import 'package:mekroo_admin/app/features/network/data/models/city_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_model.dart';

import '../../../helpers/network_builders.dart';
import '../../../helpers/workspace_harness.dart';

void main() {
  setUpArabic();

  late WorkspaceHarness workspace;
  late CitiesController controller;

  Future<void> start({NetworkModel? saved}) async {
    workspace = WorkspaceHarness();
    if (saved != null) workspace.repository.seed(saved, 1);
    await workspace.load();
    controller = CitiesController(workspace.controller)..onInit();
  }

  tearDown(() => controller.onClose());

  CitiesState state() => controller.state.value;

  Future<void> on(CitiesEvent event) async {
    controller.on(event: event);
    await pumpEventQueue();
  }

  CityModel city(String id) => workspace.state.data.cities.firstWhere((city) => city.id == id);

  test('starts on the demo cities with their route counts', () async {
    await start();

    expect(state().cities.map((city) => city.name), ['حلب', 'دمشق']);
    expect(state().routeCountOf('aleppo'), 2);
    expect(state().routeCountOf('damascus'), 0);
  });

  test('follows the workspace: a new route counts at once', () async {
    await start();
    await workspace.on(WorkspaceEvent.cityChanged('damascus'));
    await workspace.on(WorkspaceEvent.routeCreated(name: 'خط', code: 'D/1'));

    expect(state().routeCountOf('damascus'), 1);
  });

  test('rename is kept as typed (empty too) and marks the workspace unsaved', () async {
    await start();

    await on(CitiesEvent.cityRenamed(cityId: 'aleppo', name: ' حلب الشهباء '));
    expect(city('aleppo').name, ' حلب الشهباء ');
    expect(state().cities.first.name, ' حلب الشهباء ');
    expect(workspace.state.dirty, isTrue);

    await on(CitiesEvent.cityRenamed(cityId: 'aleppo', name: ''));
    expect(city('aleppo').name, '');
  });

  test('coordinates are clamped: latitude −85..85, longitude −180..180', () async {
    await start();

    await on(CitiesEvent.cityLatChanged(cityId: 'damascus', lat: 100));
    await on(CitiesEvent.cityLngChanged(cityId: 'damascus', lng: -500));
    expect(city('damascus').lat, 85);
    expect(city('damascus').lng, -180);

    await on(CitiesEvent.cityLatChanged(cityId: 'damascus', lat: 33.5));
    expect(city('damascus').lat, 33.5);
    expect(workspace.state.dirty, isTrue);
  });

  test('view routes: the city becomes current with its first route, on the routes screen', () async {
    await start();
    await workspace.on(WorkspaceEvent.tabSelected(WorkspaceTabEnum.cities));

    await on(CitiesEvent.routesViewed('damascus'));
    expect(workspace.state.cityId, 'damascus');
    expect(workspace.state.selectedRouteId, isNull);
    expect(workspace.state.tab, WorkspaceTabEnum.routes);

    await on(CitiesEvent.routesViewed('aleppo'));
    expect(workspace.state.selectedRouteId, 'a1');
  });

  test('delete: refused while the city has routes', () async {
    await start();

    await on(CitiesEvent.deletePressed('aleppo'));
    expect(workspace.messages.toasts, [AppStrings.deleteCityHasRoutes.tr]);
    expect(workspace.messages.questions, isEmpty);
    expect(state().cities, hasLength(2));
  });

  test('delete: the last city is kept', () async {
    await start(saved: testNetwork(const [], cities: const [testDamascus]));

    await on(CitiesEvent.deletePressed('damascus'));
    expect(workspace.messages.toasts, [AppStrings.deleteCityLast.tr]);
    expect(workspace.messages.questions, isEmpty);
    expect(state().cities, hasLength(1));
  });

  test('delete: the routes guard comes before the last-city guard', () async {
    await start(
      saved: testNetwork([testLine('r', cityId: 'damascus')], cities: const [testDamascus]),
    );

    await on(CitiesEvent.deletePressed('damascus'));
    expect(workspace.messages.toasts, [AppStrings.deleteCityHasRoutes.tr]);
  });

  test('delete: asks first; cancel keeps the city, confirm removes it', () async {
    await start();

    workspace.messages.answers.add(false);
    await on(CitiesEvent.deletePressed('damascus'));
    expect(workspace.messages.questions, [AppStrings.confirmDeleteCity.tr]);
    expect(state().cities, hasLength(2));
    expect(workspace.state.dirty, isFalse);

    await on(CitiesEvent.deletePressed('damascus'));
    expect(state().cities.map((city) => city.id), ['aleppo']);
    expect(workspace.state.dirty, isTrue);
  });

  test('create: appended with the trimmed name, made current, the screen stays on the cities', () async {
    await start();
    await workspace.on(WorkspaceEvent.tabSelected(WorkspaceTabEnum.cities));

    await on(CitiesEvent.cityCreated(name: '  حمص ', lat: 34.73, lng: 36.71));
    expect(state().cities.last, const CityModel(id: 'new1', name: 'حمص', lat: 34.73, lng: 36.71));
    expect(state().routeCountOf('new1'), 0);
    expect(workspace.state.cityId, 'new1');
    expect(workspace.state.tab, WorkspaceTabEnum.cities);
    expect(workspace.state.dirty, isTrue);
  });

  test('create: a name of spaces adds nothing', () async {
    await start();

    await on(CitiesEvent.cityCreated(name: '   ', lat: 34.73, lng: 36.71));
    expect(state().cities, hasLength(2));
    expect(workspace.state.dirty, isFalse);
  });
}
