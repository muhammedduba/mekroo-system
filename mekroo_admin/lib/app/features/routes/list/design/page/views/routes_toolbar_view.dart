import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/app_button_variant_enum.dart';
import 'package:mekroo_admin/app/configs/enums/app_field_style_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_select_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_text_field_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/features/routes/list/design/controller/routes_controller.dart';
import 'package:mekroo_admin/app/features/routes/list/design/controller/routes_event.dart';
import 'package:mekroo_admin/app/features/routes/shared/design/views/route_toolbar_frame_view.dart';

/// `.toolbar`: the city select and its route count on the right; the search and "مسار جديد" on the left.
/// At ≤650 they stack.
class RoutesToolbarView extends GetView<RoutesController> {
  /// "مسار جديد": the page opens the modal.
  final VoidCallback onNewRoute;

  const RoutesToolbarView({super.key, required this.onNewRoute});

  @override
  Widget build(BuildContext context) {
    const city = _CitySelect();
    return RouteToolbarFrameView(
      isAfterErrorBanner: controller.state.value.isAfterErrorBanner,
      start: context.isMobile ? const Align(alignment: AlignmentDirectional.centerStart, child: city) : city,
      end: _Actions(onNewRoute: onNewRoute),
    );
  }
}

/// `.city-select`: Building2, the bare select and the "{n} مسارات" chip.
class _CitySelect extends GetView<RoutesController> {
  const _CitySelect();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final state = controller.state.value;
      final city = state.city;
      if (city == null) return const SizedBox.shrink();

      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppDimensions.gap10,
        children: [
          const Icon(LucideIcons.building2, size: AppDimensions.iconSize18, color: AppColors.text),
          AppSelectLayout<String>(
            value: city.id,
            style: AppSelectStyleEnum.bare,
            semanticsLabel: AppStrings.chooseCity.tr,
            items: [for (final item in state.cities) AppSelectItem(value: item.id, label: item.name)],
            onChanged: (cityId) => controller.on(event: RoutesEvent.cityChanged(cityId)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.paddingOrMargin5,
              horizontal: AppDimensions.paddingOrMargin9,
            ),
            decoration: BoxDecoration(
              color: AppColors.countChipBackground,
              borderRadius: BorderRadius.circular(AppDimensions.radius5),
            ),
            child: Text(
              AppStrings.routesCount.trParams({'count': '${state.routes.length}'}),
              style: AppTextStyle.regular(AppDimensions.fontSize09).copyWith(color: AppColors.countChip),
            ),
          ),
        ],
      );
    });
  }
}

/// `.actions`: the search (260px, 65% at ≤650) and "مسار جديد", 10px apart (6px at ≤1200).
class _Actions extends GetView<RoutesController> {
  final VoidCallback onNewRoute;

  const _Actions({required this.onNewRoute});

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;
    final button = AppButtonLayout(
      label: AppStrings.newRoute.tr,
      icon: LucideIcons.plus,
      iconSize: AppDimensions.iconSize18,
      variant: AppButtonVariantEnum.primary,
      onPressed: onNewRoute,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final searchWidth = isMobile
            ? constraints.maxWidth * AppConstants.searchWidthFactorMobile
            : AppDimensions.width260;

        return Row(
          mainAxisSize: isMobile ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: isMobile ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
          spacing: context.isLaptopDown ? AppDimensions.gap6 : AppDimensions.gap10,
          children: [
            SizedBox(width: searchWidth, child: const _Search()),
            button,
          ],
        );
      },
    );
  }
}

/// `.search`: the magnifier and the bare 10px input.
class _Search extends GetView<RoutesController> {
  const _Search();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingOrMargin12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radius7),
        border: Border.all(color: AppColors.searchBorder, width: AppDimensions.border1),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.search, size: AppDimensions.iconSize16, color: AppColors.text),
          Expanded(
            child: Obx(
              () => AppTextFieldLayout(
                value: controller.state.value.search,
                style: AppTextFieldStyleEnum.bare,
                dense: true,
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.paddingOrMargin12,
                  horizontal: AppDimensions.paddingOrMargin8,
                ),
                placeholder: AppStrings.searchPlaceholder.tr,
                onChanged: (text) => controller.on(event: RoutesEvent.searchChanged(text)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
