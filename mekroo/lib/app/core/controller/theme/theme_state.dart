import 'package:flutter/material.dart';

enum AppThemeType { light, dark, system }

class ThemeState {
  final ThemeMode themeMode;
  final AppThemeType currentThemeType;

  ThemeState({
    required this.themeMode,
    required this.currentThemeType,
  });

  factory ThemeState.defaultObj() => ThemeState(
        themeMode: ThemeMode.system,
        currentThemeType: AppThemeType.system,
      );

  ThemeState copyWith({
    ThemeMode? themeMode,
    AppThemeType? currentThemeType,
  }) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      currentThemeType: currentThemeType ?? this.currentThemeType,
    );
  }
}
