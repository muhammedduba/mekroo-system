import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/configs/enums/save_state_enum.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';

import '../../../helpers/workspace_harness.dart';

void main() {
  setUpArabic();

  test('the pill follows dirty ? unsaved : revision ? saved : initial', () async {
    final harness = WorkspaceHarness();
    await harness.load();
    expect(harness.state.saveState, SaveStateEnum.initial);

    await harness.on(WorkspaceEvent.transferChanged(4));
    expect(harness.state.saveState, SaveStateEnum.unsaved);

    await harness.on(WorkspaceEvent.saveRequested());
    expect(harness.state.saveState, SaveStateEnum.saved);

    await harness.on(WorkspaceEvent.transferChanged(5));
    expect(harness.state.saveState, SaveStateEnum.unsaved);
  });

  test('a failed save keeps the edits unsaved', () async {
    final harness = WorkspaceHarness();
    await harness.load();
    await harness.on(WorkspaceEvent.transferChanged(4));
    harness.repository.simulateConflict = true;

    await harness.on(WorkspaceEvent.saveRequested());
    expect(harness.state.saveState, SaveStateEnum.unsaved);
  });
}
