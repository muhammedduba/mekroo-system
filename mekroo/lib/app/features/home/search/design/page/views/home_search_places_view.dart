import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/animations/app_fade_slide_in.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/enums/state_app_enum.dart';
import 'package:mekroo/app/configs/layouts/app_place_tile_layout.dart';
import 'package:mekroo/app/configs/layouts/app_section_title_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';
import 'package:mekroo/app/features/home/data/models/place_model.dart';
import 'package:mekroo/app/features/home/search/design/controller/home_search_controller.dart';
import 'package:mekroo/app/features/home/search/design/controller/home_search_event.dart';

import 'home_search_quick_actions_view.dart';

/// Recent places, or the search results while something is typed.
class HomeSearchPlacesView extends GetView<HomeSearchController> {
  const HomeSearchPlacesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final current = controller.state.value;
      final showsResults = current.hasQuery;
      final places = showsResults ? current.results : current.recentPlaces;

      return ListView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + AppDimensions.paddingOrMargin16.h,
        ),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          if (current.isDirection) const HomeSearchQuickActionsView(),

          if (!showsResults && places.isNotEmpty) AppSectionTitleLayout(title: AppStrings.recent.tr),

          if (showsResults && current.status == StateAppEnum.empty) const _NoResults(),

          for (var index = 0; index < places.length; index++) ...[
            if (index > 0)
              Divider(
                height: AppDimensions.height01,
                thickness: AppDimensions.thickness01,
                indent: AppDimensions.placeTileDividerIndent.w,
                endIndent: AppDimensions.paddingOrMargin16.w,
                color: AppColors.borderLight,
              ),
            AppFadeSlideIn(
              key: ValueKey('${showsResults}_${places[index].id}'),
              index: index,
              child: _PlaceTile(place: places[index], isResult: showsResults),
            ),
          ],
        ],
      );
    });
  }
}

class _PlaceTile extends GetView<HomeSearchController> {
  final PlaceModel place;
  final bool isResult;

  const _PlaceTile({required this.place, required this.isResult});

  @override
  Widget build(BuildContext context) {
    return AppPlaceTileLayout(
      icon: isResult ? Icons.location_on_outlined : Icons.history_rounded,
      iconColor: AppColors.textSecondaryLight,
      title: place.label,
      subtitle: isResult ? place.address : null,
      onTap: () => controller.on(event: HomeSearchEvent.placeSelected(place)),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppDimensions.paddingOrMargin24.w),
      child: Text(
        AppStrings.noResults.tr,
        textAlign: TextAlign.center,
        style: context.bodyMedium.copyWith(fontSize: AppDimensions.fontSize13.sp),
      ),
    );
  }
}
