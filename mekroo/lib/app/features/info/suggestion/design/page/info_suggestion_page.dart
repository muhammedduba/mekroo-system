import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/layouts/app_controller_scope_layout.dart';
import 'package:mekroo/app/configs/layouts/app_sheet_header_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/features/info/suggestion/design/controller/info_suggestion_controller.dart';
import 'package:mekroo/app/features/info/suggestion/design/controller/info_suggestion_event.dart';

import 'views/info_suggestion_form_view.dart';
import 'views/info_suggestion_send_view.dart';

/// "Send a suggestion" sheet, stacked over the details sheet.
@RoutePage()
class InfoSuggestionPage extends GetView<InfoSuggestionController> implements AutoRouteWrapper {
  const InfoSuggestionPage({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return AppControllerScopeLayout<InfoSuggestionController>(child: this);
  }

  @override
  Widget build(BuildContext context) {
    final bottomSpace = AppDimensions.sendButtonSize + AppDimensions.paddingOrMargin40;

    return Scaffold(
      backgroundColor: AppColors.surfaceLight,
      body: Stack(
        children: [
          Column(
            children: [
              AppSheetHeaderLayout(
                title: AppStrings.sendSuggestion.tr,
                onBack: () => controller.on(event: InfoSuggestionEvent.backPressed()),
                onClose: () => controller.on(event: InfoSuggestionEvent.closePressed()),
              ),
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(
                    AppDimensions.paddingOrMargin16.w,
                    AppDimensions.paddingOrMargin16.h,
                    AppDimensions.paddingOrMargin16.w,
                    MediaQuery.paddingOf(context).bottom + bottomSpace.h,
                  ),
                  // Note and the four fields
                  child: const InfoSuggestionFormView(),
                ),
              ),
            ],
          ),

          // Floating send button
          const InfoSuggestionSendView(),
        ],
      ),
    );
  }
}
