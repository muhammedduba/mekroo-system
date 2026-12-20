import 'package:flutter/material.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/enums/app_button_variant_enum.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_shadows.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';

import 'app_pressable_layout.dart';

/// `.button`, `.button.primary`, `.button.small` (combinable), with the `button:disabled` and ≤1200 rules.
class AppButtonLayout extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariantEnum variant;
  final bool isSmall;
  final IconData? icon;
  final double iconSize;
  final bool expanded;
  final Widget? trailing;
  final bool autofocus;

  const AppButtonLayout({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariantEnum.normal,
    this.isSmall = false,
    this.icon,
    this.iconSize = AppDimensions.iconSize17,
    this.expanded = false,
    this.trailing,
    this.autofocus = false,
  });

  @override
  State<AppButtonLayout> createState() => _AppButtonLayoutState();
}

class _AppButtonLayoutState extends State<AppButtonLayout> {
  bool _isHovered = false;

  bool get _isPrimary => widget.variant == AppButtonVariantEnum.primary;

  bool get _isEnabled => widget.onPressed != null;

  Color get _background {
    final hovered = _isHovered && _isEnabled;
    if (_isPrimary) return hovered ? AppColors.buttonPrimaryHover : AppColors.buttonPrimary;
    return hovered ? AppColors.buttonHover : AppColors.white;
  }

  /// `.button` 11px 14px, `.button.small` 7px 9px, `@media(max-width:1200px) .button` 10px.
  EdgeInsets _padding(BuildContext context) {
    if (widget.isSmall) {
      return const EdgeInsets.symmetric(
        vertical: AppDimensions.paddingOrMargin7,
        horizontal: AppDimensions.paddingOrMargin9,
      );
    }
    if (context.isLaptopDown) return const EdgeInsets.all(AppDimensions.paddingOrMargin10);
    return const EdgeInsets.symmetric(
      vertical: AppDimensions.paddingOrMargin11,
      horizontal: AppDimensions.paddingOrMargin14,
    );
  }

  double _fontSize(BuildContext context) =>
      widget.isSmall || context.isLaptopDown ? AppDimensions.fontSize10 : AppDimensions.fontSize11;

  @override
  Widget build(BuildContext context) {
    final foreground = _isPrimary ? AppColors.white : AppColors.text;

    final content = Row(
      mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppDimensions.gap8,
      children: [
        if (widget.icon != null) Icon(widget.icon, size: widget.iconSize, color: foreground),
        Text(
          widget.label,
          maxLines: 1,
          softWrap: false,
          style: AppTextStyle.regular(_fontSize(context)).copyWith(color: foreground),
        ),
        ?widget.trailing,
      ],
    );

    return Opacity(
      opacity: _isEnabled ? AppConstants.opacity01 : AppConstants.opacityDisabled,
      child: AppPressableLayout(
        onTap: widget.onPressed,
        autofocus: widget.autofocus,
        semanticsLabel: widget.label,
        onHover: (value) => setState(() => _isHovered = value),
        child: IconTheme(
          data: IconThemeData(color: foreground),
          // Only the colors animate: a padding change (breakpoint) applies at once
          child: AnimatedContainer(
            duration: context.fade(AppConstants.hoverDuration),
            decoration: BoxDecoration(
              color: _background,
              borderRadius: BorderRadius.circular(AppDimensions.radius8),
              border: Border.all(
                color: _isPrimary ? AppColors.buttonPrimary : AppColors.buttonBorder,
                width: AppDimensions.border1,
              ),
              boxShadow: _isPrimary ? AppShadows.buttonPrimary : null,
            ),
            child: Padding(padding: _padding(context), child: content),
          ),
        ),
      ),
    );
  }
}
