import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_number_field_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_text_field_layout.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/features/network/data/models/city_model.dart';
import 'package:mekroo_admin/app/routes/app_pages.dart';

import '../../../helpers/network_builders.dart';
import '../../../helpers/pump_app.dart';

WorkspaceController get _workspace => Get.find<WorkspaceController>();

CityModel _city(String id) => _workspace.state.value.data.cities.firstWhere((city) => city.id == id);

/// The [index]th row's name field.
Finder _name(int index) => find
    .descendant(
      of: find.byWidgetPredicate((w) => w is AppTextFieldLayout && w.semanticsLabel == AppStrings.cityName.tr),
      matching: find.byType(TextField),
    )
    .at(index);

/// The [index]th row's coordinate field labelled [label].
Finder _coordinate(String label, int index) => find
    .descendant(
      of: find.byWidgetPredicate((w) => w is AppNumberFieldLayout && w.semanticsLabel == label),
      matching: find.byType(TextField),
    )
    .at(index);

Finder _delete(int index) => find.byTooltip(AppStrings.deleteCity.tr).at(index);

String _text(WidgetTester tester, Finder field) => tester.widget<TextField>(field).controller!.text;

Future<void> _waitToast(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: AppConstants.toastDuration));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(preloadAppFonts);
  tearDown(Get.reset);

  testWidgets('the demo rows: names, route counts and map centres', (tester) async {
    await pumpShellAt(tester, path: '/cities');

    expect(_text(tester, _name(0)), 'حلب');
    expect(_text(tester, _name(1)), 'دمشق');
    expect(find.text('2'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(_text(tester, _coordinate(AppStrings.latitude.tr, 0)), '36.205');
    expect(_text(tester, _coordinate(AppStrings.longitude.tr, 0)), '37.138');
    expect(_text(tester, _coordinate(AppStrings.latitude.tr, 1)), '33.5138');
    expect(_text(tester, _coordinate(AppStrings.longitude.tr, 1)), '36.2765');
  });

  testWidgets('renaming applies on each key, marks the workspace unsaved and reaches the routes toolbar', (
    tester,
  ) async {
    await pumpShellAt(tester, path: '/cities');

    await tester.enterText(_name(0), 'حلب الشهباء');
    await tester.pumpAndSettle();
    expect(_city('aleppo').name, 'حلب الشهباء');
    expect(find.text(AppStrings.saveStateUnsaved.tr), findsOneWidget);

    await tester.enterText(_name(0), '');
    await tester.pumpAndSettle();
    expect(_city('aleppo').name, '', reason: 'kept as typed');

    await tester.enterText(_name(0), 'حلب الشهباء');
    await tester.tap(find.text(AppStrings.viewRoutes.tr).first);
    await tester.pumpAndSettle();
    expect(find.text('حلب الشهباء'), findsWidgets, reason: 'the city select of the routes toolbar');
  });

  testWidgets('coordinates keep −85..85 / −180..180, empty gives 0, the arrows step by 0.0001', (tester) async {
    await pumpShellAt(tester, path: '/cities');
    final lat = _coordinate(AppStrings.latitude.tr, 1);
    final lng = _coordinate(AppStrings.longitude.tr, 1);

    await tester.enterText(lat, '100');
    await tester.pumpAndSettle();
    expect(_city('damascus').lat, 85);
    expect(_text(tester, lat), '85');

    await tester.enterText(lng, '-500');
    await tester.pumpAndSettle();
    expect(_city('damascus').lng, -180);

    await tester.enterText(lat, '');
    await tester.pumpAndSettle();
    expect(_city('damascus').lat, 0);
    expect(_text(tester, lat), '0');

    await tester.enterText(lat, '33.5');
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(_city('damascus').lat, closeTo(33.5001, 1e-9));
    expect(find.text(AppStrings.saveStateUnsaved.tr), findsOneWidget);
  });

  testWidgets('"عرض المسارات" opens /routes on that city with its first route (none for دمشق)', (tester) async {
    await pumpShellAt(tester, path: '/cities');

    await tester.tap(find.text(AppStrings.viewRoutes.tr).at(1));
    await tester.pumpAndSettle();
    expect(Get.find<AppPages>().urlState.path, '/routes');
    expect(_workspace.state.value.cityId, 'damascus');
    expect(_workspace.state.value.selectedRouteId, isNull);
    expect(_workspace.state.value.dirty, isFalse, reason: 'navigation is not an edit');

    await tester.tap(find.text(AppStrings.navCities.tr).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.viewRoutes.tr).first);
    await tester.pumpAndSettle();
    expect(_workspace.state.value.cityId, 'aleppo');
    expect(_workspace.state.value.selectedRouteId, 'a1');
  });

  testWidgets('a city with routes is not deleted: the toast "احذف مسارات المدينة أولًا"', (tester) async {
    await pumpShellAt(tester, path: '/cities');

    await tester.tap(_delete(0));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.deleteCityHasRoutes.tr), findsOneWidget);
    expect(find.text(AppStrings.confirmDeleteCity.tr), findsNothing);
    expect(_workspace.state.value.data.cities, hasLength(2));
    await _waitToast(tester);
  });

  testWidgets('the last city is kept: the toast "يجب الإبقاء على مدينة واحدة"', (tester) async {
    await pumpShellAt(
      tester,
      path: '/cities',
      configure: (harness) => harness.repository.seed(testNetwork(const [], cities: const [testDamascus]), 1),
    );

    await tester.tap(_delete(0));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.deleteCityLast.tr), findsOneWidget);
    expect(_workspace.state.value.data.cities, hasLength(1));
    await _waitToast(tester);
  });

  testWidgets('otherwise it asks "حذف المدينة؟": cancel keeps it, confirm removes the row with motion', (tester) async {
    await pumpShellAt(tester, path: '/cities');

    await tester.tap(_delete(1));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.confirmDeleteCity.tr), findsOneWidget);
    await tester.tap(find.text(AppStrings.confirmCancel.tr));
    await tester.pumpAndSettle();
    expect(_workspace.state.value.data.cities, hasLength(2));
    expect(_workspace.state.value.dirty, isFalse);

    await tester.tap(_delete(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.confirmYes.tr));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(_workspace.state.value.data.cities.map((city) => city.id), ['aleppo']);
    expect(find.text('دمشق'), findsOneWidget, reason: 'the row is still leaving');

    await tester.pumpAndSettle();
    expect(find.text('دمشق'), findsNothing);
    expect(find.text(AppStrings.saveStateUnsaved.tr), findsOneWidget);
  });
}
