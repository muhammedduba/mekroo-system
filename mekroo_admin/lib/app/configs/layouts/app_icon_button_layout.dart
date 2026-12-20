import 'package:flutter/material.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

import 'app_pressable_layout.dart';

/// `.icon-button` (transparent, 5px padding, #8f9c94) with the `title` tooltip; [isDanger] adds `.danger:hover` (#c25555).
///
/// Also the bare `.point-meta button` (3px padding, #84998a). [onPressed] null is `button:disabled`
/// (40% opacity, not-allowed cursor).
class AppIconButtonLayout extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;
  final double size;
  final bool isDanger;
  final Color color;
  final double padding;

  /// Hover color of a non-danger button: none in the original, the text color here (deviation D1 of 009).
  final Color hoverColor;

  const AppIconButtonLayout({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.size = AppDimensions.iconSize16,
    this.isDanger = false,
    this.color = AppColors.iconButton,
    this.padding = AppDimensions.paddingOrMargin5,
    this.hoverColor = AppColors.text,
  });

  @override
  State<AppIconButtonLayout> createState() => _AppIconButtonLayoutState();
}

class _AppIconButtonLayoutState extends State<AppIconButtonLayout> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final hoverColor = widget.isDanger ? AppColors.danger : widget.hoverColor;
    final color = _isHovered && widget.onPressed != null ? hoverColor : widget.color;

    return Tooltip(
      message: widget.tooltip,
      child: AppPressableLayout(
        onTap: widget.onPressed,
        semanticsLabel: widget.tooltip,
        radius: AppDimensions.radius4,
        onHover: (value) => setState(() => _isHovered = value),
        child: AnimatedOpacity(
          opacity: widget.onPressed == null ? AppConstants.opacityDisabled : AppConstants.opacity01,
          duration: context.fade(AppConstants.hoverDuration),
          child: Padding(
            padding: EdgeInsets.all(widget.padding),
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: color),
              duration: context.fade(AppConstants.hoverDuration),
              builder: (context, value, _) => Icon(widget.icon, size: widget.size, color: value),
            ),
          ),
        ),
      ),
    );
  }
}
