import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/animations/app_fade_through.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/route_status_enum.dart';
import 'package:mekroo_admin/app/configs/extensions/app_color_extension.dart';
import 'package:mekroo_admin/app/configs/layouts/app_color_field_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_empty_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_icon_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_number_field_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_select_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_text_field_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';
import 'package:mekroo_admin/app/features/routes/edit/design/controller/route_edit_controller.dart';
import 'package:mekroo_admin/app/features/routes/edit/design/controller/route_edit_event.dart';

import 'route_points_view.dart';

/// The `.details` content of the editor: "تفاصيل المسار" with the delete button, the route fields, then
/// the points; the map-pin empty state without a route.
class RouteDetailsFormView extends GetView<RouteEditController> {
  const RouteDetailsFormView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final state = controller.state.value;
      final route = state.route;

      return AppFadeThrough(
        switchKey: route?.id ?? AppConstants.emptyText,
        child: route == null
            ? AppEmptyLayout(text: AppStrings.selectRouteEmpty.tr, icon: LucideIcons.mapPin)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Heading(onDelete: () => controller.on(event: RouteEditEvent.deletePressed())),
                  _Fields(route: route),
                  RoutePointsView(route: route, isAdding: state.isAdding),
                ],
              ),
      );
    });
  }
}

/// `.details-heading`: the title and the danger "حذف المسار".
class _Heading extends StatelessWidget {
  final VoidCallback onDelete;

  const _Heading({required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingOrMargin18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(AppStrings.detailsTitle.tr, style: AppTextStyle.bold(AppDimensions.fontSize12)),
          AppIconButtonLayout(
            icon: LucideIcons.trash2,
            tooltip: AppStrings.deleteRoute.tr,
            isDanger: true,
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

/// The name, then the two `.two-col` rows: code and colour, status and speed.
///
/// Margins as they resolve: the name label keeps 14px under it (10px above it at ≤650); the rows' 10px
/// margins collapse into it and into each other, and the last one into the points heading.
class _Fields extends GetView<RouteEditController> {
  final RouteLineModel route;

  const _Fields({required this.route});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(
            top: context.isMobile ? AppDimensions.paddingOrMargin10 : AppDimensions.paddingOrMargin0,
            bottom: AppDimensions.paddingOrMargin14,
          ),
          child: AppTextFieldLayout(
            label: AppStrings.routeName.tr,
            value: route.name,
            dense: true,
            onChanged: (name) => controller.on(event: RouteEditEvent.nameChanged(name)),
          ),
        ),
        _TwoColumns(
          start: AppTextFieldLayout(
            label: AppStrings.routeCode.tr,
            value: route.code,
            dense: true,
            textDirection: TextDirection.ltr,
            onChanged: (code) => controller.on(event: RouteEditEvent.codeChanged(code)),
          ),
          end: AppColorFieldLayout(
            label: AppStrings.routeColor.tr,
            color: route.color.hexColor,
            onPick: (rect) => controller.on(event: RouteEditEvent.colorPickRequested(rect)),
          ),
        ),
        const SizedBox(height: AppDimensions.gap10),
        _TwoColumns(
          start: AppSelectLayout<RouteStatusEnum>(
            label: AppStrings.routeStatus.tr,
            value: route.status,
            dense: true,
            items: [
              AppSelectItem(value: RouteStatusEnum.draft, label: AppStrings.statusDraft.tr),
              AppSelectItem(value: RouteStatusEnum.active, label: AppStrings.statusActive.tr),
            ],
            onChanged: (status) => controller.on(event: RouteEditEvent.statusChanged(status)),
          ),
          end: AppNumberFieldLayout(
            label: AppStrings.routeSpeed.tr,
            value: route.speed,
            min: AppConstants.speedMin,
            max: AppConstants.speedMax,
            dense: true,
            onChanged: (speed) => controller.on(event: RouteEditEvent.speedChanged(speed)),
          ),
        ),
      ],
    );
  }
}

/// `.two-col`: two equal columns, 10px apart.
class _TwoColumns extends StatelessWidget {
  final Widget start;
  final Widget end;

  const _TwoColumns({required this.start, required this.end});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppDimensions.gap10,
      children: [
        Expanded(child: start),
        Expanded(child: end),
      ],
    );
  }
}
