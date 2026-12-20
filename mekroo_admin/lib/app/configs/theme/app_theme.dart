import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text_style.dart';

/// Light theme only: the original dashboard has no dark mode.
abstract class AppTheme {
  static ThemeData get lightTheme {
    final body = AppTextStyle.body;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.buttonPrimary,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: body.fontFamily,

      /// Field heights come from the CSS paddings: no desktop compaction (by default the browser on a computer
      /// is a desktop platform, whose compact density takes 8px off every field).
      visualDensity: VisualDensity.standard,
      colorScheme: const ColorScheme.light(
        primary: AppColors.buttonPrimary,
        secondary: AppColors.brand,
        surface: AppColors.white,
        error: AppColors.errorText,
        onPrimary: AppColors.white,
        onSecondary: AppColors.white,
        onSurface: AppColors.text,
        onError: AppColors.white,
      ),
      textTheme: TextTheme(bodyMedium: body, bodyLarge: body, bodySmall: body, titleMedium: body, labelLarge: body),

      /// The web original has no ripple: hover and press colors come from the controls themselves.
      splashFactory: NoSplash.splashFactory,
      splashColor: AppColors.transparent,
      highlightColor: AppColors.transparent,
      hoverColor: AppColors.transparent,
      focusColor: AppColors.transparent,
      textSelectionTheme: const TextSelectionThemeData(cursorColor: AppColors.focus),
      dividerColor: AppColors.detailsBorder,
    );
  }
}
