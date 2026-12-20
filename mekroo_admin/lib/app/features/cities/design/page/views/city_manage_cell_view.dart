import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_icon_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_inline_flow_layout.dart';
import 'package:mekroo_admin/app/features/cities/design/controller/cities_controller.dart';
import 'package:mekroo_admin/app/features/cities/design/controller/cities_event.dart';
import 'package:mekroo_admin/app/features/network/data/models/city_model.dart';

/// "إدارة": "عرض المسارات" (`td .button`: 10px margin after it) and the danger "حذف المدينة"; the delete drops
/// under the button when the column is too narrow for both.
class CityManageCellView extends GetView<CitiesController> {
  final CityModel city;

  const CityManageCellView({super.key, required this.city});

  @override
  Widget build(BuildContext context) {
    return AppInlineFlowLayout(
      children: [
        AppInlineFlowItem(
          endMargin: AppDimensions.paddingOrMargin10,
          child: AppButtonLayout(
            label: AppStrings.viewRoutes.tr,
            trailing: const Icon(LucideIcons.chevronLeft, size: AppDimensions.iconSize14),
            onPressed: () => controller.on(event: CitiesEvent.routesViewed(city.id)),
          ),
        ),
        // An icon has no text line: its baseline is the bottom of the icon
        AppInlineFlowItem(
          baseline: AppDimensions.paddingOrMargin5 + AppDimensions.iconSize16,
          child: AppIconButtonLayout(
            icon: LucideIcons.trash2,
            size: AppDimensions.iconSize16,
            tooltip: AppStrings.deleteCity.tr,
            isDanger: true,
            onPressed: () => controller.on(event: CitiesEvent.deletePressed(city.id)),
          ),
        ),
      ],
    );
  }
}
