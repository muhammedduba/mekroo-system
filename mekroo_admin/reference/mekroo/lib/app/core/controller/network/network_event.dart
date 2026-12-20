import 'package:connectivity_plus/connectivity_plus.dart';

abstract class NetworkEvent {
  factory NetworkEvent.checkRequested() = NetworkCheckRequestedEvent;
  factory NetworkEvent.listenStarted() = NetworkListenStartedEvent;
  factory NetworkEvent.statusChanged(List<ConnectivityResult> results) = NetworkStatusChangedEvent;
}

class NetworkCheckRequestedEvent implements NetworkEvent {
  NetworkCheckRequestedEvent();
}

class NetworkListenStartedEvent implements NetworkEvent {
  NetworkListenStartedEvent();
}

class NetworkStatusChangedEvent implements NetworkEvent {
  final List<ConnectivityResult> results;
  NetworkStatusChangedEvent(this.results);
}
