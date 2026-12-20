import 'mock_server_storage_stub.dart' if (dart.library.js_interop) 'mock_server_storage_web.dart';

/// Where the mock server keeps its saved network between page loads: the browser `localStorage`
/// (memory only on the VM).
abstract class MockServerStorage {
  factory MockServerStorage() => createMockServerStorage();

  String? read(String key);

  void write(String key, String value);

  void remove(String key);
}
