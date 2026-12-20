import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/features/settings/design/controller/settings_controller.dart';
import 'package:mekroo_admin/app/features/settings/design/controller/settings_event.dart';

import '../../../helpers/workspace_harness.dart';

void main() {
  setUpArabic();

  late WorkspaceHarness workspace;
  late SettingsController controller;

  setUp(() async {
    workspace = WorkspaceHarness();
    await workspace.load();
    controller = SettingsController(workspace.controller)..onInit();
  });

  tearDown(() => controller.onClose());

  Future<void> on(SettingsEvent event) async {
    controller.on(event: event);
    await pumpEventQueue();
  }

  test('starts on the demo transfer time', () {
    expect(controller.state.value.transfer, 3);
  });

  test('the transfer time is stored as given, out of range too, and marks the workspace unsaved', () async {
    await on(SettingsEvent.transferChanged(10));
    expect(workspace.state.data.transfer, 10);
    expect(controller.state.value.transfer, 10);
    expect(workspace.state.dirty, isTrue);

    await on(SettingsEvent.transferChanged(70));
    expect(workspace.state.data.transfer, 70);
  });

  test('export downloads the current network, unsaved edits included', () async {
    await on(SettingsEvent.transferChanged(9));
    await on(SettingsEvent.exportPressed());

    final download = workspace.downloads.files.single;
    expect(download.fileName, AppConstants.exportFileName);
    final json = jsonDecode(download.text) as Map<String, dynamic>;
    expect(json['version'], 1);
    expect(json['transfer'], 9);
  });
}
