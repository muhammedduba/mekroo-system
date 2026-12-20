import 'package:flutter/material.dart';
import 'package:mekroo/app/configs/animations/app_page_transitions.dart';
import 'app_colors.dart';
import 'app_widget_styles.dart';

abstract class AppTheme {
  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.backgroundLight,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.surfaceLight,
          error: AppColors.error,
          onPrimary: AppColors.white,
          onSecondary: AppColors.white,
          onSurface: AppColors.textPrimaryLight,
          onError: AppColors.white,
        ),
        elevatedButtonTheme: AppWidgetStyles.elevatedButtonLightTheme,
        inputDecorationTheme: AppWidgetStyles.inputDecorationLightTheme,
        cardTheme: AppWidgetStyles.cardLightTheme,
        appBarTheme: AppWidgetStyles.appBarLightTheme,
        dividerColor: AppColors.dividerLight,
        pageTransitionsTheme: _pageTransitions,
      );

  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        primaryColor: AppColors.primaryLight,
        scaffoldBackgroundColor: AppColors.backgroundDark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primaryLight,
          secondary: AppColors.secondaryLight,
          surface: AppColors.surfaceDark,
          error: AppColors.error,
          onPrimary: AppColors.white,
          onSecondary: AppColors.white,
          onSurface: AppColors.textPrimaryDark,
          onError: AppColors.white,
        ),
        elevatedButtonTheme: AppWidgetStyles.elevatedButtonDarkTheme,
        inputDecorationTheme: AppWidgetStyles.inputDecorationDarkTheme,
        cardTheme: AppWidgetStyles.cardDarkTheme,
        appBarTheme: AppWidgetStyles.appBarDarkTheme,
        dividerColor: AppColors.dividerDark,
        pageTransitionsTheme: _pageTransitions,
      );

  /// Same smooth, iOS-like push on every platform.
  static const PageTransitionsTheme _pageTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: AppPageTransitionsBuilder(),
      TargetPlatform.iOS: AppPageTransitionsBuilder(),
      TargetPlatform.macOS: AppPageTransitionsBuilder(),
      TargetPlatform.windows: AppPageTransitionsBuilder(),
      TargetPlatform.linux: AppPageTransitionsBuilder(),
      TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
    },
  );
}
