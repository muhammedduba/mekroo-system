import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/app_map_mode_enum.dart';
import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/app_icon_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_number_field_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_text_field_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_pin_layout.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';
import 'package:mekroo_admin/app/features/routes/edit/design/page/views/route_point_card_view.dart';
import 'package:mekroo_admin/app/features/routes/shared/design/views/route_preview_view.dart';

import '../../../../helpers/network_builders.dart';
import '../../../../helpers/pump_app.dart';

WorkspaceController get _workspace => Get.find<WorkspaceController>();

RouteLineModel get _route => _workspace.state.value.currentRoute!;

List<String> get _ids => [for (final node in _route.nodes) node.id];

/// The card of travel index [index].
Finder _card(int index) => find.byWidgetPredicate((widget) => widget is RoutePointCardView && widget.index == index);

Finder _inCard(int index, Finder matching) => find.descendant(of: _card(index), matching: matching);

WorkspaceEvent _selectEvent(String routeId) => WorkspaceEvent.routeSelected(routeId);

/// The arrow button of the card [index] named [tooltip].
Finder _arrow(int index, String tooltip) => _inCard(index, find.byTooltip(tooltip));

bool _isEnabled(WidgetTester tester, Finder button) =>
    tester
        .widget<AppIconButtonLayout>(find.ancestor(of: button, matching: find.byType(AppIconButtonLayout)).first)
        .onPressed !=
    null;

Future<void> _openCoordinates(WidgetTester tester, int index) async {
  final summary = _inCard(index, find.text(AppStrings.coordinatesAndStop.tr));
  await tester.ensureVisible(summary);
  await tester.tap(summary);
  await tester.pumpAndSettle();
}

Finder _numberIn(int index, String label) => _inCard(
  index,
  find.descendant(of: find.widgetWithText(AppNumberFieldLayout, label), matching: find.byType(TextField)),
);

