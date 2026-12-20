import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_layout.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/features/routes/list/design/page/views/new_route_dialog_view.dart';
import 'package:mekroo_admin/app/features/routes/shared/design/views/route_preview_view.dart';
import 'package:mekroo_admin/app/routes/app_pages.dart';

import '../../../../helpers/network_builders.dart';
import '../../../../helpers/pump_app.dart';

WorkspaceController get _workspace => Get.find<WorkspaceController>();

Finder get _nameField => find.descendant(of: find.byType(NewRouteDialogView), matching: find.byType(TextField)).at(0);

Finder get _codeField => find.descendant(of: find.byType(NewRouteDialogView), matching: find.byType(TextField)).at(1);

Future<void> _openModal(WidgetTester tester) async {
  await tester.tap(find.text(AppStrings.newRoute.tr));
  await tester.pumpAndSettle();
}

Future<void> _submit(WidgetTester tester) async {
  await tester.tap(find.text(AppStrings.createRoute.tr));
  await tester.pumpAndSettle();
}

bool _hasFocus(WidgetTester tester, Finder field) => tester.widget<TextField>(field).focusNode!.hasFocus;

Future<void> _openPreview(WidgetTester tester) async {
  await tester.ensureVisible(find.text(AppStrings.preview.tr));
  await tester.pumpAndSettle();
  await tester.tap(find.text(AppStrings.preview.tr));
  await tester.pumpAndSettle();
}

