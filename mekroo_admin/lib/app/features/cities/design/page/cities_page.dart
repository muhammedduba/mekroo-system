import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/app_button_variant_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_controller_scope_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_panel_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/features/cities/design/controller/cities_controller.dart';
import 'package:mekroo_admin/app/features/cities/design/controller/cities_event.dart';

import 'views/cities_table_view.dart';
import 'views/new_city_dialog_view.dart';

/// "المدن" screen body (`tab === 'cities'`): one `.panel` with the heading and the table of cities.
///
/// The panel scrolls sideways when the table is wider than it (`overflow:auto`, phones); the heading scrolls
/// with it and keeps the panel width.
@RoutePage()
class CitiesPage extends GetView<CitiesController> implements AutoRouteWrapper {
  const CitiesPage({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return AppControllerScopeLayout<CitiesController>(child: this);
  }

  @override
  Widget build(BuildContext context) {
    final padding = AppPanelLayout.paddingOf(context);

    // `overflow:auto`: the padding scrolls with the table, which is clipped at the border, not at the padding
    return AppPanelLayout(
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth - padding * 2;

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: width,
                    child: _Heading(onAdd: () => _addCity(context)),
                  ),
                  const SizedBox(height: AppDimensions.paddingOrMargin20),
                  CitiesTableView(width: width),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// "إضافة مدينة": the modal, then the workspace adds the city and makes it current.
  Future<void> _addCity(BuildContext context) async {
    final result = await showNewCityDialog(context);
    if (result == null) return;

    controller.on(
      event: CitiesEvent.cityCreated(name: result.name, lat: result.lat, lng: result.lng),
    );
  }
}

/// `.panel-heading`: "المدن" and "إضافة مدينة".
class _Heading extends StatelessWidget {
  final VoidCallback onAdd;

  const _Heading({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Semantics(header: true, child: Text(AppStrings.navCities.tr, style: AppTextStyle.h2)),
        AppButtonLayout(
          label: AppStrings.addCity.tr,
          icon: LucideIcons.plus,
          iconSize: AppDimensions.iconSize18,
          variant: AppButtonVariantEnum.primary,
          onPressed: onAdd,
        ),
      ],
    );
  }
}
