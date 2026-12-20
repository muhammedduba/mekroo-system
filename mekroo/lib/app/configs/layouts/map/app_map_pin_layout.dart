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
