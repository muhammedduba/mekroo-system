import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:maplibre_gl/maplibre_gl.dart' show MapLibreMap;
import 'package:mekroo/app.dart';
import 'package:mekroo/app/configs/animations/app_morph_sheet.dart';
import 'package:mekroo/app/configs/enums/app_governorate_enum.dart';
import 'package:mekroo/app/configs/extensions/app_route_format_extension.dart';
import 'package:mekroo/app/core/services/app_bindings_services.dart';
import 'package:mekroo/app/core/services/location/app_location_service.dart';
import 'package:mekroo/app/features/home/data/models/route_leg_model.dart';
import 'package:mekroo/app/features/home/map/design/controller/home_map_controller.dart';
import 'package:mekroo/app/features/home/map/design/page/home_map_page.dart';
import 'package:mekroo/app/features/home/search/design/page/home_search_page.dart';
import 'package:mekroo/app/routes/app_pages.dart';
import 'package:mekroo/app/routes/app_pages.gr.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_maplibre_platform.dart';

/// Always "in" Aleppo.
class _FakeLocationService extends AppLocationService {
  @override
  Future<AppLocationResult> getCurrentLocation() async {
    return AppLocationResult.success(AppGovernorateEnum.aleppo.center);
  }
}

void main() {
  setUp(() {
    // Requests read the saved token (none) on their way to the mock server.
    SharedPreferences.setMockInitialValues({});
    // Registered first: the lazy (fenix) binding of the real service will not override it.
    Get.put<AppLocationService>(_FakeLocationService());
    AppBindingsServices().dependencies();
  });
  tearDown(Get.reset);

  /// Opens the app straight on the home map.
  Future<HomeMapController> openHomeMap(WidgetTester tester) async {
    FakeMapLibrePlatform.install();
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const App());
    Get.find<AppPages>().replaceAll([const HomeMapRoute()]);
    await tester.pumpAndSettle();

    return Get.find<HomeMapController>();
  }

  /// Lets the fake repository answer, then the animations finish.
  Future<void> settleRequests(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
  }

  /// Same point, give or take the float rounding of the map engine.
  Matcher isAt(LatLng expected) => isA<LatLng>()
      .having((point) => point.latitude, 'latitude', closeTo(expected.latitude, 1e-9))
      .having((point) => point.longitude, 'longitude', closeTo(expected.longitude, 1e-9));

  double revealOf(WidgetTester tester, String text) {
    final opacity = find.ancestor(of: find.text(text), matching: find.byType(Opacity)).first;
    return tester.widget<Opacity>(opacity).opacity;
  }

  testWidgets('Map opens on the governorate, search picks a place, directions show the route sheet', (tester) async {
    final map = await openHomeMap(tester);

    // Map & header
    expect(find.byType(HomeMapPage), findsOneWidget);
    expect(find.byType(MapLibreMap), findsOneWidget);
    expect(find.text('اذهب الى...'), findsOneWidget);
    expect(await map.map.center(), isAt(AppGovernorateEnum.aleppo.center));

    // Search: recent places, then results while typing
    await tester.tap(find.text('اذهب الى...'));
    await settleRequests(tester);
    expect(find.byType(HomeSearchPage), findsOneWidget);
    expect(find.text('مؤخراً'), findsOneWidget);
    expect(find.text('الجميلية'), findsOneWidget, reason: 'Main stations of the city from the mock server');

    await tester.enterText(find.byType(TextField), 'السبيل');
    await settleRequests(tester);
    expect(find.text('مؤخراً'), findsNothing);
    expect(find.text('دوار السبيل'), findsOneWidget);
    expect(find.text('AL/7'), findsOneWidget, reason: 'A station shows the lines stopping there');

    await tester.tap(find.text('دوار السبيل'));
    await tester.pumpAndSettle();
    final place = map.state.value.selectedPlace!;
    expect(place.name, 'دوار السبيل');
    expect(find.text('دوار السبيل'), findsOneWidget, reason: 'The search bar shows the chosen place');
    expect(await map.map.center(), isAt(place.point), reason: 'The camera flies to the place');

    // Directions: the place is the destination, "your location" fills the start and searches
    await tester.tap(find.byIcon(Icons.directions_rounded));
    await tester.pumpAndSettle();
    expect(find.text('تحديد على الخريطة'), findsOneWidget);

    await tester.tap(find.text('موقعك الحالي'));
    await settleRequests(tester);
    expect(map.state.value.isDirections, isTrue);
    expect(find.text('موقعي الحالي'), findsOneWidget);
    expect(find.byType(AppMorphSheet), findsOneWidget);

    // Collapsed sheet, as the design: rides count, distance, time, legs strip
    final plan = map.state.value.routePlan!;
    final rides = plan.legs.where((leg) => !leg.isWalk).toList();
    expect(rides, hasLength(2), reason: 'From the center to دوار السبيل changes line once');
    String details(RouteLegModel leg) => '${leg.lineCode} · ${leg.distanceMeters.asDistance} · ${leg.durationMinutes.asMinutes}';

    expect(find.text('2 محطة نقل'), findsOneWidget);
    expect(find.text(' - ${plan.distanceMeters.asDistance}'), findsOneWidget);
    expect(find.text('${plan.durationMinutes}'), findsOneWidget);
    expect(find.text(rides.first.name), findsOneWidget);
    expect(revealOf(tester, details(rides.first)), 0, reason: 'Leg details hidden while collapsed');

    // Drag the sheet up: the strip folds into the list, then the details appear
    final collapsedTop = tester.getTopLeft(find.byType(AppMorphSheet)).dy;
    await tester.drag(find.byType(AppMorphSheet), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(map.routeSheetAnimation.value, 1);
    expect(tester.getTopLeft(find.byType(AppMorphSheet)).dy, lessThan(collapsedTop));
    expect(revealOf(tester, details(rides.first)), 1);
    expect(revealOf(tester, rides.first.stops.join(' - ')), 1);

    // Tapping a leg folds the sheet to show that leg on the map
    // The row's tap area lies over the text (warnIfMissed off).
    await tester.tap(find.text(rides.last.name), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(map.routeSheetAnimation.value, 0);

    // Back leaves the directions once folded
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(map.state.value.isDirections, isFalse);
    expect(find.byType(AppMorphSheet), findsNothing);
    expect(find.byType(HomeMapPage), findsOneWidget);
  });

  testWidgets('Direction search: choose a point on the map, pick a recent place, swap, then close', (tester) async {
    final map = await openHomeMap(tester);

    await tester.tap(find.byIcon(Icons.directions_rounded));
    await settleRequests(tester);
    expect(find.text('نقطة البداية'), findsOneWidget);
    expect(find.text('الى مكان..'), findsOneWidget);

    // Choose on map fills the starting point with the point under the pin
    await tester.tap(find.text('تحديد على الخريطة'));
    await tester.pumpAndSettle();
    expect(find.text('تأكيد الموقع'), findsOneWidget);

    await tester.tap(find.text('تأكيد الموقع'));
    await settleRequests(tester);
    expect(find.text('تأكيد الموقع'), findsNothing);
    expect(find.text('موقع محدد على الخريطة'), findsOneWidget);

    // A recent place completes the destination and opens the route
    await tester.tap(find.text('الجميلية'));
    await settleRequests(tester);
    final query = map.state.value.directionQuery!;
    expect(query.origin.label, 'موقع محدد على الخريطة');
    expect(query.origin.point, isAt(AppGovernorateEnum.aleppo.center), reason: 'The picker opens on the city');
    expect(query.destination.name, 'الجميلية');
    expect(find.byType(AppMorphSheet), findsOneWidget);

    // Swap from the header re-plans the route the other way
    await tester.tap(find.byIcon(Icons.swap_vert_rounded));
    await settleRequests(tester);
    expect(map.state.value.directionQuery, query.swapped());

    // The sheet close button leaves the directions
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(map.state.value.isDirections, isFalse);
    expect(find.byType(AppMorphSheet), findsNothing);
  });
}
