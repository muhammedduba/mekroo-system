import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_shadows.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';

/// A form field with the bubble the browser shows under it when the form refuses to submit
/// ("يُرجى ملء هذا الحقل.", "يُرجى إدخال عدد.", the range messages). No bubble without a [message].
class AppFieldBubbleLayout extends StatelessWidget {
  final String? message;
  final Widget child;

  const AppFieldBubbleLayout({super.key, required this.message, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        child,
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin6),
            child: Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.paddingOrMargin7,
                  horizontal: AppDimensions.paddingOrMargin10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppDimensions.radius6),
                  border: Border.all(color: AppColors.fieldBorder, width: AppDimensions.border1),
                  boxShadow: AppShadows.pinLabel,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppDimensions.gap6,
                  children: [
                    const Icon(LucideIcons.circleAlert, size: AppDimensions.iconSize14, color: AppColors.unsaved),
                    Flexible(child: Text(message!, style: AppTextStyle.regular(AppDimensions.fontSize11))),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
