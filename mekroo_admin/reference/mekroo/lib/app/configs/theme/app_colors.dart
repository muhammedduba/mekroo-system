import 'package:flutter/material.dart';

abstract class AppColors {
  // Brand Colors
  static const Color primary = Color(0xFF03274D); // Navy Primary (brand text on the splash design)
  static const Color primaryLight = Color(0xFF4A6BB0);
  static const Color primaryDark = Color(0xFF021B36);

  static const Color secondary = Color(0xFF06B6D4); // Cyan Secondary
  static const Color secondaryLight = Color(0xFF22D3EE);
  static const Color secondaryDark = Color(0xFF0891B2);

  static const Color accent = Color(0xFFF59E0B); // Amber Accent

  // Light Palette
  static const Color backgroundLight = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color dividerLight = Color(0xFFF1F5F9);

  // Dark Palette
  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color cardDark = Color(0xFF1E293B);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color borderDark = Color(0xFF334155);
  static const Color dividerDark = Color(0xFF1E293B);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // Map
  static const Color mapBackground = Color(0xFFF2F3F5); // Behind the tiles while they load
  static const Color mapBlue = Color(0xFF2F80ED); // User location, origin, focused field
  static const Color mapRouteOrange = Color(0xFFF7931E); // First microbus line & trip time
  static const Color mapRouteGreen = Color(0xFF27AE60); // Second microbus line
  static const Color mapPinRed = Color(0xFFE5484D); // Destination & searched place
  static const Color mapWalk = Color(0xFF4B5563); // Walking legs (line & timeline node)

  /// Microbus lines of a route, in boarding order.
  static const List<Color> routeLines = [mapRouteOrange, mapRouteGreen, mapBlue];

  // Fields, round & menu buttons
  static const Color fieldFill = Color(0xFFF3F4F6);
  static const Color fieldBorder = Color(0xFFE8EAED);
  static const Color fieldFocus = Color(0xFF1F4D8C); // Focused field border & origin glyph
  static const Color hint = Color(0xFF9CA3AF); // Hints & dashed connectors

  // Miscellaneous
  static const Color transparent = Colors.transparent;
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color grey = Color(0xFF9E9E9E);
  static const Color redLight = Color(0xFFFF6B6B);
}
