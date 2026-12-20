import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/constant/app_urls.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';
import 'package:mekroo_admin/app/configs/layouts/app_live_dot_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_link_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_pressable_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_shadows.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';

/// `.map-label`: "● {city} / خريطة المسار", top right.
class AppMapLabelLayout extends StatelessWidget {
  final String cityName;

  const AppMapLabelLayout({super.key, required this.cityName});

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyle.regular(AppDimensions.fontSize10);

    return Positioned(
      top: AppDimensions.position18,
      right: AppDimensions.position17,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.paddingOrMargin10,
          horizontal: AppDimensions.paddingOrMargin13,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppDimensions.radius7),
          border: Border.all(color: AppColors.mapLabelBorder, width: AppDimensions.border1),
          boxShadow: AppShadows.mapLabel,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppDimensions.gap8,
          children: [
            const AppLiveDotLayout(),
            Text(cityName, style: style),
            Text(AppStrings.mapLabelSeparator.tr, style: style.copyWith(color: AppColors.mapLabelMuted)),
            Text(AppStrings.mapTitle.tr, style: style),
          ],
        ),
      ),
    );
  }
}

/// `.map-note`: what the pointer does in the current mode, bottom center. It never catches the pointer.
class AppMapNoteLayout extends StatelessWidget {
  final String text;

  const AppMapNoteLayout({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: AppDimensions.position0,
      right: AppDimensions.position0,
      bottom: AppDimensions.position30,
      child: IgnorePointer(
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.paddingOrMargin10,
              horizontal: AppDimensions.paddingOrMargin13,
            ),
            decoration: BoxDecoration(
              color: AppColors.mapNoteBackground,
              borderRadius: BorderRadius.circular(AppDimensions.radius6),
              boxShadow: AppShadows.mapNote,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppDimensions.gap8,
              children: [
                const Icon(LucideIcons.mousePointer2, size: AppDimensions.iconSize15, color: AppColors.text),
                // The text changes with the mode: it fades instead of jumping
                AnimatedSwitcher(
                  duration: context.fade(AppConstants.hoverDuration),
                  child: Text(
                    text,
                    key: ValueKey(text),
                    maxLines: 1,
                    softWrap: false,
                    style: AppTextStyle.regular(AppDimensions.fontSize09),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// `.map-error`: some tiles failed to load.
class AppMapErrorLayout extends StatelessWidget {
  const AppMapErrorLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: AppDimensions.position70,
      left: AppDimensions.position15,
      right: AppDimensions.position15,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingOrMargin10),
        color: AppColors.mapErrorBackground,
        child: Text(
          AppStrings.mapTilesError.tr,
          textAlign: TextAlign.center,
          style: AppTextStyle.regular(AppDimensions.fontSize10),
        ),
      ),
    );
  }
}

/// `.attribution`: "© OpenStreetMap contributors", a link in the bottom-right corner.
class AppMapAttributionLayout extends StatelessWidget {
  final VoidCallback onPressed;

  const AppMapAttributionLayout({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: AppDimensions.position0,
      bottom: AppDimensions.position0,
      // Hover underlines the text (deviation D1 of 009)
      child: AppLinkLayout(
        onPressed: onPressed,
        effect: AppPressEffect.none,
        radius: AppDimensions.radius3,
        semanticsLabel: AppStrings.attribution.tr,
        url: Uri.parse(AppUrls.mapAttribution),
        builder: (context, isHovered) => Container(
          padding: const EdgeInsets.all(AppDimensions.paddingOrMargin3),
          color: AppColors.attributionBackground,
          // `.map {direction:ltr}`: "©" stays in front
          child: Text(
            AppStrings.attribution.tr,
            textDirection: TextDirection.ltr,
            style: AppTextStyle.attribution9.copyWith(
              decoration: isHovered ? TextDecoration.underline : TextDecoration.none,
              decorationColor: AppTextStyle.attribution9.color,
            ),
          ),
        ),
      ),
    );
  }
}

/// `.map-tools`: zoom in, zoom out and center the city, top left.
class AppMapToolsLayout extends StatelessWidget {
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onCenter;

  const AppMapToolsLayout({super.key, required this.onZoomIn, required this.onZoomOut, required this.onCenter});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: AppDimensions.position16,
      top: AppDimensions.position18,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppDimensions.radius7),
          boxShadow: AppShadows.mapTools,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppDimensions.radius7),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MapToolButton(icon: LucideIcons.plus, title: AppStrings.zoomIn.tr, onPressed: onZoomIn),
              _MapToolButton(icon: LucideIcons.minus, title: AppStrings.zoomOut.tr, onPressed: onZoomOut),
              _MapToolButton(icon: LucideIcons.locateFixed, title: AppStrings.centerCity.tr, onPressed: onCenter),
            ],
          ),
        ),
      ),
    );
  }
}

/// `.map-tools button`: 36×37, white, a thin line under it (deviation D2: hover color and focus ring).
class _MapToolButton extends StatefulWidget {
  final IconData icon;
  final String title;
  final VoidCallback onPressed;

  const _MapToolButton({required this.icon, required this.title, required this.onPressed});

  @override
  State<_MapToolButton> createState() => _MapToolButtonState();
}

class _MapToolButtonState extends State<_MapToolButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.title,
      waitDuration: const Duration(milliseconds: AppConstants.tooltipWaitDuration),
      child: AppPressableLayout(
        onTap: widget.onPressed,
        effect: AppPressEffect.none,
        radius: AppDimensions.radius3,
        semanticsLabel: widget.title,
        onHover: (value) => setState(() => _isHovered = value),
        child: AnimatedContainer(
          duration: context.fade(AppConstants.hoverDuration),
          width: AppDimensions.width36,
          height: AppDimensions.height37,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _isHovered ? AppColors.buttonHover : AppColors.white,
            border: const Border(
              bottom: BorderSide(color: AppColors.mapToolDivider, width: AppDimensions.border1),
            ),
          ),
          child: Icon(widget.icon, size: AppDimensions.iconSize19, color: AppColors.text),
        ),
      ),
    );
  }
}
