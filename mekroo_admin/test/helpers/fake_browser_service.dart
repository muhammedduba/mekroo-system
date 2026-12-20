import 'dart:ui' show Rect;

import 'package:mekroo_admin/app/core/services/browser/app_browser_service.dart';

/// One `pickColor` request.
typedef ColorPickRequest = ({String color, Rect rect, void Function(String color) onChanged});

/// Records the leave-warning changes, the links the app asked the browser to open and the colour
/// picker requests.
class FakeBrowserService implements AppBrowserService {
  final List<bool> leaveWarnings = [];
  final List<String> newTabs = [];
  final List<String> windowPaths = [];
  final List<String> replacedAddresses = [];
  final List<ColorPickRequest> colorPicks = [];

  @override
  String address = '/';

  bool get isLeaveWarning => leaveWarnings.isNotEmpty && leaveWarnings.last;

  @override
  set leaveWarning(bool value) => leaveWarnings.add(value);

  @override
  void openInNewTab(String url) => newTabs.add(url);

  @override
  void openInWindow(String path) => windowPaths.add(path);

  @override
  void replaceAddress(String path) {
    replacedAddresses.add(path);
    address = path;
  }

  @override
  void pickColor({required String color, required Rect rect, required void Function(String color) onChanged}) =>
      colorPicks.add((color: color, rect: rect, onChanged: onChanged));

  /// The user picks [color] in the last opened picker (an `input` event).
  void emitColor(String color) => colorPicks.last.onChanged(color);
}
