import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkState {
  final bool isLoading;
  final bool isConnected;
  final List<ConnectivityResult> connectivityResults;

  NetworkState({
    required this.isLoading,
    required this.isConnected,
    required this.connectivityResults,
  });

  factory NetworkState.defaultObj() => NetworkState(
        isLoading: false,
        isConnected: true,
        connectivityResults: const [ConnectivityResult.wifi],
      );

  NetworkState copyWith({
    bool? isLoading,
    bool? isConnected,
    List<ConnectivityResult>? connectivityResults,
  }) {
    return NetworkState(
      isLoading: isLoading ?? this.isLoading,
      isConnected: isConnected ?? this.isConnected,
      connectivityResults: connectivityResults ?? this.connectivityResults,
    );
  }
}
