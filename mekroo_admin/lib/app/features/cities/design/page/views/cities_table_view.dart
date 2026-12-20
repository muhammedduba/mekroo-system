import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_auto_table_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_inline_flow_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_text_field_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/features/cities/design/controller/cities_controller.dart';
import 'package:mekroo_admin/app/features/cities/design/controller/cities_event.dart';
import 'package:mekroo_admin/app/features/network/data/models/city_model.dart';

import 'city_center_cell_view.dart';
import 'city_manage_cell_view.dart';

/// The cities `<table>`: "المدينة" / "عدد المسارات" / "مركز الخريطة" / "إدارة", one row per city.
class CitiesTableView extends GetView<CitiesController> {
  /// The panel content width (the table's `width:100%`).
  final double width;

  const CitiesTableView({super.key, required this.width});

  @override
  Widget build(BuildContext context) {
    final headerStyle = AppTextStyle.bold(AppDimensions.fontSize10).copyWith(color: AppColors.tableHeader);

    return Obx(() {
      final state = controller.state.value;

      return AppAutoTableLayout(
        width: width,
        header: [
          for (final key in const [
            AppStrings.columnCity,
            AppStrings.columnRoutes,
            AppStrings.columnCenter,
            AppStrings.columnManage,
          ])
            Text(key.tr, style: headerStyle),
        ],
        rows: [
          for (final city in state.cities)
            AppTableRow(
              key: ValueKey(city.id),
              cells: [
                _NameCell(city: city),
                Text('${state.routeCountOf(city.id)}', style: AppTextStyle.body),
                CityCenterCellView(city: city),
                CityManageCellView(city: city),
              ],
            ),
        ],
      );
    });
  }
}

/// `<td><input aria-label="اسم المدينة"></td>`: the name as typed, at most 180px wide.
class _NameCell extends GetView<CitiesController> {
  final CityModel city;

  const _NameCell({required this.city});

  @override
  Widget build(BuildContext context) {
    return AppInlineFlowLayout(
      children: [
        AppInlineFlowItem(
          fillCap: AppDimensions.width180,
          defaultWidth: AppDimensions.inputDefaultWidth13,
          child: AppTextFieldLayout(
            value: city.name,
            semanticsLabel: AppStrings.cityName.tr,
            onChanged: (name) => controller.on(
              event: CitiesEvent.cityRenamed(cityId: city.id, name: name),
            ),
          ),
        ),
      ],
    );
  }
}
