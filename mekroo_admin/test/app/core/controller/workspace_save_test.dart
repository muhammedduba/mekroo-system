import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_controller.dart';
import 'package:mekroo_admin/app/core/controller/workspace/workspace_event.dart';
import 'package:mekroo_admin/app/core/error/app_failures.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_snapshot_model.dart';
import 'package:mekroo_admin/app/features/network/data/repository/network_repository.dart';

import '../../../helpers/fake_download_service.dart';
import '../../../helpers/fake_messages_service.dart';
import '../../../helpers/workspace_harness.dart';

/// A data source whose save completes only when the test says so.
class _HeldSaveRepository implements NetworkRepository {
  final saves = <(NetworkModel, int)>[];
  Completer<Either<Failure, int>>? pending;

  @override
  Future<Either<Failure, NetworkSnapshotModel>> getNetwork() async =>
      const Right(NetworkSnapshotModel(data: null, revision: 0));

  @override
  Future<Either<Failure, int>> saveNetwork(NetworkModel data, int revision) {
    saves.add((data, revision));
    pending = Completer();
    return pending!.future;
  }
}

void main() {
  setUpArabic();

  test('saving: flag on during the request, error cleared, revision 0 → 1, clean, toast', () async {
    final repository = _HeldSaveRepository();
    final messages = FakeMessagesService();
    final controller = WorkspaceController(repository, messages, FakeDownloadService());
    controller.on(event: WorkspaceEvent.started());
    await pumpEventQueue();
    controller.on(event: WorkspaceEvent.transferChanged(4));

    controller.on(event: WorkspaceEvent.saveRequested());
    await pumpEventQueue();
    expect(controller.state.value.saving, isTrue);
    expect(controller.state.value.canSave, isFalse);
    expect(controller.state.value.error, '');
    expect(repository.saves.single.$2, 0);

    repository.pending!.complete(const Right(1));
    await pumpEventQueue();
    expect(controller.state.value.saving, isFalse);
    expect(controller.state.value.revision, 1);
    expect(controller.state.value.dirty, isFalse);
    expect(messages.toasts.single, 'تم حفظ شبكة المسارات بنجاح');
  });

  test('an edit made while saving keeps the workspace unsaved (clarified deviation)', () async {
    final repository = _HeldSaveRepository();
    final messages = FakeMessagesService();
    final controller = WorkspaceController(repository, messages, FakeDownloadService());
    controller.on(event: WorkspaceEvent.started());
    await pumpEventQueue();

    controller.on(event: WorkspaceEvent.saveRequested());
    await pumpEventQueue();
    controller.on(event: WorkspaceEvent.transferChanged(7));
    repository.pending!.complete(const Right(1));
    await pumpEventQueue();

    expect(repository.saves.single.$1.transfer, 3, reason: 'the snapshot taken at the start was sent');
    expect(controller.state.value.revision, 1);
    expect(controller.state.value.dirty, isTrue);
    expect(messages.toasts.single, 'تم حفظ شبكة المسارات بنجاح');
  });

  test('a save is not sent while not loaded or while another save runs', () async {
    final repository = _HeldSaveRepository();
    final controller = WorkspaceController(repository, FakeMessagesService(), FakeDownloadService());

    controller.on(event: WorkspaceEvent.saveRequested());
    await pumpEventQueue();
    expect(repository.saves, isEmpty);

    controller.on(event: WorkspaceEvent.started());
    await pumpEventQueue();
    controller.on(event: WorkspaceEvent.saveRequested());
    controller.on(event: WorkspaceEvent.saveRequested());
    await pumpEventQueue();
    expect(repository.saves.length, 1);
  });

  test('a 409 keeps revision and edits, shows the server message', () async {
    final harness = WorkspaceHarness();
    await harness.load();
    await harness.on(WorkspaceEvent.transferChanged(4));
    harness.repository.simulateConflict = true;

    await harness.on(WorkspaceEvent.saveRequested());
    expect(harness.state.error, 'تغيرت البيانات في نافذة أخرى. أعد تحميل الصفحة قبل الحفظ.');
    expect(harness.state.revision, 0);
    expect(harness.state.dirty, isTrue);
    expect(harness.state.saving, isFalse);
  });

  test('an integrity rejection shows the server message as is', () async {
    // The workspace guards (activation, point deletion, city deletion) never produce such data,
    // so the rejection comes from the server side here.
    final harness = WorkspaceHarness();
    await harness.load();
    harness.repository.failure = BadRequestFailure(message: 'تحقق من المدن ونقاط المسارات النشطة');

    await harness.on(WorkspaceEvent.saveRequested());
    expect(harness.state.error, 'تحقق من المدن ونقاط المسارات النشطة');
    expect(harness.state.saving, isFalse);
  });

  test('a field out of range (transfer 90, not clamped by settings) is rejected by the server rules', () async {
    final harness = WorkspaceHarness();
    await harness.load();
    await harness.on(WorkspaceEvent.transferChanged(90));

    await harness.on(WorkspaceEvent.saveRequested());
    expect(harness.state.error, 'تعذر حفظ البيانات، تحقق من الحقول وأعد المحاولة');
    expect(harness.state.revision, 0);
  });

  test('two saves in a row: 0 → 1 → 2, the error of a failed save is cleared by the next one', () async {
    final harness = WorkspaceHarness();
    await harness.load();
    await harness.on(WorkspaceEvent.saveRequested());
    expect(harness.state.revision, 1);

    harness.repository.simulateConflict = true;
    await harness.on(WorkspaceEvent.saveRequested());
    expect(harness.state.error, isNotEmpty);

    harness.repository.simulateConflict = false;
    await harness.on(WorkspaceEvent.saveRequested());
    expect(harness.state.error, '');
    expect(harness.state.revision, 2);
  });
}
