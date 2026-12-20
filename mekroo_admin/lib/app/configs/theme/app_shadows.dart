import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Every `box-shadow` of `globals.css` (`x y blur [spread] color`).
abstract class AppShadows {
  /// `.button.primary`: 0 2px 3px #2e9d5212
  static List<BoxShadow> get buttonPrimary => const [
    BoxShadow(color: AppColors.buttonPrimaryShadow, blurRadius: 3, offset: Offset(0, 2)),
  ];

  /// `.avatar`, `.profile>span`: 0 0 0 1px #dce6df (ring)
  static List<BoxShadow> get avatarRing => const [BoxShadow(color: AppColors.avatarRing, spreadRadius: 1)];

  /// `.pin`: 0 1px 5px #0002
  static List<BoxShadow> get pin => const [BoxShadow(color: AppColors.shadow13, blurRadius: 5, offset: Offset(0, 1))];

  /// `.pin span`: 0 2px 8px #0001
  static List<BoxShadow> get pinLabel => const [
    BoxShadow(color: AppColors.shadow7, blurRadius: 8, offset: Offset(0, 2)),
  ];

  /// `.map-label`: 0 2px 4px #0001
  static List<BoxShadow> get mapLabel => const [
    BoxShadow(color: AppColors.shadow7, blurRadius: 4, offset: Offset(0, 2)),
  ];

  /// `.map-tools`: 0 2px 5px #0001
  static List<BoxShadow> get mapTools => const [
    BoxShadow(color: AppColors.shadow7, blurRadius: 5, offset: Offset(0, 2)),
  ];

  /// `.map-note`: 0 2px 6px #0001
  static List<BoxShadow> get mapNote => const [
    BoxShadow(color: AppColors.shadow7, blurRadius: 6, offset: Offset(0, 2)),
  ];

  /// `.toast`: 0 6px 30px #0002
  static List<BoxShadow> get toast => const [
    BoxShadow(color: AppColors.shadow13, blurRadius: 30, offset: Offset(0, 6)),
  ];

  /// `.modal`: 0 20px 80px #0002
  static List<BoxShadow> get modal => const [
    BoxShadow(color: AppColors.shadow13, blurRadius: 80, offset: Offset(0, 20)),
  ];

  /// `.phone`: 0 20px 70px #0004
  static List<BoxShadow> get phone => const [
    BoxShadow(color: AppColors.shadow27, blurRadius: 70, offset: Offset(0, 20)),
  ];
}
