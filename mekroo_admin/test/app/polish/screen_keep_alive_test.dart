import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/features/cities/design/page/cities_page.dart';
import 'package:mekroo_admin/app/features/settings/design/page/settings_page.dart';
import 'package:mekroo_admin/app/features/shell/design/page/views/shell_nav_item_view.dart';

import '../../helpers/pump_app.dart';

/// The shell keeps the screens already shown alive (009: no rebuild, so no long frame, when going back), while
/// behaving like the original, which mounts only the current screen: hidden screens are out of reach, and the
/// route maps share one view as the original's single map does.
Finder _nav(String label) => find.byWidgetPredicate((widget) => widget is ShellNavItemView && widget.label == label);

MapCamera _camera(WidgetTester tester) =>
    tester.widget<FlutterMap>(find.byType(FlutterMap).hitTestable()).mapController!.camera;

Future<void> _open(WidgetTester tester, String label) async {
  await tester.tap(_nav(label));
  await tester.pumpAndSettle();
}

Future<void> _drag(WidgetTester tester, Offset by) async {
  final map = find.byType(FlutterMap).hitTestable();
  final gesture = await tester.startGesture(
    tester.getCenter(map) + const Offset(0, 120),
    kind: PointerDeviceKind.mouse,
    buttons: kPrimaryButton,
  );
  await gesture.moveBy(by);
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(preloadAppFonts);
  tearDown(Get.reset);

  testWidgets('a screen shown before comes back as it was, without being built again', (tester) async {
    await pumpShellAt(tester, path: '/settings');
    final settings = find.byType(SettingsPage).evaluate().single;

    await _open(tester, 'المدن');
    expect(find.byType(CitiesPage), findsOneWidget);
    await _open(tester, 'إعدادات الرحلات');

    expect(identical(find.byType(SettingsPage).evaluate().single, settings), isTrue);
  });

  testWidgets('a hidden screen is out of reach: not hit, not in the Tab order', (tester) async {
    await pumpShellAt(tester, path: '/cities');
    await _open(tester, 'الرئيسية');

    // The cities table stays mounted offstage, but Tab never reaches its fields
    expect(find.byType(CitiesPage, skipOffstage: false), findsOneWidget);
    expect(find.byType(CitiesPage), findsNothing);
    final names = <String>[];
    for (var i = 0; i < 12; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused != null && focused.findAncestorWidgetOfExactType<CitiesPage>() != null) names.add('cities');
    }
    expect(names, isEmpty);
  });

  testWidgets('the routes map takes the view kept by the editor, as the original single map', (tester) async {
    await pumpShellAt(tester, path: '/routes', height: 1200);
    await _drag(tester, const Offset(-80, 40));
    final fromRoutes = _camera(tester).center;

    // The editor starts on the same view, then moves on
    await tester.tap(find.text(AppStrings.editRoute.tr));
    await tester.pumpAndSettle();
    expect(_camera(tester).center.latitude, closeTo(fromRoutes.latitude, 1e-9));
    await _drag(tester, const Offset(120, -60));
    final fromEditor = _camera(tester).center;

    // Back to the routes view (kept alive): it shows the editor's view, not its own older one
    await tester.tap(find.text(AppStrings.backToRoutes.tr));
    await tester.pumpAndSettle();
    expect(_camera(tester).center.latitude, closeTo(fromEditor.latitude, 1e-9));
    expect(_camera(tester).center.longitude, closeTo(fromEditor.longitude, 1e-9));
  });

  testWidgets('after another screen, the routes map starts again on the city at zoom 14', (tester) async {
    await pumpShellAt(tester, path: '/routes', height: 1200);
    await _drag(tester, const Offset(-80, 40));
    await _open(tester, 'الرئيسية');
    await _open(tester, 'المسارات');

    final city = Get.find<WorkspaceController>().state.value.currentCity!;
    expect(_camera(tester).zoom, AppConstants.mapZoomDefault);
    expect(_camera(tester).center, LatLng(city.lat, city.lng));
  });
}