void main() {
  tearDown(Get.reset);

  group('new route modal', () {
    for (final (width, padding) in [(1550.0, 30.0), (650.0, 22.0)]) {
      testWidgets('at $width px it opens with the name focused, 440px wide with $padding px padding', (tester) async {
        await pumpShellAt(tester, path: '/routes', width: width);
        await _openModal(tester);

        expect(find.text(AppStrings.addRouteTitle.tr), findsOneWidget);
        expect(_hasFocus(tester, _nameField), isTrue);
        final button = find.ancestor(
          of: find.text(AppStrings.createRoute.tr),
          matching: find.byType(AnimatedContainer),
        );
        expect(tester.getSize(button.first).width, 440 - 2 * padding);
      });
    }

    testWidgets('an empty field blocks the submit, focuses it and shows the browser message', (tester) async {
      await pumpShellAt(tester, path: '/routes');
      await _openModal(tester);

      await _submit(tester);
      expect(find.text(AppStrings.fieldRequired.tr), findsOneWidget);
      expect(_hasFocus(tester, _nameField), isTrue);

      await tester.enterText(_nameField, 'دائري جنوبي');
      await tester.pump();
      expect(find.text(AppStrings.fieldRequired.tr), findsNothing);

      await _submit(tester);
      expect(_hasFocus(tester, _codeField), isTrue);
      expect(find.text(AppStrings.fieldRequired.tr), findsOneWidget);
      expect(_workspace.state.value.data.routes, hasLength(2));
    });

    testWidgets('a name of spaces keeps the modal open and creates nothing', (tester) async {
      await pumpShellAt(tester, path: '/routes');
      await _openModal(tester);

      await tester.enterText(_nameField, '   ');
      await tester.enterText(_codeField, 'X');
      await _submit(tester);

      expect(find.byType(NewRouteDialogView), findsOneWidget);
      expect(_workspace.state.value.data.routes, hasLength(2));
    });

    testWidgets('the name keeps 100 characters and the code 20, written left to right', (tester) async {
      await pumpShellAt(tester, path: '/routes');
      await _openModal(tester);

      await tester.enterText(_nameField, 'ا' * 120);
      await tester.enterText(_codeField, 'A' * 30);
      await tester.pump();

      expect(tester.widget<TextField>(_nameField).controller!.text.length, 100);
      expect(tester.widget<TextField>(_codeField).controller!.text.length, 20);
      expect(tester.widget<TextField>(_codeField).textDirection, TextDirection.ltr);
    });

    testWidgets('Enter creates it, selects it, clears the search, turns on adding and opens the editor', (
      tester,
    ) async {
      await pumpShellAt(tester, path: '/routes');
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump();
      await _openModal(tester);

      await tester.enterText(_nameField, '  دائري جنوبي ');
      await tester.enterText(_codeField, 'A/2');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      final state = _workspace.state.value;
      expect(find.byType(NewRouteDialogView), findsNothing);
      expect(state.currentRoute?.name, 'دائري جنوبي');
      expect(state.currentRoute?.code, 'A/2');
      expect(state.search, '');
      expect(state.isAdding, isTrue);
      expect(state.dirty, isTrue);
      expect(state.tab, WorkspaceTabEnum.edit);
      expect(Get.find<AppPages>().urlState.path, '/routes/edit');
    });

    testWidgets('the X and Esc close it; the backdrop does not', (tester) async {
      await pumpShellAt(tester, path: '/routes');

      await _openModal(tester);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.byType(NewRouteDialogView), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(NewRouteDialogView), findsNothing);

      await _openModal(tester);
      await tester.tap(find.byTooltip(AppStrings.confirmCancel.tr));
      await tester.pumpAndSettle();
      expect(find.byType(NewRouteDialogView), findsNothing);
      expect(_workspace.state.value.data.routes, hasLength(2));
    });
  });

  group('phone preview', () {
    testWidgets('a 380×800 phone (at most 90% of the window) with the read-only preview map', (tester) async {
      await pumpShellAt(tester, path: '/routes', height: 1000);
      await _openPreview(tester);

      final phone = find.descendant(of: find.byType(RoutePreviewView), matching: find.byType(Container)).first;
      expect(tester.getSize(phone), const Size(380, 800));
      final map = tester.widget<AppMapLayout>(
        find.descendant(of: find.byType(RoutePreviewView), matching: find.byType(AppMapLayout)),
      );
      expect(map.isPreview, isTrue);
      expect(
        tester.getSize(find.descendant(of: find.byType(RoutePreviewView), matching: find.byType(AppMapLayout))).height,
        330,
      );
    });

    testWidgets('the height follows the window: 90%, or 85% at ≤650', (tester) async {
      await pumpShellAt(tester, path: '/routes', width: 650, height: 700);
      await _openPreview(tester);

      final phone = find.descendant(of: find.byType(RoutePreviewView), matching: find.byType(Container)).first;
      expect(tester.getSize(phone).height, closeTo(700 * 0.85, 0.01));
    });

    testWidgets('at ≤650 a tall window gives a phone taller than 800 (`height:85vh`)', (tester) async {
      await pumpShellAt(tester, path: '/routes', width: 650, height: 1200);
      await _openPreview(tester);

      final phone = find.descendant(of: find.byType(RoutePreviewView), matching: find.byType(Container)).first;
      expect(tester.getSize(phone).height, closeTo(1200 * 0.85, 0.01));
    });

    testWidgets('the sheet lists the points from the destination to the origin, with their tags', (tester) async {
      await pumpShellAt(tester, path: '/routes', height: 1400);
      await _openPreview(tester);
      final sheet = find.byType(RoutePreviewView);

      final destination = tester.getTopLeft(find.descendant(of: sheet, matching: find.text('مشفى الرازي'))).dy;
      final origin = tester.getTopLeft(find.descendant(of: sheet, matching: find.text('ساحة الجامعة'))).dy;
      expect(destination, lessThan(origin));
      expect(find.descendant(of: sheet, matching: find.text(AppStrings.previewDestination.tr)), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text(AppStrings.previewOrigin.tr)), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text(AppStrings.previewNote.tr)), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text(AppStrings.phoneClock.tr)), findsOneWidget);
    });

    testWidgets('a one-point route carries both tags', (tester) async {
      await pumpShellAt(
        tester,
        path: '/routes',
        configure: (harness) => harness.repository.seed(testNetwork([testLine('one', points: 1)]), 1),
      );
      await _openPreview(tester);
      final sheet = find.byType(RoutePreviewView);

      expect(find.descendant(of: sheet, matching: find.text(AppStrings.previewOrigin.tr)), findsOneWidget);
      expect(find.descendant(of: sheet, matching: find.text(AppStrings.previewDestination.tr)), findsOneWidget);
    });

    testWidgets('a click outside, the X or Esc closes it; a click inside does not', (tester) async {
      await pumpShellAt(tester, path: '/routes');

      await _openPreview(tester);
      await tester.tap(
        find.descendant(of: find.byType(RoutePreviewView), matching: find.text(AppStrings.phoneClock.tr)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RoutePreviewView), findsOneWidget);

      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.byType(RoutePreviewView), findsNothing);

      await _openPreview(tester);
      await tester.tap(find.byTooltip(AppStrings.confirmCancel.tr));
      await tester.pumpAndSettle();
      expect(find.byType(RoutePreviewView), findsNothing);

      await _openPreview(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(RoutePreviewView), findsNothing);
    });
  });
}
