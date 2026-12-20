import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';

/// Motion durations that honor the browser "reduce motion" setting (`prefers-reduced-motion`).
extension AppMotionExtension on BuildContext {
  bool get reduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;

  /// Movement (slide, scale): removed when motion is reduced.
  Duration motion(int milliseconds) => reduceMotion ? Duration.zero : Duration(milliseconds: milliseconds);

  /// Opacity and color changes: kept, but capped when motion is reduced.
  Duration fade(int milliseconds) =>
      Duration(milliseconds: reduceMotion ? math.min(milliseconds, AppConstants.reducedFadeDuration) : milliseconds);
}
