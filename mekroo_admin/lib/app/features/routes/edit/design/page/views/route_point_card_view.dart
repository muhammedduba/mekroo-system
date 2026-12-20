import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/app_field_style_enum.dart';
import 'package:mekroo_admin/app/configs/extensions/app_color_extension.dart';
import 'package:mekroo_admin/app/configs/layouts/app_disclosure_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_icon_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_number_field_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_text_field_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_point_model.dart';
import 'package:mekroo_admin/app/features/routes/edit/design/controller/route_edit_controller.dart';
import 'package:mekroo_admin/app/features/routes/edit/design/controller/route_edit_event.dart';

/// `.point`: the point at travel [index] of [route]: its number, name and delete button, its role and
/// arrows, and the "الإحداثيات ومدة التوقف" disclosure.
class RoutePointCardView extends GetView<RouteEditController> {
  final RouteLineModel route;
  final int index;

  const RoutePointCardView({super.key, required this.route, required this.index});

  RoutePointModel get _point => route.nodes[index];

  bool get _isLast => index == route.nodes.length - 1;

  /// `i === 0 ? 'نقطة الانطلاق' : i === nodes.length - 1 ? 'نقطة الوصول' : 'نقطة مرور'`
  String get _role {
    if (index == 0) return AppStrings.roleOrigin.tr;
    if (_isLast) return AppStrings.roleDestination.tr;
    return AppStrings.roleStop.tr;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingOrMargin8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimensions.radius8),
        border: Border.all(color: AppColors.detailsBorder, width: AppDimensions.border1),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_top(), _meta(), _coordinates()]),
    );
  }

  /// `.point-top`: the `.point-index` ring, the bare name field and "حذف النقطة".
  Widget _top() {
    final point = _point;

    return Row(
      spacing: AppDimensions.gap7,
      children: [
        Container(
          width: AppDimensions.width20,
          height: AppDimensions.height20,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.pointIndexBorder, width: AppDimensions.border1),
          ),
          child: Text('${index + 1}', style: AppTextStyle.index11.copyWith(color: route.color.hexColor)),
        ),
        Expanded(
          child: AppTextFieldLayout(
            value: point.name,
            style: AppTextFieldStyleEnum.bare,
            dense: true,
            padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingOrMargin4),
            semanticsLabel: AppStrings.pointName.tr,
            onChanged: (name) => controller.on(
              event: RouteEditEvent.pointRenamed(pointId: point.id, name: name),
            ),
          ),
        ),
        AppIconButtonLayout(
          icon: LucideIcons.x,
          size: AppDimensions.iconSize14,
          tooltip: AppStrings.deletePoint.tr,
          onPressed: () => controller.on(event: RouteEditEvent.pointDeleted(point.id)),
        ),
      ],
    );
  }

  /// `.point-meta`: the role at the start, then "تحريك لأعلى" (+1, not on the last) and "تحريك لأسفل"
  /// (−1, not on the first).
  Widget _meta() {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: AppDimensions.paddingOrMargin27),
      // The arrows are inline buttons: their 13px line box makes the row 22px tall
      child: SizedBox(
        height: AppDimensions.height22,
        child: Row(
          spacing: AppDimensions.gap3,
          children: [
            Expanded(
              child: Text(
                _role,
                style: AppTextStyle.regular(AppDimensions.fontSize08).copyWith(color: AppColors.pointRole),
              ),
            ),
            _Arrow(
              icon: LucideIcons.arrowUp,
              tooltip: AppStrings.moveUp.tr,
              onPressed: _isLast ? null : () => _reorder(1),
            ),
            _Arrow(
              icon: LucideIcons.arrowDown,
              tooltip: AppStrings.moveDown.tr,
              onPressed: index == 0 ? null : () => _reorder(-1),
            ),
          ],
        ),
      ),
    );
  }

  /// `<details>`: latitude and longitude side by side, then the stop.
  Widget _coordinates() {
    final point = _point;
    final summaryStyle = AppTextStyle.regular(AppDimensions.fontSize08).copyWith(color: AppColors.pointDetails);

    return Padding(
      // `.point details {padding:8px 2px 0}`
      padding: const EdgeInsets.only(
        top: AppDimensions.paddingOrMargin8,
        left: AppDimensions.paddingOrMargin2,
        right: AppDimensions.paddingOrMargin2,
      ),
      child: AppDisclosureLayout(
        summary: AppStrings.coordinatesAndStop.tr,
        summaryStyle: summaryStyle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // `.two-col {margin:10px 0}`
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingOrMargin10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppDimensions.gap10,
                children: [
                  Expanded(
                    child: AppNumberFieldLayout(
                      label: AppStrings.latitude.tr,
                      value: point.lat,
                      min: AppConstants.latMin,
                      max: AppConstants.latMax,
                      step: AppConstants.latLngStepPoint,
                      dense: true,
                      onChanged: (lat) => controller.on(
                        event: RouteEditEvent.pointLatChanged(pointId: point.id, lat: lat),
                      ),
                    ),
                  ),
                  Expanded(
                    child: AppNumberFieldLayout(
                      label: AppStrings.longitude.tr,
                      value: point.lng,
                      min: AppConstants.lngMin,
                      max: AppConstants.lngMax,
                      step: AppConstants.latLngStepPoint,
                      dense: true,
                      onChanged: (lng) => controller.on(
                        event: RouteEditEvent.pointLngChanged(pointId: point.id, lng: lng),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AppNumberFieldLayout(
              label: AppStrings.stopMinutes.tr,
              value: point.stop,
              min: AppConstants.stopMin,
              max: AppConstants.stopMax,
              step: AppConstants.stopStep,
              dense: true,
              onChanged: (stop) => controller.on(
                event: RouteEditEvent.pointStopChanged(pointId: point.id, stop: stop),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _reorder(int step) => controller.on(
    event: RouteEditEvent.pointReordered(index: index, step: step),
  );
}

/// `.point-meta button`: bare, 3px padding, #84998a; disabled at the ends.
class _Arrow extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const _Arrow({required this.icon, required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return AppIconButtonLayout(
      icon: icon,
      size: AppDimensions.iconSize13,
      tooltip: tooltip,
      color: AppColors.pointArrow,
      padding: AppDimensions.paddingOrMargin3,
      onPressed: onPressed,
    );
  }
}
