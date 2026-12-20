import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_focus_ring_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_icon_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_select_layout.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/features/cities/design/page/views/new_city_dialog_view.dart';
import 'package:mekroo_admin/app/features/routes/list/design/page/views/new_route_dialog_view.dart';
import 'package:mekroo_admin/app/features/routes/shared/design/views/route_preview_view.dart';
import 'package:mekroo_admin/app/routes/app_pages.dart';

import '../../helpers/pump_app.dart';

/// Keyboard rules around overlays (spec US2, FR-008–FR-010; contracts §2): Enter submits from any
/// modal field, Esc closes every overlay, the focus starts inside, wraps inside and comes back.
WorkspaceController get _workspace => Get.find<WorkspaceController>();

String get _path => Get.find<AppPages>().urlState.path;

FocusNode? get _focus => FocusManager.instance.primaryFocus;

/// Whether the focused control sits inside [overlay].
bool _focusInside(Finder overlay) {
  final context = _focus?.context;
  if (context == null) return false;
  return overlay.evaluate().any((element) {
    var inside = false;
    context.visitAncestorElements((ancestor) {
      inside = ancestor == element;
      return !inside;
    });
    return inside;
  });
}

/// Whether the focused control belongs to the widget of type [T] matched by [finder].
bool _focusOn(Finder finder) {
  final context = _focus?.context;
  if (context == null) return false;
  final targets = finder.evaluate().toSet();
  var found = targets.contains(context);
  if (!found) {
    context.visitAncestorElements((ancestor) {
      found = targets.contains(ancestor);
      return !found;
    });
  }
  return found;
}

