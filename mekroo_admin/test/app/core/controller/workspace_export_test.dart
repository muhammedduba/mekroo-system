import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';

import '../../../helpers/reference_reader.dart';
import '../../../helpers/workspace_harness.dart';

void main() {
  setUpArabic();

  test('the demo export is byte-identical to JSON.stringify({version: 1, ...demo}, null, 2)', () async {
    final harness = WorkspaceHarness();
    await harness.load();
    await harness.on(WorkspaceEvent.exportRequested());

    final file = harness.downloads.files.single;
    expect(file.fileName, 'mekroo-network.json');
    expect(file.mimeType, 'application/json');
    // Produced by Node from the original data: see specs/002-network-data/tasks.md T028.
    expect(file.text, ReferenceReader.project('test/fixtures/demo_export.json'));
  });

  test('unsaved edits are exported; nothing is saved and the workspace stays dirty', () async {
    final harness = WorkspaceHarness();
    await harness.load();
    await harness.on(WorkspaceEvent.transferChanged(4.5));
    await harness.on(WorkspaceEvent.exportRequested());

    expect(harness.downloads.files.single.text, contains('"transfer": 4.5'));
    expect(harness.state.dirty, isTrue);
    expect(harness.state.revision, 0);
    expect((await harness.repository.getNetwork()).getOrElse(() => throw 'x').data, isNull);
  });
}
