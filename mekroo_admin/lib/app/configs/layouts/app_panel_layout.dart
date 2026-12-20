import 'package:flutter/material.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

/// `.panel`: white card with 24px padding (15px at ≤650), 12px radius and a 300px minimum height.
class AppPanelLayout extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? maxWidth;

  const AppPanelLayout({super.key, required this.child, this.padding, this.maxWidth});

  /// The `.panel` padding at this width, for content that scrolls with it (`overflow:auto` scrolls the padding too).
  static double paddingOf(BuildContext context) {
    return context.isMobile ? AppDimensions.paddingOrMargin15 : AppDimensions.paddingOrMargin24;
  }

  @override
  Widget build(BuildContext context) {
    final defaultPadding = paddingOf(context);

    return Container(
      constraints: BoxConstraints(minHeight: AppDimensions.height300, maxWidth: maxWidth ?? double.infinity),
      padding: padding ?? EdgeInsets.all(defaultPadding),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radius12),
        border: Border.all(color: AppColors.panelBorder, width: AppDimensions.border1),
      ),
      child: child,
    );
  }
}
