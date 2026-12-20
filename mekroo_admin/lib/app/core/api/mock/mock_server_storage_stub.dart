import 'mock_server_storage.dart';

MockServerStorage createMockServerStorage() => MemoryMockServerStorage();

/// Kept for the session only.
class MemoryMockServerStorage implements MockServerStorage {
  final Map<String, String> _values = {};

  @override
  String? read(String key) => _values[key];

  @override
  void write(String key, String value) => _values[key] = value;

  @override
  void remove(String key) => _values.remove(key);
}
