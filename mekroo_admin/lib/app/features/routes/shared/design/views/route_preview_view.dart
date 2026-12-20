import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/extensions/app_color_extension.dart';
import 'package:mekroo_admin/app/configs/layouts/app_icon_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/map/app_map_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_shadows.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/configs/utils/app_geo_util.dart';
import 'package:mekroo_admin/app/configs/utils/show_app_dialog.dart';
import 'package:mekroo_admin/app/features/network/data/models/city_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';

import 'route_map_scene.dart';

/// "معاينة": the route as the phone app shows it, over the backdrop. A click outside the phone, the X or
/// Esc closes it.
Future<void> showRoutePreview(BuildContext context, {required CityModel city, required RouteLineModel route}) {
  return showAppDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (_) => RoutePreviewView(city: city, route: route),
  );
}

/// `.phone`: a 380×800 frame (at most 90% of the window; 85% of it at ≤650) with the read-only map and the
/// route sheet, scrolling inside.
class RoutePreviewView extends StatelessWidget {
  final CityModel city;
  final RouteLineModel route;

  const RoutePreviewView({super.key, required this.city, required this.route});

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final width = math.min(AppDimensions.width380, screen.width - 2 * AppDimensions.paddingOrMargin20);
    // `height:800px; max-height:90vh`, and `height:85vh` at ≤650 (taller than 800 on a tall window)
    final height = context.isMobile
        ? screen.height * AppConstants.phoneMaxHeightFactorMobile
        : math.min(AppDimensions.height800, screen.height * AppConstants.phoneMaxHeightFactor);
    const inner = BorderRadius.all(Radius.circular(AppDimensions.radius40 - AppDimensions.border7));

    return Center(
      child: Material(
        color: AppColors.transparent,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radius40),
            border: Border.all(color: AppColors.phoneFrame, width: AppDimensions.border7),
            boxShadow: AppShadows.phone,
          ),
          child: ClipRRect(
            borderRadius: inner,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _PhoneTopBar(),
                  SizedBox(
                    height: AppDimensions.height330,
                    child: AppMapLayout(
                      scene: routeMapScene(city, route),
                      isPreview: true,
                      minHeight: AppDimensions.height330,
                    ),
                  ),
                  _PhoneSheet(route: route),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `.phone-top`: "9:41" and the close button, left to right.
class _PhoneTopBar extends StatelessWidget {
  const _PhoneTopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.paddingOrMargin15,
        horizontal: AppDimensions.paddingOrMargin22,
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(AppStrings.phoneClock.tr, style: AppTextStyle.bold(AppDimensions.fontSize13)),
            AppIconButtonLayout(
              icon: LucideIcons.x,
              size: AppDimensions.iconSize24,
              tooltip: AppStrings.confirmCancel.tr,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// `.phone-sheet`: the route title, its time and length, the points from the destination down to the
/// origin, and the note.
class _PhoneSheet extends StatelessWidget {
  final RouteLineModel route;

  const _PhoneSheet({required this.route});

  @override
  Widget build(BuildContext context) {
    final color = route.color.hexColor;
    final points = route.nodes.reversed.toList();
    final last = points.length - 1;
    // `.preview-point small` sets no size: the browser's `font-size:smaller` (11px / 1.2)
    final tag = AppTextStyle.regular(AppDimensions.fontSize11 / AppDimensions.fontSmallerRatio)
        .copyWith(color: AppColors.previewRole);

    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingOrMargin25),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radius25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // `h2`: 16px bold in the route color, the code (Arial 14) pushed to the far end
          Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.paddingOrMargin13),
            child: Row(
              children: [
                Icon(LucideIcons.busFront, size: AppDimensions.iconSize24, color: color),
                const SizedBox(width: AppDimensions.gap8),
                Expanded(
                  child: Text(route.name, style: AppTextStyle.bold(AppDimensions.fontSize16).copyWith(color: color)),
                ),
                const SizedBox(width: AppDimensions.gap8),
                Text(
                  route.code,
                  textDirection: TextDirection.ltr,
                  style: AppTextStyle.phoneCode14.copyWith(color: color),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.paddingOrMargin10),
            child: Text(
              AppStrings.previewSummary.trParams({
                'minutes': '${route.minutes}',
                'km': AppGeoUtil.formatKm(route.distanceKm),
              }),
              style: AppTextStyle.paragraph(AppDimensions.fontSize10),
            ),
          ),
          for (var i = 0; i < points.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingOrMargin12),
              child: Row(
                spacing: AppDimensions.gap10,
                children: [
                  Container(
                    width: AppDimensions.width8,
                    height: AppDimensions.height8,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  Expanded(child: Text(points[i].name, style: AppTextStyle.regular(AppDimensions.fontSize11))),
                  // The origin is the last row, the destination the first (a single point is both)
                  if (i == last) Text(AppStrings.previewOrigin.tr, style: tag),
                  if (i == 0) Text(AppStrings.previewDestination.tr, style: tag),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin22),
            child: Text(
              AppStrings.previewNote.tr,
              style: AppTextStyle.regular(AppDimensions.fontSize09).copyWith(color: AppColors.previewNote),
            ),
          ),
        ],
      ),
    );
  }
}
