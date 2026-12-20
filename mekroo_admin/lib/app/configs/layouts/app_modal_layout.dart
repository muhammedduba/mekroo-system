import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_shadows.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';

import 'app_icon_button_layout.dart';

/// `<form className="modal">` inside `.overlay`: a 440px white card (30px padding, 22px at ≤650, 18px
/// radius) with the `.panel-heading` ([title] and the X) and the [children], 20px apart (the collapsed
/// `.modal>label` and `.modal>.button` margins).
///
/// Shown with `showAppDialog`; the X and Esc close it ([onClose]), a click on the backdrop does not.
class AppModalLayout extends StatelessWidget {
  final String title;
  final VoidCallback onClose;
  final List<Widget> children;

  const AppModalLayout({super.key, required this.title, required this.onClose, required this.children});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        // `.overlay` padding
        padding: const EdgeInsets.all(AppDimensions.paddingOrMargin20),
        child: Material(
          color: AppColors.transparent,
          child: Semantics(
            scopesRoute: true,
            namesRoute: true,
            explicitChildNodes: true,
            label: title,
            child: Container(
              width: AppDimensions.width440,
              padding: EdgeInsets.all(
                context.isMobile ? AppDimensions.paddingOrMargin22 : AppDimensions.paddingOrMargin30,
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppDimensions.radius18),
                boxShadow: AppShadows.modal,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppDimensions.gap20,
                children: [
                  // `.panel-heading`
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(header: true, child: Text(title, style: AppTextStyle.h2)),
                      ),
                      AppIconButtonLayout(
                        icon: LucideIcons.x,
                        size: AppDimensions.iconSize24,
                        tooltip: AppStrings.confirmCancel.tr,
                        onPressed: onClose,
                      ),
                    ],
                  ),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
