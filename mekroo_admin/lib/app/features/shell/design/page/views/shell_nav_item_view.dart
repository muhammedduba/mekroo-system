import 'package:flutter/material.dart';
import 'package:mekroo_admin/app/configs/animations/app_animated_size_fade.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';
import 'package:mekroo_admin/app/configs/layouts/app_pressable_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';

/// `nav button`: icon, label and the `.nav-dot` of the current screen.
///
/// [isActive] gives the `.active` background (also on the edit screen for "المسارات"),
/// [isCurrent] adds the dot. At ≤1000 only the centered icon stays (`font-size:0`). An inactive item
/// takes the button hover background under the pointer (deviation D1 of 009: no hover rule in the original).
class ShellNavItemView extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final bool isCurrent;
  final VoidCallback onPressed;

  const ShellNavItemView({
    super.key,
    required this.icon,
    required this.label,
    required this.isActive,
    required this.isCurrent,
    required this.onPressed,
  });

  @override
  State<ShellNavItemView> createState() => _ShellNavItemViewState();
}

class _ShellNavItemViewState extends State<ShellNavItemView> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final ShellNavItemView(:icon, :label, :isActive, :isCurrent, :onPressed) = widget;
    final isIconOnly = context.isTabletDown;
    final color = isActive ? AppColors.navItemActive : AppColors.navItem;
    final style = (isActive ? AppTextStyle.semiBold : AppTextStyle.regular)(AppDimensions.fontSize12)
        .copyWith(color: color);

    // `margin:4px 0`: the margins between items collapse to 4px; the list adds the first item's top one
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.paddingOrMargin4),
      child: Semantics(
        selected: isActive,
        child: AppPressableLayout(
          onTap: onPressed,
          radius: AppDimensions.radius9,
          semanticsLabel: label,
          onHover: (value) => setState(() => _isHovered = value),
          // Only the colors animate: the padding of a breakpoint applies at once
          child: AnimatedContainer(
            duration: context.fade(AppConstants.hoverDuration),
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.navItemActiveBackground
                  : (_isHovered ? AppColors.buttonHover : AppColors.transparent),
              borderRadius: BorderRadius.circular(AppDimensions.radius9),
            ),
            child: Padding(
              padding: isIconOnly
                  ? const EdgeInsets.all(AppDimensions.paddingOrMargin16)
                  : const EdgeInsets.symmetric(
                      vertical: AppDimensions.paddingOrMargin15,
                      horizontal: AppDimensions.paddingOrMargin13,
                    ),
              child: ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: isIconOnly ? MainAxisAlignment.center : MainAxisAlignment.start,
                  children: [
                    Icon(icon, size: AppDimensions.iconSize20, color: color),
                    if (!isIconOnly) ...[
                      const SizedBox(width: AppDimensions.gap12),
                      // The label wraps when the narrow sidebar is too tight (1001–1200), like the flex item
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(label, style: style),
                        ),
                      ),

                      // `.nav-dot` (margin-right:auto: at the far end), 12px after the label when shown
                      AppAnimatedSizeFade(
                        visible: isCurrent,
                        axis: Axis.horizontal,
                        duration: AppConstants.hoverDuration,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(start: AppDimensions.gap12),
                          child: Container(
                            width: AppDimensions.width6,
                            height: AppDimensions.height6,
                            decoration: const BoxDecoration(color: AppColors.brand, shape: BoxShape.circle),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
