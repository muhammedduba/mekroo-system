import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/animations/app_hover_spotlight.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/features/shell/design/page/views/shell_nav_glider_view.dart';
import 'package:mekroo_admin/app/features/shell/design/page/views/shell_nav_item_view.dart';

import '../../helpers/pump_app.dart';

void main() {
  tearDown(Get.reset);

  Matrix4 tiltOf(WidgetTester tester) => tester
      .widget<Transform>(find.descendant(of: find.byType(AppHoverSpotlight), matching: find.byType(Transform)).first)
      .transform;

  testWidgets('a card leans toward the pointer and settles back flat when it leaves', (tester) async {
    await pumpAtWidth(
      tester,
      AppHoverSpotlight(
        borderRadius: BorderRadius.circular(12),
        child: const SizedBox(width: 300, height: 120, child: Text('card')),
      ),
    );
    final rest = tiltOf(tester);
    expect(rest.entry(0, 2), 0, reason: 'Flat at rest');

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    final card = tester.getRect(find.byType(AppHoverSpotlight));
    await mouse.moveTo(card.topLeft + const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(tiltOf(tester).entry(0, 2), isNot(0), reason: 'Leans toward the top start corner');

    await mouse.moveTo(card.bottomRight + const Offset(40, 40));
    await tester.pumpAndSettle();
    expect(tiltOf(tester).entry(0, 2), closeTo(0, 1e-9));
  });

  testWidgets('the sidebar highlight flows to the new item, then nothing extra is drawn', (tester) async {
    await pumpShellAt(tester);

    Finder pill() => find.descendant(of: find.byType(ShellNavGliderView), matching: find.byType(Positioned));
    expect(pill(), findsNothing);

    await tester.tap(find.byWidgetPredicate((w) => w is ShellNavItemView && w.label == AppStrings.navCities.tr));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: AppConstants.navGlideDuration ~/ 3));
    expect(pill(), findsOneWidget);

    await tester.pumpAndSettle();
    expect(pill(), findsNothing);
  });
}
