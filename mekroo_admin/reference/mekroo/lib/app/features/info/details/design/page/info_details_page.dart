import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/layouts/app_controller_scope_layout.dart';
import 'package:mekroo/app/configs/layouts/app_sheet_header_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/features/info/details/design/controller/info_details_controller.dart';
import 'package:mekroo/app/features/info/details/design/controller/info_details_event.dart';

import 'views/info_details_about_view.dart';
import 'views/info_details_actions_view.dart';

/// "Details" sheet over the map: about the project, then its actions.
@RoutePage()
class InfoDetailsPage extends GetView<InfoDetailsController> implements AutoRouteWrapper {
  const InfoDetailsPage({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return AppControllerScopeLayout<InfoDetailsController>(child: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceLight,
      body: Column(
        children: [
          AppSheetHeaderLayout(
            title: AppStrings.details.tr,
            onClose: () => controller.on(event: InfoDetailsEvent.closePressed()),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                AppDimensions.paddingOrMargin16.w,
                AppDimensions.paddingOrMargin24.h,
                AppDimensions.paddingOrMargin16.w,
                MediaQuery.paddingOf(context).bottom + AppDimensions.paddingOrMargin24.h,
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Flag, emblem, about text and version
                  InfoDetailsAboutView(),

                  // Suggestion, offline maps, rate, share
                  InfoDetailsActionsView(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
