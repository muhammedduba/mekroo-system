import 'package:web/web.dart' as web;

import 'mock_server_storage.dart';

MockServerStorage createMockServerStorage() => _LocalMockServerStorage();

class _LocalMockServerStorage implements MockServerStorage {
  @override
  String? read(String key) => web.window.localStorage.getItem(key);

  @override
  void write(String key, String value) => web.window.localStorage.setItem(key, value);

  @override
  void remove(String key) => web.window.localStorage.removeItem(key);
}
