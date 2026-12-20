import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';

/// Pin drawn over the map in Flutter (e.g. the fixed pin of "choose on map").
/// Its tip is the bottom center of the widget.
class AppMapPinLayout extends StatelessWidget {
  const AppMapPinLayout({super.key});

  static double get size => AppDimensions.mapPinSize.w;

  @override
  Widget build(BuildContext context) {
    // Falls onto the map and bounces once when it appears.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: AppConstants.duration800),
      builder: (context, value, child) {
        final fall = Curves.bounceOut.transform(value);
        return Transform.translate(
          offset: Offset(0, -size * 0.9 * (1 - fall)),
          child: Opacity(opacity: (value * 5).clamp(0.0, 1.0), child: child),
        );
      },
      child: _icon(),
    );
  }

  Widget _icon() {
    return Icon(
      Icons.location_on_rounded,
      size: size,
      color: AppColors.mapPinRed,
      shadows: [
        Shadow(
          color: AppColors.black.withValues(alpha: AppConstants.opacity0_3),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ],
    );
  }
}
