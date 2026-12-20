import 'package:flutter/material.dart';

/// Route-color tints of the original: `color + '15'` and `color + '16'` append a hex alpha to a `#rrggbb` color.
extension AppColorExtension on Color {
  static const int _alpha15 = 0x15;
  static const int _alpha16 = 0x16;

  /// `.route-bus` background of a route card (`r.color + '15'`).
  Color get tint15 => withAlpha(_alpha15);

  /// `.route-bus` background of the map bottom bar (`line.color + '16'`).
  Color get tint16 => withAlpha(_alpha16);
}

/// Route colors are stored as `#rrggbb` strings (the `<input type="color">` value).
extension AppHexColorExtension on String {
  static const int _radix = 16;
  static const int _opaque = 0xFF000000;

  /// The opaque color of a `#rrggbb` string.
  Color get hexColor => Color(_opaque | int.parse(substring(1), radix: _radix));
}
