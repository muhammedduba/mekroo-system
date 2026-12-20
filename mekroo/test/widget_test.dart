import 'package:flutter/widgets.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo/app.dart';
import 'package:mekroo/app/configs/enums/state_app_enum.dart';
import 'package:mekroo/app/core/services/app_bindings_services.dart';
import 'package:mekroo/app/features/onboarding/design/page/onboarding_page.dart';
import 'package:mekroo/app/features/splash/design/controller/splash_controller.dart';
import 'package:mekroo/app/features/splash/design/page/splash_page.dart';

void main() {
  setUp(() => AppBindingsServices().dependencies());
  tearDown(Get.reset);

  testWidgets('Splash starts in Arabic (RTL), the van parks, loading shows, then onboarding opens', (WidgetTester tester) async {
    await tester.pumpWidget(const App());
    await tester.pump();

    expect(find.byType(SplashPage), findsOneWidget);
    expect(find.text('مكروو'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(SplashPage))), TextDirection.rtl);
    expect(find.byType(SpinKitThreeBounce), findsNothing);

    // Intro + drive + suspension settle, rendered frame by frame.
    await _pumpFrames(tester, const Duration(milliseconds: 3000));

    final controller = Get.find<SplashController>();
    expect(controller.state.value.status, StateAppEnum.loading);
    expect(controller.driveFrame.remaining, 0);
    expect(controller.driveFrame.pitch.abs(), lessThan(1e-6));
    expect(find.byType(SpinKitThreeBounce), findsOneWidget);

    // Loading hold, then route transition.
    await _pumpFrames(tester, const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.byType(SplashPage), findsNothing);
    expect(
      Get.isPrepared<SplashController>(),
      isTrue,
      reason: 'The splash controller must be disposed together with its route',
    );
  });
}

Future<void> _pumpFrames(WidgetTester tester, Duration duration) async {
  const frame = Duration(milliseconds: 16);
  for (var elapsed = Duration.zero; elapsed < duration; elapsed += frame) {
    await tester.pump(frame);
  }
}