void main() {
  tearDown(Get.reset);

  testWidgets('7 points bottom-up: badges, roles, and the disabled arrows at both ends', (tester) async {
    await pumpShellAt(tester, path: '/routes/edit', height: 2400);

    final tops = [for (var i = 0; i < 7; i++) tester.getTopLeft(_card(i)).dy];
    for (var i = 1; i < 7; i++) {
      expect(tops[i], lessThan(tops[i - 1]), reason: 'point ${i + 1} sits above point $i');
    }

    expect(_inCard(6, find.text('7')), findsOneWidget);
    expect(_inCard(6, find.text(AppStrings.roleDestination.tr)), findsOneWidget);
    expect(_inCard(0, find.text('1')), findsOneWidget);
    expect(_inCard(0, find.text(AppStrings.roleOrigin.tr)), findsOneWidget);
    for (var i = 1; i < 6; i++) {
      expect(_inCard(i, find.text(AppStrings.roleStop.tr)), findsOneWidget);
    }

    expect(_isEnabled(tester, _arrow(6, AppStrings.moveUp.tr)), isFalse);
    expect(_isEnabled(tester, _arrow(6, AppStrings.moveDown.tr)), isTrue);
    expect(_isEnabled(tester, _arrow(0, AppStrings.moveDown.tr)), isFalse);
    expect(_isEnabled(tester, _arrow(0, AppStrings.moveUp.tr)), isTrue);
    expect(_inCard(0, find.text(_route.nodes.first.name)), findsOneWidget);
  });

  testWidgets('one point is the origin with both arrows disabled; two points are origin and destination', (
    tester,
  ) async {
    await pumpShellAt(
      tester,
      path: '/routes/edit',
      configure: (harness) => harness.repository.seed(testNetwork([testLine('one', points: 1), testLine('two')]), 1),
    );

    expect(_inCard(0, find.text(AppStrings.roleOrigin.tr)), findsOneWidget);
    expect(_isEnabled(tester, _arrow(0, AppStrings.moveUp.tr)), isFalse);
    expect(_isEnabled(tester, _arrow(0, AppStrings.moveDown.tr)), isFalse);

    _workspace.on(event: _selectEvent('two'));
    await tester.pumpAndSettle();
    expect(_inCard(0, find.text(AppStrings.roleOrigin.tr)), findsOneWidget);
    expect(_inCard(1, find.text(AppStrings.roleDestination.tr)), findsOneWidget);
  });

  testWidgets('"تحريك لأعلى" swaps with the next point and slides the cards; "تحريك لأسفل" swaps back', (tester) async {
    await pumpShellAt(tester, path: '/routes/edit', height: 2400);
    final ids = _ids;
    final movedTop = tester.getTopLeft(_card(2)).dy;
    final otherTop = tester.getTopLeft(_card(3)).dy;

    await tester.tap(_arrow(2, AppStrings.moveUp.tr));
    await tester.pump();
    expect(_ids, [...ids.take(2), ids[3], ids[2], ...ids.skip(4)]);

    // The moved card starts where it was and slides up to its new place
    final moved = find.byWidgetPredicate((w) => w is RoutePointCardView && w.route.nodes[w.index].id == ids[2]);
    expect(tester.getTopLeft(moved).dy, closeTo(movedTop, 0.5));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.getTopLeft(moved).dy, inExclusiveRange(otherTop, movedTop));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(moved).dy, closeTo(otherTop, 0.5));
    expect(_inCard(3, find.text('4')), findsOneWidget);

    await tester.tap(_arrow(3, AppStrings.moveDown.tr));
    await tester.pumpAndSettle();
    expect(_ids, ids);
  });

  testWidgets('a card keeps its open coordinates and the keyboard focus when it moves', (tester) async {
    await pumpShellAt(tester, path: '/routes/edit', height: 2400);
    final id = _ids[2];
    await _openCoordinates(tester, 2);
    expect(_inCard(2, find.text(AppStrings.latitude.tr)), findsOneWidget);

    final up = _arrow(2, AppStrings.moveUp.tr);
    final focus = Focus.of(tester.element(find.descendant(of: up, matching: find.byType(Icon))));
    focus.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(_ids[3], id);
    expect(_inCard(3, find.text(AppStrings.latitude.tr)), findsOneWidget);
    expect(focus.hasFocus, isTrue);
  });

  testWidgets('a point name is edited in place', (tester) async {
    await pumpShellAt(tester, path: '/routes/edit', height: 2400);

    final field = _inCard(0, find.descendant(of: find.byType(AppTextFieldLayout), matching: find.byType(TextField)));
    await tester.enterText(field, 'ساحة سعد الله');
    await tester.pumpAndSettle();

    expect(_route.nodes.first.name, 'ساحة سعد الله');
  });

  testWidgets('deleting a point of an active two-point route demotes it; three points stay active', (tester) async {
    await pumpShellAt(
      tester,
      path: '/routes/edit',
      configure: (harness) => harness.repository.seed(
        testNetwork([
          testLine('two', status: RouteStatusEnum.active),
          testLine('three', points: 3, status: RouteStatusEnum.active),
        ]),
        1,
      ),
    );

    await tester.tap(_inCard(1, find.byTooltip(AppStrings.deletePoint.tr)));
    await tester.pump();
    expect(_route.nodes, hasLength(1));
    expect(_route.status, RouteStatusEnum.draft);
    // The removed card shrinks away
    await tester.pumpAndSettle();
    expect(find.byType(RoutePointCardView), findsOneWidget);

    _workspace.on(event: _selectEvent('three'));
    await tester.pumpAndSettle();
    await tester.tap(_inCard(0, find.byTooltip(AppStrings.deletePoint.tr)));
    await tester.pumpAndSettle();
    expect(_route.nodes, hasLength(2));
    expect(_route.status, RouteStatusEnum.active);
  });

  testWidgets('coordinates and stop keep their ranges; the stop steps by 0.5', (tester) async {
    await pumpShellAt(tester, path: '/routes/edit', height: 2400);
    await _openCoordinates(tester, 0);

    await tester.enterText(_numberIn(0, AppStrings.latitude.tr), '100');
    await tester.pump();
    await tester.enterText(_numberIn(0, AppStrings.longitude.tr), '-200');
    await tester.pump();
    await tester.enterText(_numberIn(0, AppStrings.stopMinutes.tr), '61');
    await tester.pump();

    expect(_route.nodes.first.lat, 85);
    expect(_route.nodes.first.lng, -180);
    expect(_route.nodes.first.stop, 60);
    expect(tester.widget<TextField>(_numberIn(0, AppStrings.latitude.tr)).controller!.text, '85');

    await tester.enterText(_numberIn(0, AppStrings.stopMinutes.tr), '1');
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(_route.nodes.first.stop, 1.5);
  });

  testWidgets('the add toggle switches the button, the hint and the map mode', (tester) async {
    await pumpShellAt(tester, path: '/routes/edit');

    expect(find.text(AppStrings.reorderHint.tr), findsOneWidget);
    expect(tester.widget<AppMapLayout>(find.byType(AppMapLayout)).mode, AppMapModeEnum.editable);

    await tester.tap(find.text(AppStrings.addPoint.tr));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.finishAdding.tr), findsOneWidget);
    expect(find.text(AppStrings.addHint.tr), findsOneWidget);
    expect(tester.widget<AppMapLayout>(find.byType(AppMapLayout)).mode, AppMapModeEnum.adding);

    await tester.tap(find.text(AppStrings.finishAdding.tr));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.addPoint.tr), findsOneWidget);
    expect(_workspace.state.value.isAdding, isFalse);
  });

  testWidgets('in add mode, map clicks append "نقطة n" with a 0.5 stop, the newest on top', (tester) async {
    await pumpShellAt(
      tester,
      path: '/routes/edit',
      height: 1600,
      configure: (harness) => harness.repository.seed(testNetwork([testLine('empty', points: 0)]), 1),
    );
    await tester.tap(find.text(AppStrings.addPoint.tr));
    await tester.pumpAndSettle();

    final map = tester.getRect(find.byType(AppMapLayout));
    for (final dx in [-80.0, 0.0, 80.0]) {
      final gesture = await tester.startGesture(
        map.center + Offset(dx, 40),
        kind: PointerDeviceKind.mouse,
        buttons: kPrimaryButton,
      );
      await gesture.up();
      await tester.pumpAndSettle();
    }

    expect(
      [for (final node in _route.nodes) node.name],
      [
        for (var n = 1; n <= 3; n++) AppStrings.newPointName.trParams({'n': '$n'}),
      ],
    );
    expect(_route.nodes.every((node) => node.stop == 0.5), isTrue);
    expect(tester.getTopLeft(_card(2)).dy, lessThan(tester.getTopLeft(_card(0)).dy));
  });

  testWidgets('dragging a pin moves its point', (tester) async {
    await pumpShellAt(
      tester,
      path: '/routes/edit',
      configure: (harness) => harness.repository.seed(testNetwork([testLine('two')]), 1),
    );
    final before = _route.nodes.first;

    final pin = find.byType(AppMapPinLayout).first;
    final gesture = await tester.startGesture(
      tester.getCenter(pin),
      kind: PointerDeviceKind.mouse,
      buttons: kPrimaryButton,
    );
    await gesture.moveBy(const Offset(30, 30));
    await gesture.up();
    await tester.pumpAndSettle();

    final after = _route.nodes.first;
    expect(after.lat, lessThan(before.lat));
    expect(after.lng, greaterThan(before.lng));
    expect(_route.nodes, hasLength(2));
  });

  testWidgets('"معاينة" previews the edited route', (tester) async {
    await pumpShellAt(tester, path: '/routes/edit');
    await tester.enterText(
      find.descendant(
        of: find.widgetWithText(AppTextFieldLayout, AppStrings.routeName.tr),
        matching: find.byType(TextField),
      ),
      'خط المعاينة',
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text(AppStrings.preview.tr));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.preview.tr));
    await tester.pumpAndSettle();

    expect(find.descendant(of: find.byType(RoutePreviewView), matching: find.text('خط المعاينة')), findsOneWidget);
  });
}