Future<void> _tab(WidgetTester tester, {bool backwards = false}) async {
  if (backwards) await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  if (backwards) await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
  await tester.pump();
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

Finder _button(String label) => find.widgetWithText(AppButtonLayout, label);

Finder _iconButton(String tooltip) =>
    find.byWidgetPredicate((widget) => widget is AppIconButtonLayout && widget.tooltip == tooltip);

Finder _field(Type dialog, int index) =>
    find.descendant(of: find.byType(dialog), matching: find.byType(TextField)).at(index);

void main() {
  setUpAll(preloadAppFonts);
  tearDown(Get.reset);

  group('new-route modal', () {
    Future<void> open(WidgetTester tester) async {
      await pumpShellAt(tester, path: '/routes');
      await tester.tap(find.text(AppStrings.newRoute.tr));
      await tester.pumpAndSettle();
    }

    testWidgets('opens on the name; Tab wraps through X, name, code, create without leaving it', (tester) async {
      await open(tester);
      final modal = find.byType(NewRouteDialogView);
      expect(_focusOn(_field(NewRouteDialogView, 0)), isTrue);

      final start = _focus;
      for (var i = 0; i < 4; i++) {
        await _tab(tester);
        expect(_focusInside(modal), isTrue, reason: 'Tab $i left the modal');
      }
      expect(_focus, start);

      await _tab(tester, backwards: true);
      expect(_focusOn(_iconButton(AppStrings.confirmCancel.tr)), isTrue);
    });

    testWidgets('Enter in the code field submits; Enter with a missing field shows its bubble', (tester) async {
      await open(tester);
      await tester.enterText(_field(NewRouteDialogView, 0), 'دائري جنوبي');
      // Enter in the name with the code empty: the code is focused and its message shows
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(find.byType(NewRouteDialogView), findsOneWidget);
      expect(find.text(AppStrings.fieldRequired.tr), findsOneWidget);
      expect(_focusOn(_field(NewRouteDialogView, 1)), isTrue);

      await tester.enterText(_field(NewRouteDialogView, 1), 'A/2');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.byType(NewRouteDialogView), findsNothing);
      expect(_workspace.state.value.currentRoute?.code, 'A/2');
    });
  });

  group('new-city modal', () {
    Future<void> open(WidgetTester tester) async {
      await pumpShellAt(tester, path: '/cities');
      await tester.tap(find.text(AppStrings.addCity.tr));
      await tester.pumpAndSettle();
    }

    testWidgets('opens on the name; Tab wraps through X, name, lat, lng, create', (tester) async {
      await open(tester);
      final modal = find.byType(NewCityDialogView);
      expect(_focusOn(_field(NewCityDialogView, 0)), isTrue);

      final start = _focus;
      for (var i = 0; i < 5; i++) {
        await _tab(tester);
        expect(_focusInside(modal), isTrue, reason: 'Tab $i left the modal');
      }
      expect(_focus, start);
    });

    testWidgets('Enter in a coordinate field submits; Esc closes without adding', (tester) async {
      await open(tester);
      await tester.enterText(_field(NewCityDialogView, 0), 'حمص');
      await tester.tap(_field(NewCityDialogView, 2));
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.byType(NewCityDialogView), findsNothing);
      expect(_workspace.state.value.data.cities, hasLength(3));

      await tester.tap(find.text(AppStrings.addCity.tr));
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.escape);
      expect(find.byType(NewCityDialogView), findsNothing);
      expect(_workspace.state.value.data.cities, hasLength(3));
    });
  });

  group('phone preview', () {
    testWidgets('the focus moves in, Tab stays on its X, Esc closes it and the focus returns to "معاينة"', (
      tester,
    ) async {
      await pumpShellAt(tester, path: '/routes');
      final preview = _button(AppStrings.preview.tr);
      await tester.ensureVisible(preview);
      await tester.pumpAndSettle();

      // Keyboard user: focus "معاينة", then Enter
      while (!_focusOn(preview)) {
        await _tab(tester);
      }
      final opener = _focus;
      await _key(tester, LogicalKeyboardKey.enter);
      final phone = find.byType(RoutePreviewView);
      expect(phone, findsOneWidget);
      expect(_focusInside(phone), isTrue);

      for (var i = 0; i < 3; i++) {
        await _tab(tester);
        expect(_focusInside(phone), isTrue, reason: 'Tab $i left the preview');
      }

      await _key(tester, LogicalKeyboardKey.escape);
      expect(phone, findsNothing);
      expect(_focus, opener);
    });
  });

  group('confirmation', () {
    testWidgets('opens on cancel (D4): Enter cancels; Esc cancels; the focus returns to the opener', (tester) async {
      await pumpShellAt(tester, path: '/routes/edit');
      final delete = _iconButton(AppStrings.deleteRoute.tr);
      while (!_focusOn(delete)) {
        await _tab(tester);
      }
      final opener = _focus;

      await _key(tester, LogicalKeyboardKey.enter);
      expect(_focusOn(_button(AppStrings.confirmCancel.tr)), isTrue);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(_workspace.state.value.data.routes, hasLength(2));
      expect(_focus, opener);

      await _key(tester, LogicalKeyboardKey.enter);
      await _key(tester, LogicalKeyboardKey.escape);
      expect(find.text(AppStrings.confirmYes.tr), findsNothing);
      expect(_workspace.state.value.data.routes, hasLength(2));
      expect(_focus, opener);
    });

    testWidgets('a confirmed city delete moves the focus to the nearest control, not the page start', (tester) async {
      await pumpShellAt(tester, path: '/cities');
      // Damascus (no routes) is the second row
      final delete = _iconButton(AppStrings.deleteCity.tr).at(1);
      while (!_focusOn(delete)) {
        await _tab(tester);
      }

      await _key(tester, LogicalKeyboardKey.enter);
      await _tab(tester, backwards: true);
      expect(_focusOn(_button(AppStrings.confirmYes.tr)), isTrue);
      await _key(tester, LogicalKeyboardKey.enter);

      expect(_workspace.state.value.data.cities, hasLength(1));
      // Aleppo's delete button, the control drawn nearest to the removed one
      expect(_focusOn(_iconButton(AppStrings.deleteCity.tr)), isTrue);
    });
  });

  group('Esc outside overlays', () {
    testWidgets('with a select menu open, Esc closes only the menu', (tester) async {
      await pumpShellAt(tester, path: '/routes/edit');
      final status = find.descendant(
        of: find.byWidgetPredicate((widget) => widget is AppSelectLayout),
        matching: find.byWidgetPredicate((widget) => widget is DropdownButton),
      );
      await tester.ensureVisible(status);
      await tester.pumpAndSettle();
      await tester.tap(status);
      await tester.pumpAndSettle();
      // The closed select shows "مسودة" only; the open menu lists "نشط"
      expect(find.text(AppStrings.statusActive.tr), findsOneWidget, reason: 'menu open');

      await _key(tester, LogicalKeyboardKey.escape);
      expect(find.text(AppStrings.statusActive.tr), findsNothing, reason: 'menu closed');
      expect(_path, '/routes/edit');
    });

    testWidgets('with nothing open, Esc does nothing (no navigation, no field change)', (tester) async {
      await pumpShellAt(tester, path: '/routes/edit');
      final name = find.widgetWithText(TextField, 'دائري شمالي');
      await tester.tap(name);
      await tester.pump();

      await _key(tester, LogicalKeyboardKey.escape);
      expect(_path, '/routes/edit');
      expect(find.widgetWithText(TextField, 'دائري شمالي'), findsOneWidget);
      expect(_workspace.state.value.dirty, isFalse);
    });
  });

  group(':focus-visible after a move into an overlay', () {
    bool closeRingVisible(WidgetTester tester) {
      final close = find.descendant(
        of: find.byType(RoutePreviewView),
        matching: find.byWidgetPredicate((widget) => widget is AppIconButtonLayout),
      );
      final paint = tester.widget<CustomPaint>(
        find
            .descendant(
              of: find.descendant(of: close, matching: find.byType(AppFocusRingLayout)),
              matching: find.byType(CustomPaint),
            )
            .first,
      );
      return (paint.foregroundPainter! as dynamic).visible as bool;
    }

    testWidgets('opened with the mouse: the X has the focus but no ring, as in Chrome', (tester) async {
      await pumpShellAt(tester, path: '/routes');
      final preview = _button(AppStrings.preview.tr);
      await tester.ensureVisible(preview);
      await tester.pumpAndSettle();
      await tester.tap(preview);
      await tester.pumpAndSettle();

      expect(_focusInside(find.byType(RoutePreviewView)), isTrue);
      expect(closeRingVisible(tester), isFalse);
    });

    testWidgets('opened with Enter: the X shows the ring', (tester) async {
      await pumpShellAt(tester, path: '/routes');
      final preview = _button(AppStrings.preview.tr);
      while (!_focusOn(preview)) {
        await _tab(tester);
      }
      // The key is still down when the focus moves in
      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(closeRingVisible(tester), isTrue);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
    });
  });
}
