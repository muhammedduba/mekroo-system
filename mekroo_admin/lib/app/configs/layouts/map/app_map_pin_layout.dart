import 'package:flutter/material.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_shadows.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';

/// `.pin`: a numbered 24px circle centered on its point, with the point name above it (`.pin span`)
/// on the first and the last pin.
class AppMapPinLayout extends StatelessWidget {
  /// The marker box: the pin is centered on the point.
  static const double size = AppDimensions.width24;

  final int number;
  final Color color;

  /// The name label, or null for the pins in between.
  final String? label;
  final String tooltip;

  /// Reports a press on this pin before the map sees it (`closest('[data-node]')`).
  final VoidCallback onPressed;

  const AppMapPinLayout({
    super.key,
    required this.number,
    required this.color,
    required this.tooltip,
    required this.onPressed,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final label = this.label;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (_) => onPressed(),
          child: MouseRegion(
            cursor: SystemMouseCursors.move,
            child: Tooltip(
              message: tooltip,
              waitDuration: const Duration(milliseconds: AppConstants.tooltipWaitDuration),
              child: Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: AppDimensions.border3),
                  boxShadow: AppShadows.pin,
                ),
                child: Text('$number', style: AppTextStyle.pin600_10.copyWith(color: color)),
              ),
            ),
          ),
        ),
        if (label != null)
          // `bottom:30px` from the pin padding box: its bottom edge is 21px above the pin center
          Positioned(
            left: size / 2,
            bottom: AppDimensions.position33,
            child: IgnorePointer(
              child: FractionalTranslation(
                translation: const Offset(-0.5, 0),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.paddingOrMargin7,
                    horizontal: AppDimensions.paddingOrMargin10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppDimensions.radius6),
                    boxShadow: AppShadows.pinLabel,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    style: AppTextStyle.regular(AppDimensions.fontSize09).copyWith(color: AppColors.pinLabel),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
