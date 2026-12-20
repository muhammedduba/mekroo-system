import 'dart:ui' show Rect;

import 'app_browser_service_stub.dart' if (dart.library.js_interop) 'app_browser_service_web.dart';

/// Browser features the app needs: the leave-page warning, the original external links and the
/// native colour picker.
abstract class AppBrowserService {
  /// The browser implementation (a no-op stub on the VM).
  factory AppBrowserService() => createBrowserService();

  /// While true, leaving the page (reload, close, another site) asks for confirmation, like the
  /// original `beforeunload` listener.
  set leaveWarning(bool value);

  /// Opens [url] in a new tab (`target="_blank"`).
  void openInNewTab(String url);

  /// Loads [path] in the whole browser window (`target="_top"`).
  void openInWindow(String path);

  /// Path of the address bar.
  String get address;

  /// Replaces the address of the current history entry with [path], without loading anything.
  void replaceAddress(String path);

  /// Opens the browser's own colour picker over [rect] (page coordinates), starting at [color]
  /// (`#rrggbb`). [onChanged] receives every picked colour, like the `input` events of
  /// `<input type="color">`. Must be called from a user action (click or key press).
  void pickColor({required String color, required Rect rect, required void Function(String color) onChanged});
}
