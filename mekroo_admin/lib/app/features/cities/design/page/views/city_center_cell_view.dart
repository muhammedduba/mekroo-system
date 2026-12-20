import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_fr_grid_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_inline_flow_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_number_field_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/features/cities/design/controller/cities_controller.dart';
import 'package:mekroo_admin/app/features/cities/design/controller/cities_event.dart';
import 'package:mekroo_admin/app/features/network/data/models/city_model.dart';

/// "مركز الخريطة": `.two-col` (10px margins) of "خط العرض" and "خط الطول", each value clamped on every change.
class CityCenterCellView extends GetView<CitiesController> {
  final CityModel city;

  const CityCenterCellView({super.key, required this.city});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingOrMargin10),
      child: AppFrGridLayout(
        gap: AppDimensions.gap10,
        children: [
          _CoordinateLabel(
            label: AppStrings.latitude.tr,
            value: city.lat,
            min: AppConstants.latMin,
            max: AppConstants.latMax,
            onChanged: (lat) => controller.on(
              event: CitiesEvent.cityLatChanged(cityId: city.id, lat: lat),
            ),
          ),
          _CoordinateLabel(
            label: AppStrings.longitude.tr,
            value: city.lng,
            min: AppConstants.lngMin,
            max: AppConstants.lngMax,
            onChanged: (lng) => controller.on(
              event: CitiesEvent.cityLngChanged(cityId: city.id, lng: lng),
            ),
          ),
        ],
      ),
    );
  }
}

/// `<label>خط العرض<input type="number" step="0.0001"></label>` in a cell: the text, then the field (11px, at most
/// 180px, 7px above) on the same line when it fits, under the text otherwise.
class _CoordinateLabel extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  const _CoordinateLabel({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppInlineFlowLayout(
      children: [
        // The field is named by the label, so the text is not read twice
        AppInlineFlowItem(
          breakable: true,
          child: ExcludeSemantics(child: Text(label, style: AppTextStyle.label)),
        ),
        AppInlineFlowItem(
          fillCap: AppDimensions.width180,
          defaultWidth: AppDimensions.inputDefaultWidth11,
          child: Padding(
            padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin7),
            child: AppNumberFieldLayout(
              value: value,
              onChanged: onChanged,
              min: min,
              max: max,
              step: AppConstants.latLngStepCity,
              fontSize: AppDimensions.fontSize11,
              semanticsLabel: label,
            ),
          ),
        ),
      ],
    );
  }
}
