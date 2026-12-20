import 'dart:ui' show Rect;

import 'app_browser_service.dart';

/// Outside a browser (unit tests on the VM) there is no page to protect, open or pick from.
AppBrowserService createBrowserService() => _AppBrowserServiceStub();

class _AppBrowserServiceStub implements AppBrowserService {
  @override
  set leaveWarning(bool value) {}

  @override
  void openInNewTab(String url) {}

  @override
  void openInWindow(String path) {}

  @override
  String get address => '/';

  @override
  void replaceAddress(String path) {}

  @override
  void pickColor({required String color, required Rect rect, required void Function(String color) onChanged}) {}
}
