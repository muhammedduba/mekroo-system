import 'dart:async';
import 'package:mekroo/app/configs/storage/app_keys_storage.dart';
import 'package:mekroo/app/configs/storage/app_preference_storage.dart';
import 'package:mekroo/app/core/controller/network/network_controller.dart';
import 'package:mekroo/app/core/sync/feature_syncer.dart';

class SyncManager {
  final NetworkController networkController;
  final AppPreferenceStorage storage;
  final List<FeatureSyncer> _syncers = [];

  StreamSubscription? _subscription;
  bool _previouslyConnected = false;

  final StreamController<void> _syncCompletedController =
      StreamController<void>.broadcast();

  Stream<void> get onSyncCompleted => _syncCompletedController.stream;

  SyncManager({
    required this.networkController,
    required this.storage,
  });

  void register(FeatureSyncer syncer) {
    _syncers.add(syncer);
  }

  void start() {
    _previouslyConnected = networkController.state.value.isConnected;

    _subscription = networkController.state.stream.listen((state) {
      if (!_previouslyConnected && state.isConnected) {
        _runAll();
      }
      _previouslyConnected = state.isConnected;
    });
  }

  Future<void> _runAll() async {
    final isLoggedIn = await storage.readString(AppKeysStorage.isLoggedIn);
    if (isLoggedIn != 'true') return;

    for (final syncer in _syncers) {
      try {
        await syncer.sync();
      } catch (_) {}
    }
    if (!_syncCompletedController.isClosed) {
      _syncCompletedController.add(null);
    }
  }

  void dispose() {
    _subscription?.cancel();
    _syncCompletedController.close();
  }
}
