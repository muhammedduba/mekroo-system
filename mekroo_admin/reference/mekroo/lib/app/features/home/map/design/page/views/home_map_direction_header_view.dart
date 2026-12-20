import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/enums/direction_field_enum.dart';
import 'package:mekroo/app/configs/layouts/app_direction_fields_layout.dart';
import 'package:mekroo/app/configs/layouts/app_search_field_layout.dart';
import 'package:mekroo/app/configs/layouts/map/app_map_top_fade_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/features/home/data/models/direction_query_model.dart';
import 'package:mekroo/app/features/home/map/design/controller/home_map_controller.dart';
import 'package:mekroo/app/features/home/map/design/controller/home_map_event.dart';

/// Top of the map while showing a route: tapping a field edits it, the sheet
/// close button leaves the directions.
///
/// Gets the [query] from the page so it keeps showing it while fading out.
class HomeMapDirectionHeaderView extends GetView<HomeMapController> {
  final DirectionQueryModel query;

  const HomeMapDirectionHeaderView({super.key, required this.query});

  @override
  Widget build(BuildContext context) {
    return AppMapTopFadeLayout(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppDimensions.paddingOrMargin16.w,
          AppDimensions.paddingOrMargin8.h,
          AppDimensions.paddingOrMargin16.w,
          AppDimensions.zero,
        ),
        child: AppDirectionFieldsLayout(
          onSwap: () => controller.on(event: HomeMapEvent.directionsSwapPressed()),
          originField: AppSearchFieldLayout(
            hint: AppStrings.startPoint.tr,
            text: query.origin.label,
            textColor: query.origin.isCurrentLocation ? AppColors.fieldFocus : null,
            onTap: () => controller.on(event: HomeMapEvent.directionsEditPressed(DirectionFieldEnum.origin)),
          ),
          destinationField: AppSearchFieldLayout(
            hint: AppStrings.toPlace.tr,
            text: query.destination.label,
            onTap: () => controller.on(event: HomeMapEvent.directionsEditPressed(DirectionFieldEnum.destination)),
          ),
        ),
      ),
    );
  }
}
