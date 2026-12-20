import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/app_auto_table_layout.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/features/cities/design/page/views/new_city_dialog_view.dart';
import 'package:mekroo_admin/app/features/network/data/models/city_model.dart';
import 'package:mekroo_admin/app/routes/app_pages.dart';

import '../../../helpers/pump_app.dart';

WorkspaceController get _workspace => Get.find<WorkspaceController>();

Finder _field(int index) =>
    find.descendant(of: find.byType(NewCityDialogView), matching: find.byType(TextField)).at(index);

Finder get _name => _field(0);

Finder get _lat => _field(1);

Finder get _lng => _field(2);

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text(AppStrings.addCity.tr));
  await tester.pumpAndSettle();
}

Future<void> _submit(WidgetTester tester) async {
  await tester.tap(find.text(AppStrings.createCity.tr));
  await tester.pumpAndSettle();
}

bool _hasFocus(WidgetTester tester, Finder field) => tester.widget<TextField>(field).focusNode!.hasFocus;

String _text(WidgetTester tester, Finder field) => tester.widget<TextField>(field).controller!.text;

/// The messages of Arabic Chrome (measured).
const _overflow85 = 'يجب أن تكون القيمة أقل من أو تساوي ٨٥.';
const _underflow85 = 'يجب أن تكون القيمة أكبر من أو تساوي -٨٥.';
const _overflow180 = 'يجب أن تكون القيمة أقل من أو تساوي ١٨٠.';
const _underflow180 = 'يجب أن تكون القيمة أكبر من أو تساوي -١٨٠.';
const _badNumber = 'يُرجى إدخال عدد.';

