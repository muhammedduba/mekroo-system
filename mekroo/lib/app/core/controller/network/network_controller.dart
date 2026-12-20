import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import 'network_event.dart';
import 'network_state.dart';

class NetworkController extends GetxController {
  //region State
  final state = NetworkState.defaultObj().obs;
  //endregion State

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  //region Lifecycle
  @override
  void onInit() {
    super.onInit();
    on(event: NetworkEvent.listenStarted());
  }

  @override
  void onClose() {
    _connectivitySubscription?.cancel();
    super.onClose();
  }
  //endregion Lifecycle

  //region Public Functions
  void on({required NetworkEvent event}) {
    if (event is NetworkCheckRequestedEvent) {
      _checkRequestedEvent(event);
    } else if (event is NetworkListenStartedEvent) {
      _listenStartedEvent(event);
    } else if (event is NetworkStatusChangedEvent) {
      _statusChangedEvent(event);
    }
  }
  //endregion Public Functions

  //region Private Event Functions
  void _checkRequestedEvent(NetworkCheckRequestedEvent event) async {
    state(state.value.copyWith(isLoading: true));
    try {
      final results = await _connectivity.checkConnectivity();
      final isConnected = _hasInternetConnection(results);
      state(state.value.copyWith(
        isLoading: false,
        isConnected: isConnected,
        connectivityResults: results,
      ));
    } catch (_) {
      state(state.value.copyWith(isLoading: false, isConnected: false));
    }
  }

  void _listenStartedEvent(NetworkListenStartedEvent event) {
    on(event: NetworkEvent.checkRequested());

    _connectivitySubscription?.cancel();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((results) {
      on(event: NetworkEvent.statusChanged(results));
    });
  }

  void _statusChangedEvent(NetworkStatusChangedEvent event) {
    final isConnected = _hasInternetConnection(event.results);
    state(state.value.copyWith(
      isLoading: false,
      isConnected: isConnected,
      connectivityResults: event.results,
    ));
  }

  bool _hasInternetConnection(List<ConnectivityResult> results) {
    return results.any(
      (result) =>
          result == ConnectivityResult.mobile ||
          result == ConnectivityResult.wifi ||
          result == ConnectivityResult.ethernet,
    );
  }
  //endregion Private Event Functions
}
