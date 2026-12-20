import 'dart:js_interop';
import 'dart:ui' show Rect;

import 'package:web/web.dart' as web;

import 'app_browser_service.dart';

AppBrowserService createBrowserService() => _AppBrowserServiceWeb();

class _AppBrowserServiceWeb implements AppBrowserService {
  static const String _beforeUnload = 'beforeunload';
  static const String _newTab = '_blank';
  static const String _newTabFeatures = 'noopener';
  static const String _input = 'input';
  static const String _colorType = 'color';
  static const String _ariaHidden = 'aria-hidden';
  static const String _true = 'true';
  static const String _fixed = 'fixed';
  static const String _none = 'none';
  static const String _zero = '0';
  static const String _px = 'px';

  bool _isWarning = false;

  /// The hidden `<input type="color">` the picker opens from, created on the first pick.
  web.HTMLInputElement? _colorInput;
  void Function(String color)? _onColor;

  /// `e.preventDefault(); e.returnValue = ''` of the original listener.
  late final JSFunction _onBeforeUnload = ((web.BeforeUnloadEvent event) {
    event.preventDefault();
    event.returnValue = '';
  }).toJS;

  @override
  set leaveWarning(bool value) {
    if (value == _isWarning) return;
    _isWarning = value;

    if (value) {
      web.window.addEventListener(_beforeUnload, _onBeforeUnload);
    } else {
      web.window.removeEventListener(_beforeUnload, _onBeforeUnload);
    }
  }

  @override
  void openInNewTab(String url) => web.window.open(url, _newTab, _newTabFeatures);

  @override
  void openInWindow(String path) => (web.window.top ?? web.window).location.assign(path);

  @override
  String get address {
    // The screen address inside the site: hosted under a folder (`--base-href /mekroo-system/`), that folder
    // is left out, as the router does
    final path = web.window.location.pathname;
    final base = _basePath;
    if (base.isEmpty || !path.startsWith(base)) return path;
    final inside = path.substring(base.length);
    return inside.startsWith('/') ? inside : '/$inside';
  }

  @override
  void replaceAddress(String path) =>
      web.window.history.replaceState(web.window.history.state, '', '$_basePath$path');

  /// The `<base href>` folder without its trailing slash: empty when the app is served at the site root.
  String get _basePath {
    final path = Uri.parse(web.document.baseURI).path;
    return path.endsWith('/') ? path.substring(0, path.length - 1) : path;
  }

  @override
  void pickColor({required String color, required Rect rect, required void Function(String color) onChanged}) {
    final input = _colorInput ??= _createColorInput();
    _onColor = onChanged;
    input.value = color;
    // Over the swatch, so the picker opens next to it
    input.style
      ..left = '${rect.left}$_px'
      ..top = '${rect.top}$_px'
      ..width = '${rect.width}$_px'
      ..height = '${rect.height}$_px';

    try {
      input.showPicker();
    } catch (_) {
      // Browsers without `showPicker()` for colour inputs open it on click
      input.click();
    }
  }

  /// Invisible, out of the tab order and of the accessibility tree; it only hosts the picker.
  web.HTMLInputElement _createColorInput() {
    final input = web.HTMLInputElement()
      ..type = _colorType
      ..tabIndex = -1
      ..setAttribute(_ariaHidden, _true);
    input.style
      ..position = _fixed
      ..opacity = _zero
      ..pointerEvents = _none
      ..border = _zero
      ..padding = _zero
      ..margin = _zero;
    input.addEventListener(_input, ((web.Event _) => _onColor?.call(input.value)).toJS);
    web.document.body?.append(input);
    return input;
  }
}