void main() {
  setUpAll(preloadAppFonts);
  tearDown(Get.reset);

  for (final (width, padding) in [(1550.0, 30.0), (650.0, 22.0)]) {
    testWidgets('at $width px: the name focused, the default centre, 440px wide with $padding px padding', (
      tester,
    ) async {
      await pumpShellAt(tester, path: '/cities', width: width);
      await _open(tester);

      expect(find.text(AppStrings.addCity.tr), findsNWidgets(2), reason: 'the button and the title');
      expect(_hasFocus(tester, _name), isTrue);
      expect(_text(tester, _lat), '34.73');
      expect(_text(tester, _lng), '36.71');
      expect(find.text(AppStrings.cityNamePlaceholder.tr), findsOneWidget);

      final button = find.ancestor(of: find.text(AppStrings.createCity.tr), matching: find.byType(AnimatedContainer));
      expect(tester.getSize(button.first).width, 440 - 2 * padding);
      // `.two-col`: two equal fields 10px apart, latitude on the right
      final lat = tester.getRect(_lat);
      final lng = tester.getRect(_lng);
      expect(lat.width, closeTo(lng.width, 0.01));
      expect(lat.left - lng.right, closeTo(10 + 2, 0.01), reason: 'the gap between the 1px borders');
      expect(lat.top, lng.top);
      expect(tester.widget<TextField>(_lat).textDirection, TextDirection.ltr);
    });
  }

  testWidgets('the fields are checked in order with the browser messages', (tester) async {
    await pumpShellAt(tester, path: '/cities');
    await _open(tester);

    await tester.enterText(_lat, '90');
    await tester.enterText(_lng, '');
    await _submit(tester);
    expect(find.text(AppStrings.fieldRequired.tr), findsOneWidget, reason: 'the name first');
    expect(_hasFocus(tester, _name), isTrue);
    expect(find.text(_overflow85), findsNothing);

    await tester.enterText(_name, 'حمص');
    await _submit(tester);
    expect(find.text(_overflow85), findsOneWidget);
    expect(_hasFocus(tester, _lat), isTrue);
    expect(find.text(AppStrings.fieldRequired.tr), findsNothing);

    await tester.enterText(_lat, '-90');
    await tester.pump();
    expect(find.text(_overflow85), findsNothing, reason: 'typing hides the message');
    await _submit(tester);
    expect(find.text(_underflow85), findsOneWidget);

    await tester.enterText(_lat, '34.73');
    await _submit(tester);
    expect(find.text(AppStrings.fieldRequired.tr), findsOneWidget, reason: 'the empty longitude');
    expect(_hasFocus(tester, _lng), isTrue);

    await tester.enterText(_lng, '181');
    await _submit(tester);
    expect(find.text(_overflow180), findsOneWidget);
    await tester.enterText(_lng, '-180.5');
    await _submit(tester);
    expect(find.text(_underflow180), findsOneWidget);

    expect(find.byType(NewCityDialogView), findsOneWidget);
    expect(_workspace.state.value.data.cities, hasLength(2));
  });

  testWidgets('a text that is not a number shows "يُرجى إدخال عدد."; only number characters are typed', (tester) async {
    await pumpShellAt(tester, path: '/cities');
    await _open(tester);
    await tester.enterText(_name, 'حمص');

    for (final text in ['1e', '-', '5.', '+5']) {
      await tester.enterText(_lat, text);
      await _submit(tester);
      expect(find.text(_badNumber), findsOneWidget, reason: text);
    }

    await tester.enterText(_lat, 'x1y');
    await tester.pump();
    expect(_text(tester, _lat), '1');
    await tester.enterText(_lat, '٣٤.٥');
    await tester.pump();
    expect(_text(tester, _lat), '34.5', reason: 'Arabic-Indic digits become Western digits');
  });

  testWidgets('a name of spaces passes the browser check but keeps the modal open', (tester) async {
    await pumpShellAt(tester, path: '/cities');
    await _open(tester);

    await tester.enterText(_name, '   ');
    await _submit(tester);
    expect(find.byType(NewCityDialogView), findsOneWidget);
    expect(find.text(AppStrings.fieldRequired.tr), findsNothing);
    expect(_workspace.state.value.data.cities, hasLength(2));
  });

  testWidgets('Enter creates the city: the row enters, it becomes current, the screen stays', (tester) async {
    await pumpShellAt(tester, path: '/cities');
    final table = tester.getSize(find.byType(AppAutoTableLayout));
    await _open(tester);

    await tester.enterText(_name, '  حمص ');
    await tester.enterText(_lat, '.5');
    await tester.enterText(_lng, '1e1');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final state = _workspace.state.value;
    expect(state.data.cities.last, CityModel(id: state.cityId!, name: 'حمص', lat: 0.5, lng: 10));
    expect(state.currentCity?.name, 'حمص');
    expect(state.dirty, isTrue);
    expect(state.tab, WorkspaceTabEnum.cities);
    expect(tester.getSize(find.byType(AppAutoTableLayout)).height, lessThan(table.height + 100), reason: 'growing');

    await tester.pumpAndSettle();
    expect(find.byType(NewCityDialogView), findsNothing);
    expect(tester.getSize(find.byType(AppAutoTableLayout)).height, greaterThan(table.height));
    expect(
      find.descendant(of: find.byType(AppAutoTableLayout), matching: find.text('حمص')),
      findsOneWidget,
      reason: 'the new row',
    );
    expect(Get.find<AppPages>().urlState.path, '/cities');
    expect(find.text(AppStrings.saveStateUnsaved.tr), findsOneWidget);
  });

  testWidgets('the default centre creates a valid city', (tester) async {
    await pumpShellAt(tester, path: '/cities');
    await _open(tester);

    await tester.enterText(_name, 'حمص');
    await _submit(tester);
    expect(_workspace.state.value.data.cities.last.lat, 34.73);
    expect(_workspace.state.value.data.cities.last.lng, 36.71);
  });

  testWidgets('the X and Esc close it without adding; the backdrop does not', (tester) async {
    await pumpShellAt(tester, path: '/cities');

    await _open(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byType(NewCityDialogView), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(NewCityDialogView), findsNothing);

    await _open(tester);
    await tester.enterText(_name, 'حمص');
    await tester.tap(find.byTooltip(AppStrings.confirmCancel.tr));
    await tester.pumpAndSettle();
    expect(find.byType(NewCityDialogView), findsNothing);
    expect(_workspace.state.value.data.cities, hasLength(2));
  });
}
