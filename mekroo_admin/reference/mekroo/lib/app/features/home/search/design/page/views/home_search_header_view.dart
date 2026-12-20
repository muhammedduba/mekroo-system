import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/enums/direction_field_enum.dart';
import 'package:mekroo/app/configs/layouts/app_circle_button_layout.dart';
import 'package:mekroo/app/configs/layouts/app_direction_fields_layout.dart';
import 'package:mekroo/app/configs/layouts/app_search_field_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/features/home/search/design/controller/home_search_controller.dart';
import 'package:mekroo/app/features/home/search/design/controller/home_search_event.dart';

/// Top of the search screen: one search field, or the origin/destination pair.
class HomeSearchHeaderView extends GetView<HomeSearchController> {
  const HomeSearchHeaderView({super.key});

  @override
  Widget build(BuildContext context) {
    // The mode is fixed for the lifetime of the page.
    final isDirection = controller.state.value.isDirection;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppDimensions.paddingOrMargin16.w,
        AppDimensions.paddingOrMargin12.h,
        AppDimensions.paddingOrMargin16.w,
        AppDimensions.paddingOrMargin16.h,
      ),
      child: isDirection ? const _DirectionFields() : const _SearchField(),
    );
  }
}

class _SearchField extends GetView<HomeSearchController> {
  const _SearchField();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppCircleButtonLayout(
          icon: Icons.arrow_back_rounded,
          onTap: () => controller.on(event: HomeSearchEvent.backPressed()),
          semanticLabel: AppStrings.back.tr,
          size: AppDimensions.mapSideActionSize.w,
          iconSize: AppDimensions.iconSize20.w,
          backgroundColor: AppColors.fieldFill,
          iconColor: AppColors.textPrimaryLight,
          elevated: false,
        ),
        SizedBox(width: AppDimensions.paddingOrMargin10.w),
        Expanded(
          child: AppSearchFieldLayout(
            hint: AppStrings.goTo.tr,
            controller: controller.searchTextController,
            focusNode: controller.searchFocusNode,
            onChanged: (text) => controller.on(event: HomeSearchEvent.queryChanged(text)),
            onSubmitted: (_) => controller.on(event: HomeSearchEvent.querySubmitted()),
            trailing: _FieldTrailing(
              textController: controller.searchTextController,
              idle: Icon(Icons.search_rounded, size: AppDimensions.iconSize20.w, color: AppColors.hint),
              onClear: () => controller.on(event: HomeSearchEvent.queryCleared(null)),
            ),
          ),
        ),
      ],
    );
  }
}

class _DirectionFields extends GetView<HomeSearchController> {
  const _DirectionFields();

  @override
  Widget build(BuildContext context) {
    return AppDirectionFieldsLayout(
      onBack: () => controller.on(event: HomeSearchEvent.backPressed()),
      onSwap: () => controller.on(event: HomeSearchEvent.swapPressed()),
      originField: _field(DirectionFieldEnum.origin, AppStrings.startPoint.tr),
      destinationField: _field(DirectionFieldEnum.destination, AppStrings.toPlace.tr),
    );
  }

  Widget _field(DirectionFieldEnum field, String hint) {
    return Obx(
      () => AppSearchFieldLayout(
        hint: hint,
        controller: controller.textControllerOf(field),
        focusNode: controller.focusNodeOf(field),
        // "My location" reads in the accent color, like on Google Maps.
        textColor: controller.state.value.placeOf(field)?.isCurrentLocation == true ? AppColors.fieldFocus : null,
        onChanged: (text) => controller.on(event: HomeSearchEvent.queryChanged(text)),
        onSubmitted: (_) => controller.on(event: HomeSearchEvent.querySubmitted()),
        trailing: _FieldTrailing(
          textController: controller.textControllerOf(field),
          onClear: () => controller.on(event: HomeSearchEvent.queryCleared(field)),
        ),
      ),
    );
  }
}

/// Clear button while the field has text, [idle] otherwise.
class _FieldTrailing extends StatelessWidget {
  final TextEditingController textController;
  final VoidCallback onClear;
  final Widget idle;

  const _FieldTrailing({required this.textController, required this.onClear, this.idle = const SizedBox.shrink()});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: textController,
      builder: (context, value, _) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: AppConstants.duration150),
          child: value.text.isEmpty
              ? idle
              : Semantics(
                  button: true,
                  label: AppStrings.clear.tr,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onClear,
                    child: Icon(
                      Icons.close_rounded,
                      size: AppDimensions.iconSize18.w,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ),
        );
      },
    );
  }
}
