import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/app_color_field_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_number_field_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_text_field_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_layout.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';
import 'package:mekroo_admin/app/routes/app_pages.dart';

import '../../../../helpers/network_builders.dart';
import '../../../../helpers/pump_app.dart';

WorkspaceController get _workspace => Get.find<WorkspaceController>();

RouteLineModel? get _route => _workspace.state.value.currentRoute;

Finder _input(String label) =>
    find.descendant(of: find.widgetWithText(AppTextFieldLayout, label), matching: find.byType(TextField));

Finder _number(String label) =>
    find.descendant(of: find.widgetWithText(AppNumberFieldLayout, label), matching: find.byType(TextField));

String _text(WidgetTester tester, Finder field) => tester.widget<TextField>(field).controller!.text;

void main() {
  tearDown(Get.reset);

  testWidgets('the name updates the route, the bottom bar and the save state on each key', (tester) async {
    await pumpShellAt(tester, path: '/routes/edit');

    await tester.enterText(_input(AppStrings.routeName.tr), 'دائري الشمال');
    await tester.pumpAndSettle();

    expect(_route?.name, 'دائري الشمال');
    expect(find.text('دائري الشمال'), findsWidgets);
    expect(find.text(AppStrings.saveStateUnsaved.tr), findsOneWidget);
  });

  testWidgets('the code reads left to right and updates the route', (tester) async {
    await pumpShellAt(tester, path: '/routes/edit');
    final code = _input(AppStrings.routeCode.tr);

    expect(tester.widget<TextField>(code).textDirection, TextDirection.ltr);
    await tester.enterText(code, 'B/12');
    await tester.pumpAndSettle();
    expect(_route?.code, 'B/12');
  });

  testWidgets('the colour field opens the browser picker at itself; picked colours recolour live', (tester) async {
    final harness = await pumpShellAt(tester, path: '/routes/edit');
    final field = find.descendant(of: find.byType(AppColorFieldLayout), matching: find.byType(Container)).first;

    await tester.tap(field);
    await tester.pump();

    expect(harness.browser.colorPicks, hasLength(1));
    expect(harness.browser.colorPicks.single.color, '#34a853');
    expect(harness.browser.colorPicks.single.rect, tester.getRect(field));

    harness.browser.emitColor('#ff0000');
    await tester.pumpAndSettle();
    expect(_route?.color, '#ff0000');
    expect(tester.widget<AppColorFieldLayout>(find.byType(AppColorFieldLayout)).color, const Color(0xFFFF0000));
    expect(tester.widget<AppMapLayout>(find.byType(AppMapLayout)).scene.color, const Color(0xFFFF0000));
  });

  testWidgets('"نشط" with fewer than 2 points stays "مسودة" and shows the toast', (tester) async {
    await pumpShellAt(
      tester,
      path: '/routes/edit',
      configure: (harness) => harness.repository.seed(testNetwork([testLine('one', points: 1)]), 1),
    );

    await tester.tap(find.text(AppStrings.statusDraft.tr));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.statusActive.tr).last);
    await tester.pumpAndSettle();

    expect(_route?.status, RouteStatusEnum.draft);
    expect(find.text(AppStrings.activationNeedsPoints.tr), findsOneWidget);
    expect(find.text(AppStrings.statusDraft.tr), findsOneWidget);

    // The toast leaves after 4s
    await tester.pump(const Duration(milliseconds: AppConstants.toastDuration));
    await tester.pumpAndSettle();
  });

  testWidgets('"نشط" with 2 points or more activates the route', (tester) async {
    await pumpShellAt(tester, path: '/routes/edit');

    await tester.tap(find.text(AppStrings.statusDraft.tr));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.statusActive.tr).last);
    await tester.pumpAndSettle();

    expect(_route?.status, RouteStatusEnum.active);
  });

  testWidgets('the speed keeps 1–120 and shows the kept value', (tester) async {
    await pumpShellAt(tester, path: '/routes/edit');
    final speed = _number(AppStrings.routeSpeed.tr);

    await tester.enterText(speed, '500');
    await tester.pump();
    expect(_route?.speed, 120);
    expect(_text(tester, speed), '120');

    await tester.enterText(speed, '');
    await tester.pump();
    expect(_route?.speed, 1);
    expect(_text(tester, speed), '1');

    await tester.enterText(speed, '45');
    await tester.pump();
    expect(_route?.speed, 45);
  });

  testWidgets('delete asks first: cancel keeps the route, confirm empties the editor', (tester) async {
    await pumpShellAt(tester, path: '/routes/edit');

    await tester.tap(find.byTooltip(AppStrings.deleteRoute.tr));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.confirmDeleteRoute.tr), findsOneWidget);
    await tester.tap(find.text(AppStrings.confirmCancel.tr));
    await tester.pumpAndSettle();
    expect(_route?.id, 'a1');

    await tester.tap(find.byTooltip(AppStrings.deleteRoute.tr));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.confirmYes.tr));
    await tester.pumpAndSettle();

    expect(_workspace.state.value.data.routes.map((r) => r.id), ['a6']);
    expect(_route, isNull);
    expect(find.text(AppStrings.selectRouteEmpty.tr), findsOneWidget);
    expect(find.text(AppStrings.preview.tr), findsNothing);
    expect(tester.widget<AppMapLayout>(find.byType(AppMapLayout)).scene.points, isEmpty);
    expect(Get.find<AppPages>().urlState.path, '/routes/edit');
  });

  testWidgets('back opens /routes with add mode off and keeps the edits', (tester) async {
    await pumpShellAt(tester, path: '/routes/edit');

    await tester.enterText(_input(AppStrings.routeName.tr), 'معدّل');
    await tester.tap(find.text(AppStrings.addPoint.tr));
    await tester.pumpAndSettle();
    expect(_workspace.state.value.isAdding, isTrue);

    await tester.tap(find.text(AppStrings.backToRoutes.tr));
    await tester.pumpAndSettle();

    expect(Get.find<AppPages>().urlState.path, '/routes');
    expect(_workspace.state.value.isAdding, isFalse);
    expect(_route?.name, 'معدّل');
    expect(_workspace.state.value.dirty, isTrue);
  });
}
