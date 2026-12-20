import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_fonts.dart';

import 'app_colors.dart';

/// Typography of `globals.css`: `font:13px Alexandria,Arial,sans-serif`, the element defaults, and the Arial rules.
///
/// Every style starts with the body color; call sites change it with `copyWith`. Every style is on Chrome's
/// `line-height:normal` line ([normalLine]); the CSS rules with their own `line-height` set `height` over it.
abstract class AppTextStyle {
  //region Alexandria by weight
  static TextStyle light(double size) => _alexandria(size, AppFontWeight.light);

  static TextStyle regular(double size) => _alexandria(size, AppFontWeight.regular);

  static TextStyle medium(double size) => _alexandria(size, AppFontWeight.medium);

  static TextStyle semiBold(double size) => _alexandria(size, AppFontWeight.semiBold);

  /// `<b>`, `<strong>`, `h2`, `h3` without a weight rule.
  static TextStyle bold(double size) => _alexandria(size, AppFontWeight.bold);

  //endregion Alexandria by weight

  //region Element defaults
  /// `body`
  static TextStyle get body => regular(AppDimensions.fontSize13);

  /// `h1` (22px at ≤650)
  static TextStyle h1({required bool isMobile}) => arabicLetterSpacing(
    semiBold(isMobile ? AppDimensions.fontSize22 : AppDimensions.fontSize27),
    AppDimensions.letterSpacingTight,
  );

  /// `letter-spacing` on Arabic text as Chrome draws it: never inside joined letters, so only the spaces get it
  /// (Flutter applies none to Arabic). Latin text in [style] gets it as usual.
  static TextStyle arabicLetterSpacing(TextStyle style, double spacing) =>
      style.copyWith(letterSpacing: spacing, wordSpacing: spacing);

  /// `h2`
  static TextStyle get h2 => bold(AppDimensions.fontSize19);

  /// The line of a smaller inline text in a 13px block (`<div><b>…</b></div>`): it holds the block's strut,
  /// so it is at least 16px tall, with the text on the strut's baseline.
  static StrutStyle get bodyStrut => StrutStyle.fromTextStyle(body);

  /// `p`: color and line height; the size comes from the rule using it.
  static TextStyle paragraph(double size) =>
      regular(size).copyWith(color: AppColors.paragraph, height: AppDimensions.lineHeight1_9);

  /// `label`
  static TextStyle get label => regular(AppDimensions.fontSize11).copyWith(color: AppColors.label);

  /// `input, select`
  static TextStyle get field => body.copyWith(color: AppColors.fieldText);

  /// [style] on Chrome's `line-height:normal` line, which rounds the font's ascent, descent and line gap
  /// separately (Alexandria 10px → 13, 13px → 16, 19px → 23; Arial 10px → 11), unlike Flutter's own taller line.
  /// Every catalogue style already has it; call it again after changing the size with `copyWith(fontSize:)`.
  static TextStyle normalLine(TextStyle style) {
    // CSS splits the leading in half above and below the text
    return style.copyWith(
      height: normalLineOf(style) / style.fontSize!,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }

  /// The height of Chrome's `line-height:normal` line for the font and size of [style], in whole pixels.
  static double normalLineOf(TextStyle style) {
    final size = style.fontSize!;
    final isArimo = style.fontFamily?.startsWith(_arimoFamily) ?? false;
    return isArimo
        ? (size * AppDimensions.arimoAscent).roundToDouble() +
              (size * AppDimensions.arimoDescent).roundToDouble() +
              (size * AppDimensions.arimoLineGap).roundToDouble()
        : (size * AppDimensions.alexandriaAscent).roundToDouble() +
              (size * AppDimensions.alexandriaDescent).roundToDouble();
  }

  //endregion Element defaults

  //region Arial rules (rendered with Arimo)
  /// `.eyebrow`: `font:10px Arial; letter-spacing:2px`
  static TextStyle get eyebrow10 => _arimo(
    AppDimensions.fontSize10,
    AppFontWeight.regular,
  ).copyWith(color: AppColors.eyebrow, letterSpacing: AppDimensions.letterSpacingWide);

  /// `.code`: `font:600 10px Arial`. Arial has no 600 face, so browsers draw it with the bold one.
  static TextStyle get code600_10 => _arimo(AppDimensions.fontSize10, AppFontWeight.bold);

  /// `.duration-chart small`: `font:10px Arial`
  static TextStyle get code10 => _arimo(AppDimensions.fontSize10, AppFontWeight.regular);

  /// `.point-index`, `.read-point>span`: `font:11px Arial`
  static TextStyle get index11 => _arimo(AppDimensions.fontSize11, AppFontWeight.regular);

  /// `.pin`: `font:600 10px Arial`
  static TextStyle get pin600_10 => code600_10;

  /// `.attribution`: `font:9px Arial`
  static TextStyle get attribution9 => _arimo(AppDimensions.fontSize09, AppFontWeight.regular);

  /// `.phone-sheet h2 span`: `font:14px Arial`
  static TextStyle get phoneCode14 => _arimo(AppDimensions.fontSize14, AppFontWeight.regular);

  //endregion Arial rules

  static const String _arimoFamily = 'Arimo';

  static TextStyle _alexandria(double size, FontWeight weight) =>
      normalLine(GoogleFonts.alexandria(fontSize: size, fontWeight: weight, color: AppColors.text));

  /// Arimo with its exact glyph widths ([AppDimensions.letterSpacingExactGlyphs]), like Chrome's Arial.
  static TextStyle _arimo(double size, FontWeight weight) => normalLine(
    GoogleFonts.arimo(
      fontSize: size,
      fontWeight: weight,
      color: AppColors.text,
      letterSpacing: AppDimensions.letterSpacingExactGlyphs,
    ),
  );
}

extension AppTextStyleX on BuildContext {
  TextStyle get body => AppTextStyle.body;
  TextStyle get h1 => AppTextStyle.h1(isMobile: isMobile);
  TextStyle get h2 => AppTextStyle.h2;
  TextStyle get label => AppTextStyle.label;
  TextStyle get field => AppTextStyle.field;
}
