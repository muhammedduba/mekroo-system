import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo/app.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/core/services/app_bindings_services.dart';
import 'package:mekroo/app/features/home/map/design/page/home_map_page.dart';
import 'package:mekroo/app/features/onboarding/design/controller/onboarding_controller.dart';
import 'package:mekroo/app/features/onboarding/design/page/onboarding_page.dart';
import 'package:mekroo/app/features/welcome/design/controller/welcome_controller.dart';
import 'package:mekroo/app/features/welcome/design/page/welcome_page.dart';

import '../../helpers/fake_maplibre_platform.dart';

void main() {
  setUp(() => AppBindingsServices().dependencies());
  tearDown(Get.reset);

  testWidgets('Onboarding navigates between slides and enters Welcome screen',
      (WidgetTester tester) async {
    FakeMapLibrePlatform.install();
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const App());
    await tester.pump();

    // Fast-forward splash
    await _pumpFrames(tester, const Duration(milliseconds: 4500));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.text('اعرف جميع خطوط السرافيس'), findsOneWidget);

    final onboardingController = Get.find<OnboardingController>();
    expect(onboardingController.state.value.currentPage, 0);

    // Tap Next
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    expect(onboardingController.state.value.currentPage, 1);
    expect(find.text('شاهد المسار على الخريطة'), findsOneWidget);

    // Tap Next again
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    expect(onboardingController.state.value.currentPage, 2);
    expect(find.text('شارك بتحديث المعلومات'), findsOneWidget);
    expect(find.text('ابدأ'), findsOneWidget);

    // Tap Start to navigate to Welcome
    await tester.tap(find.text('ابدأ'));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomePage), findsOneWidget);
    expect(find.text('اهلا بك في تطبيق مكروو'), findsOneWidget);
    expect(find.text('حلب'), findsOneWidget);

    final welcomeController = Get.find<WelcomeController>();
    expect(welcomeController.state.value.selectedCityKey, AppStrings.cityAleppo);

    // Tap Continue button to enter Home
    await tester.ensureVisible(find.text('متابعة'));
    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeMapPage), findsOneWidget);
  });
}

Future<void> _pumpFrames(WidgetTester tester, Duration duration) async {
  const frame = Duration(milliseconds: 16);
  for (var elapsed = Duration.zero; elapsed < duration; elapsed += frame) {
    await tester.pump(frame);
  }
}
