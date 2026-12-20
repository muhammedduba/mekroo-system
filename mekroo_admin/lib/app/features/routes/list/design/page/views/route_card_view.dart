import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/animations/app_hover_spotlight.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/extensions/app_color_extension.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';
import 'package:mekroo_admin/app/configs/layouts/app_pressable_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';
import 'package:mekroo_admin/app/features/routes/shared/design/views/route_bus_view.dart';

/// `.route-card`: the bus, the name, "{n} نقاط • {m} دقيقة تقريبًا", the code and the status.
///
/// Its background and border animate into `.selected`; unselected cards take the button hover color
/// (deviation D5). At ≤1200 only the bus column stays and the code drops to the bottom corner.
class RouteCardView extends StatefulWidget {
  final RouteLineModel route;
  final bool isSelected;
  final VoidCallback onPressed;

  const RouteCardView({super.key, required this.route, required this.isSelected, required this.onPressed});

  @override
  State<RouteCardView> createState() => _RouteCardViewState();
}

class _RouteCardViewState extends State<RouteCardView> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final route = widget.route;
    final color = route.color.hexColor;
    final isLaptopDown = context.isLaptopDown;
    final isSelected = widget.isSelected;

    final Color background;
    if (isSelected) {
      background = AppColors.routeCardSelectedBackground;
    } else {
      background = _isHovered ? AppColors.buttonHover : AppColors.white;
    }

    final code = Text(
      route.code,
      textDirection: TextDirection.ltr,
      style: AppTextStyle.code600_10.copyWith(color: color),
    );
    final texts = _Texts(route: route);

    return AppPressableLayout(
      onTap: widget.onPressed,
      onHover: (value) => setState(() => _isHovered = value),
      // Inside the button node, so the button itself reads as selected
      child: Semantics(
        selected: isSelected,
        // A light in the route color follows the pointer over the card
        child: AppHoverSpotlight(
          borderRadius: BorderRadius.circular(AppDimensions.radius8),
          color: color,
          tilts: false,
          child: AnimatedContainer(
            duration: context.fade(AppConstants.hoverDuration),
            // `padding:14px 8px 30px`: the bottom room holds the status (and the code at ≤1200)
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.paddingOrMargin8,
              AppDimensions.paddingOrMargin14,
              AppDimensions.paddingOrMargin8,
              AppDimensions.paddingOrMargin30,
            ),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(AppDimensions.radius8),
              border: Border.all(
                color: isSelected ? AppColors.routeCardSelectedBorder : AppColors.transparent,
                width: AppDimensions.border1,
              ),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // `grid-template-columns:33px 1fr auto` (26px 1fr at ≤1200, where the 32px bus overflows its column)
                Row(
                  spacing: isLaptopDown ? AppDimensions.gap6 : AppDimensions.gap8,
                  children: [
                    SizedBox(
                      width: isLaptopDown ? AppDimensions.width26 : AppDimensions.width33,
                      child: OverflowBox(
                        fit: OverflowBoxFit.deferToChild,
                        minWidth: AppDimensions.width32,
                        maxWidth: AppDimensions.width32,
                        alignment: AlignmentDirectional.centerStart,
                        child: RouteBusView(color: color, iconSize: AppDimensions.iconSize22),
                      ),
                    ),
                    Expanded(child: texts),
                    if (!isLaptopDown) code,
                  ],
                ),
                // The code before the status, as in the DOM (the order they are read in)
                if (isLaptopDown)
                  Positioned(
                    bottom: -AppDimensions.paddingOrMargin30 + AppDimensions.position8,
                    left: AppDimensions.position8 - AppDimensions.paddingOrMargin8,
                    child: code,
                  ),
                // `.status`: bottom 8, left 12 (right 10 at ≤1200), inside the 30px bottom padding
                Positioned(
                  bottom: -AppDimensions.paddingOrMargin30 + AppDimensions.position8,
                  left: isLaptopDown ? null : AppDimensions.position12 - AppDimensions.paddingOrMargin8,
                  right: isLaptopDown ? AppDimensions.position10 - AppDimensions.paddingOrMargin8 : null,
                  child: _Status(isActive: route.status.isActive),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The name (`b`) and the meta line (`small`).
class _Texts extends StatelessWidget {
  final RouteLineModel route;

  const _Texts({required this.route});

  @override
  Widget build(BuildContext context) {
    final meta = AppTextStyle.regular(AppDimensions.fontSize08).copyWith(color: AppColors.routeCardMeta);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // `<b>` inline in the 13px `div`: its line keeps the div's strut
        Text(
          route.name,
          style: AppTextStyle.medium(context.isWide ? AppDimensions.fontSize12 : AppDimensions.fontSize10),
          strutStyle: AppTextStyle.bodyStrut,
        ),
        Padding(
          padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin8),
          // `white-space:nowrap`: one line, clipped by the card
          child: ClipRect(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppDimensions.gap5,
              children: [
                Text(
                  AppStrings.pointsCount.trParams({'count': '${route.pointsCount}'}),
                  maxLines: 1,
                  softWrap: false,
                  style: meta,
                ),
                Container(
                  width: AppDimensions.width2,
                  height: AppDimensions.height2,
                  decoration: const BoxDecoration(color: AppColors.routeCardMetaDot, shape: BoxShape.circle),
                ),
                Flexible(
                  child: Text(
                    AppStrings.minutesApprox.trParams({'minutes': '${route.minutes}'}),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.clip,
                    style: meta,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// `.status`: a 4px dot, then "نشط" (green) or "مسودة" (sand), 8px.
class _Status extends StatelessWidget {
  final bool isActive;

  const _Status({required this.isActive});

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.statusActive : AppColors.statusDraft;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppDimensions.gap4,
      children: [
        Container(
          width: AppDimensions.width4,
          height: AppDimensions.height4,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        Text(
          (isActive ? AppStrings.statusActive : AppStrings.statusDraft).tr,
          style: AppTextStyle.regular(AppDimensions.fontSize08).copyWith(color: color),
        ),
      ],
    );
  }
}
