import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_icon_button_layout.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/features/routes/list/design/page/views/new_route_dialog_view.dart';
import 'package:mekroo_admin/app/features/shell/design/page/views/shell_nav_item_view.dart';

import '../../helpers/pump_app.dart';

/// The motion inventory under reduced motion (specs/009-polish-and-parity/contracts/polish-ui.md §3):
/// "final" rows end on the frame after their trigger, "fade" rows end within the short fade, and
/// nothing moves or scales on the way.
const Duration _shortFade = Duration(milliseconds: AppConstants.reducedFadeDuration);

WorkspaceController get _workspace => Get.find<WorkspaceController>();

/// No animation is running any more (no ticker asked for a frame).
void _expectStill(WidgetTester tester, String row) =>
    expect(tester.binding.transientCallbackCount, 0, reason: '$row is still animating');

/// "final": the frame after the trigger shows the end state.
Future<void> _expectFinal(WidgetTester tester, String row) async {
  await tester.pump();
  await tester.pump();
  _expectStill(tester, row);
}

/// "fade": ended after the short fade.
Future<void> _expectFade(WidgetTester tester, String row) async {
  await tester.pump();
  await tester.pump(_shortFade);
  await tester.pump();
  _expectStill(tester, row);
}

Future<void> _boot(WidgetTester tester, String path, {double width = 1550}) =>
    pumpShellAt(tester, path: path, width: width, height: 1200, disableAnimations: true);

Finder _nav(String label) => find.byWidgetPredicate((widget) => widget is ShellNavItemView && widget.label == label);

Finder _icon(String tooltip) =>
    find.byWidgetPredicate((widget) => widget is AppIconButtonLayout && widget.tooltip == tooltip);

void main() {
  setUpAll(preloadAppFonts);
  tearDown(Get.reset);

  testWidgets('1, 3, 6–8: a screen change fades only; the dashboard shows its final numbers at once', (tester) async {
    await _boot(tester, '/routes');

    await tester.tap(_nav('الرئيسية'));
    await _expectFade(tester, 'screen change');
    // Count-ups, bars and the donut show their end values: 11 points, 13.2 km
    expect(find.text('11'), findsWidgets);
    expect(find.textContaining('13.2'), findsWidgets);
  });

  testWidgets('2: the sidebar width, brand text and collapsible parts change at once', (tester) async {
    await _boot(tester, '/');

    tester.view.physicalSize = const Size(1000, 1200);
    await _expectFinal(tester, 'sidebar');
  });

  testWidgets('4, 5: the sample banner and the save-state pill change without motion', (tester) async {
    await _boot(tester, '/settings');

    await tester.tap(find.widgetWithText(AppButtonLayout, AppStrings.saveChanges.tr));
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 1));
    expect(_workspace.state.value.revision, 1);
    await _expectFade(tester, 'banner and pill');
    // The success toast's 4 s
    await tester.pump(const Duration(milliseconds: AppConstants.toastDuration));
    await tester.pumpAndSettle();
  });

  testWidgets('9, 10: route selection and the summary change without motion', (tester) async {
    await _boot(tester, '/routes');

    await tester.tap(find.textContaining('باص القلعة').first);
    await _expectFade(tester, 'selection and summary');
  });

  testWidgets('11, 12: the camera jumps instead of gliding; tiles appear without fading', (tester) async {
    await _boot(tester, '/routes');

    final tiles = tester.widget<TileLayer>(find.byType(TileLayer));
    expect(tiles.tileDisplay.runtimeType, const TileDisplay.instantaneous().runtimeType);

    await tester.tap(find.byTooltip(AppStrings.zoomIn.tr));
    await _expectFinal(tester, 'camera');
  });

  testWidgets('13, 14: point reorder, delete and the disclosure change at once', (tester) async {
    await _boot(tester, '/routes/edit');

    await tester.ensureVisible(_icon(AppStrings.moveUp.tr).first);
    await tester.tap(_icon(AppStrings.moveUp.tr).first);
    await _expectFade(tester, 'reorder');

    await tester.tap(find.text(AppStrings.coordinatesAndStop.tr).first);
    await _expectFade(tester, 'disclosure');

    await tester.tap(_icon(AppStrings.deletePoint.tr).first);
    await _expectFade(tester, 'point delete');
  });

  testWidgets('15, 16: the confirmation fades without scaling; the city row leaves at once', (tester) async {
    await _boot(tester, '/cities');

    await tester.tap(_icon(AppStrings.deleteCity.tr).at(1));
    await tester.pump();
    await tester.pump(_shortFade ~/ 2);
    final dialogScale = tester.widget<ScaleTransition>(
      find.ancestor(of: find.text(AppStrings.confirmYes.tr), matching: find.byType(ScaleTransition)).first,
    );
    expect(dialogScale.scale.value, 1, reason: 'the dialog scales');
    await _expectFade(tester, 'confirmation');

    await tester.tap(find.widgetWithText(AppButtonLayout, AppStrings.confirmYes.tr));
    await _expectFade(tester, 'dialog close and row');
    expect(_workspace.state.value.data.cities, hasLength(1));
  });

  testWidgets('16: the new-route modal fades in without scaling', (tester) async {
    await _boot(tester, '/routes');

    await tester.tap(find.text(AppStrings.newRoute.tr));
    await tester.pump();
    await tester.pump(_shortFade ~/ 2);
    final scale = tester.widget<ScaleTransition>(
      find.ancestor(of: find.byType(NewRouteDialogView), matching: find.byType(ScaleTransition)),
    );
    expect(scale.scale.value, 1);
    await _expectFade(tester, 'modal');
  });

  testWidgets('17: a toast fades without sliding', (tester) async {
    await _boot(tester, '/cities');

    // Aleppo has routes: the guard toast
    await tester.tap(_icon(AppStrings.deleteCity.tr).first);
    await tester.pump();
    await tester.pump(_shortFade ~/ 2);
    final slides = tester.widgetList<Transform>(
      find.ancestor(of: find.text(AppStrings.deleteCityHasRoutes.tr), matching: find.byType(Transform)),
    );
    for (final slide in slides) {
      expect(slide.transform.getTranslation().y, 0, reason: 'the toast slides');
    }
    await _expectFade(tester, 'toast');
    await tester.pump(const Duration(milliseconds: AppConstants.toastDuration));
    await tester.pumpAndSettle();
  });

  testWidgets('18, 19: hover changes fade; a press does not scale', (tester) async {
    await _boot(tester, '/');
    final export = find.widgetWithText(AppButtonLayout, AppStrings.exportData.tr);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(export));
    await _expectFade(tester, 'hover');

    final press = await tester.startGesture(tester.getCenter(export));
    await tester.pump();
    final scale = tester.widget<AnimatedScale>(find.descendant(of: export, matching: find.byType(AnimatedScale)));
    expect(scale.scale, AppConstants.scaleFull);
    await press.cancel();
    await tester.pumpAndSettle();
  });

  testWidgets('a change of the setting applies to the next animation without a reload', (tester) async {
    await pumpShellAt(tester, path: '/routes', height: 1200);

    final dispatcher = tester.binding.platformDispatcher;
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pump();

    await tester.tap(_nav('الرئيسية'));
    await _expectFade(tester, 'screen change after the setting changed');
  });
}
