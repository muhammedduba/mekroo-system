import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_number_field_layout.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';

import '../../../helpers/pump_app.dart';

WorkspaceController get _workspace => Get.find<WorkspaceController>();

Finder get _field => find.descendant(of: find.byType(AppNumberFieldLayout), matching: find.byType(TextField));

String _text(WidgetTester tester) => tester.widget<TextField>(_field).controller!.text;

void main() {
  setUpAll(preloadAppFonts);
  tearDown(Get.reset);

  testWidgets('the field shows the transfer time; typing changes it and marks the workspace unsaved', (tester) async {
    await pumpShellAt(tester, path: '/settings');
    expect(_text(tester), '3');

    await tester.enterText(_field, '10');
    await tester.pumpAndSettle();
    expect(_workspace.state.value.data.transfer, 10);
    expect(find.text(AppStrings.saveStateUnsaved.tr), findsOneWidget);
  });

  testWidgets('typed values are not clamped (70 is kept), empty gives 0', (tester) async {
    await pumpShellAt(tester, path: '/settings');

    await tester.enterText(_field, '70');
    await tester.pumpAndSettle();
    expect(_workspace.state.value.data.transfer, 70);
    expect(_text(tester), '70');

    await tester.enterText(_field, '');
    await tester.pumpAndSettle();
    expect(_workspace.state.value.data.transfer, 0);
    expect(_text(tester), '0');
  });

  testWidgets('the arrows step by 1 within 0..60', (tester) async {
    await pumpShellAt(tester, path: '/settings');

    await tester.enterText(_field, '59');
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(_workspace.state.value.data.transfer, 60);
    expect(_text(tester), '60');

    await tester.enterText(_field, '0');
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(_workspace.state.value.data.transfer, 0);
  });

  testWidgets('"تصدير شبكة المسارات" downloads the network as it stands, like the header button', (tester) async {
    final harness = await pumpShellAt(tester, path: '/settings');

    await tester.enterText(_field, '7');
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.exportNetwork.tr));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.exportData.tr));
    await tester.pumpAndSettle();

    expect(harness.downloads.files, hasLength(2));
    final settings = harness.downloads.files.first;
    expect(settings.fileName, AppConstants.exportFileName);
    expect(settings.mimeType, AppConstants.jsonMimeType);
    expect(settings.text, harness.downloads.files.last.text, reason: 'the same file as the header');
    final json = jsonDecode(settings.text) as Map<String, dynamic>;
    expect(json['version'], 1);
    expect(json['transfer'], 7);
    expect((json['cities'] as List), hasLength(2));
    expect(_workspace.state.value.dirty, isTrue, reason: 'export does not save');
  });
}
