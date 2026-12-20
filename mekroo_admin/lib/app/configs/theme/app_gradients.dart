import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Every `linear-gradient` of `globals.css`.
abstract class AppGradients {
  /// `.brand-icon`: linear-gradient(150deg,#7fd670,#28b790)
  static const Gradient brandIcon = AppCssLinearGradient(
    angle: 150,
    colors: [AppColors.brandGradientStart, AppColors.brandGradientEnd],
  );

  /// `.side-tip`: linear-gradient(140deg,#eff8f2,#f6f9f5)
  static const Gradient sideTip = AppCssLinearGradient(
    angle: 140,
    colors: [AppColors.sideTipGradientStart, AppColors.sideTipGradientEnd],
  );
}

/// CSS `linear-gradient(<angle>deg, …)`: the gradient line crosses the box center at [angle]
/// (0deg points up, 90deg right) and is long enough for the corners to get the first and last colors,
/// so the result depends on the box size like in the browser. Angles are physical (not mirrored in RTL).
class AppCssLinearGradient extends LinearGradient {
  final double angle;

  const AppCssLinearGradient({required this.angle, required super.colors, super.stops});

  @override
  Shader createShader(Rect rect, {TextDirection? textDirection}) {
    final radians = angle * math.pi / 180;
    final direction = Offset(math.sin(radians), -math.cos(radians));
    final length = (rect.width * direction.dx).abs() + (rect.height * direction.dy).abs();
    final half = direction * (length / 2);

    return ui.Gradient.linear(rect.center - half, rect.center + half, colors, stops);
  }

  @override
  bool operator ==(Object other) => other is AppCssLinearGradient && other.angle == angle && super == other;

  @override
  int get hashCode => Object.hash(angle, super.hashCode);
}
