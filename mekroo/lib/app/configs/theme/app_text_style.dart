import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

abstract class AppTextStyle {
  static TextStyle displayLarge(BuildContext context) => GoogleFonts.alexandria(
        fontSize: 40,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).textTheme.displayLarge?.color ?? AppColors.textPrimaryLight,
      );

  static TextStyle displayMedium(BuildContext context) => GoogleFonts.alexandria(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).textTheme.displayMedium?.color ?? AppColors.textPrimaryLight,
      );

  static TextStyle headlineLarge(BuildContext context) => GoogleFonts.alexandria(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: Theme.of(context).textTheme.headlineLarge?.color ?? AppColors.textPrimaryLight,
      );

  static TextStyle headlineMedium(BuildContext context) => GoogleFonts.alexandria(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).textTheme.headlineMedium?.color ?? AppColors.textPrimaryLight,
      );

  static TextStyle titleLarge(BuildContext context) => GoogleFonts.alexandria(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).textTheme.titleLarge?.color ?? AppColors.textPrimaryLight,
      );

  static TextStyle titleMedium(BuildContext context) => GoogleFonts.alexandria(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: Theme.of(context).textTheme.titleMedium?.color ?? AppColors.textPrimaryLight,
      );

  static TextStyle bodyLarge(BuildContext context) => GoogleFonts.alexandria(
        fontSize: 16,
        fontWeight: FontWeight.normal,
        color: Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.textPrimaryLight,
      );

  static TextStyle bodyMedium(BuildContext context) => GoogleFonts.alexandria(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: Theme.of(context).textTheme.bodyMedium?.color ?? AppColors.textSecondaryLight,
      );

  static TextStyle labelSmall(BuildContext context) => GoogleFonts.alexandria(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: Theme.of(context).textTheme.labelSmall?.color ?? AppColors.textSecondaryLight,
      );
}

extension AppTextStyleX on BuildContext {
  TextStyle get displayLarge => AppTextStyle.displayLarge(this);
  TextStyle get displayMedium => AppTextStyle.displayMedium(this);
  TextStyle get headlineLarge => AppTextStyle.headlineLarge(this);
  TextStyle get headlineMedium => AppTextStyle.headlineMedium(this);
  TextStyle get titleLarge => AppTextStyle.titleLarge(this);
  TextStyle get titleMedium => AppTextStyle.titleMedium(this);
  TextStyle get bodyLarge => AppTextStyle.bodyLarge(this);
  TextStyle get bodyMedium => AppTextStyle.bodyMedium(this);
  TextStyle get labelSmall => AppTextStyle.labelSmall(this);
}
