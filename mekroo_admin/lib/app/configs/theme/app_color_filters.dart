import 'dart:ui';

import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';

/// CSS `filter` functions as color matrices.
abstract class AppColorFilters {
  /// W3C luminance weights of the `saturate()` matrix.
  static const double _red = 0.213;
  static const double _green = 0.715;
  static const double _blue = 0.072;

  /// `.tiles {filter:saturate(.35) brightness(1.03)}`
  static final ColorFilter tiles = ColorFilter.matrix(
    matrix(saturation: AppDimensions.tilesSaturation, brightness: AppDimensions.tilesBrightness),
  );

  /// `saturate(s)` then `brightness(b)`, as a 4×5 row-major matrix.
  static List<double> matrix({required double saturation, required double brightness}) {
    final s = saturation;
    final b = brightness;
    return [
      (_red + (1 - _red) * s) * b, (_green - _green * s) * b, (_blue - _blue * s) * b, 0, 0, //
      (_red - _red * s) * b, (_green + (1 - _green) * s) * b, (_blue - _blue * s) * b, 0, 0, //
      (_red - _red * s) * b, (_green - _green * s) * b, (_blue + (1 - _blue) * s) * b, 0, 0, //
      0, 0, 0, 1, 0, //
    ];
  }
}
