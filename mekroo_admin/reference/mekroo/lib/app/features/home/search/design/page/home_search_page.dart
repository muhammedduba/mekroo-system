import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/enums/direction_field_enum.dart';
import 'package:mekroo/app/configs/enums/search_mode_enum.dart';
import 'package:mekroo/app/configs/layouts/app_controller_scope_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/features/home/data/models/place_model.dart';
import 'package:mekroo/app/features/home/search/design/controller/home_search_controller.dart';
import 'package:mekroo/app/features/home/search/design/controller/home_search_event.dart';

import 'views/home_search_header_view.dart';
import 'views/home_search_map_picker_view.dart';
import 'views/home_search_places_view.dart';

/// One screen for both searches, the shared parts (recent places, results)
/// stay the same and only the header changes with [mode]:
/// * [SearchModeEnum.place]: a search field, pops the chosen [PlaceModel].
/// * [SearchModeEnum.direction]: origin/destination fields, pops the direction query.
@RoutePage()
class HomeSearchPage extends GetView<HomeSearchController> implements AutoRouteWrapper {
  const HomeSearchPage({
    super.key,
    required this.mode,
    this.query,
    this.origin,
    this.destination,
    this.focusField,
  });

  final SearchModeEnum mode;

  /// Place mode: text already in the map search bar.
  final String? query;

  /// Direction mode: places already known and the field to edit first.
  final PlaceModel? origin;
  final PlaceModel? destination;
  final DirectionFieldEnum? focusField;

  @override
  Widget wrappedRoute(BuildContext context) {
    return AppControllerScopeLayout<HomeSearchController>(
      onInit: (controller) => controller.on(
        event: HomeSearchEvent.started(
          mode: mode,
          query: query,
          origin: origin,
          destination: destination,
          focusField: focusField,
        ),
      ),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isPickingOnMap = controller.state.value.isPickingOnMap;

      return PopScope(
        canPop: !isPickingOnMap,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) controller.on(event: HomeSearchEvent.backPressed());
        },
        child: Scaffold(
          backgroundColor: AppColors.backgroundLight,
          body: Stack(
            fit: StackFit.expand,
            children: [
              // Fields, quick actions, recent places & results
              const SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    HomeSearchHeaderView(),
                    Expanded(child: HomeSearchPlacesView()),
                  ],
                ),
              ),

              // "Choose on map" picker, over the lists
              AnimatedSwitcher(
                duration: const Duration(milliseconds: AppConstants.duration300),
                child: isPickingOnMap ? const HomeSearchMapPickerView() : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    });
  }
}
