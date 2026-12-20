import 'package:flutter/material.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';

import 'app_colors.dart';

abstract class AppShadows {
  /// Cards and buttons floating over the map.
  static List<BoxShadow> get floating => [
        BoxShadow(
          color: AppColors.black.withValues(alpha: AppConstants.opacity0_1),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];

  /// Surfaces sitting on the top edge of the screen (shadow cast downwards).
  static List<BoxShadow> get header => [
        BoxShadow(
          color: AppColors.black.withValues(alpha: AppConstants.opacity0_06),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  /// Bottom sheets (shadow cast upwards).
  static List<BoxShadow> get sheet => [
        BoxShadow(
          color: AppColors.black.withValues(alpha: AppConstants.opacity0_08),
          blurRadius: 20,
          offset: const Offset(0, -4),
        ),
      ];
}
