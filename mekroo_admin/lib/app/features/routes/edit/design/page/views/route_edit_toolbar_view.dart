import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/features/routes/edit/design/controller/route_edit_controller.dart';
import 'package:mekroo_admin/app/features/routes/edit/design/controller/route_edit_event.dart';
import 'package:mekroo_admin/app/features/routes/shared/design/views/route_toolbar_frame_view.dart';

/// `.toolbar` of the editor: "العودة إلى عرض المسارات" on the right and the `.edit-indicator` on the
/// left; at ≤650 they stack and the button takes the full width.
class RouteEditToolbarView extends GetView<RouteEditController> {
  const RouteEditToolbarView({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;

    return Obx(
      () => RouteToolbarFrameView(
        isAfterErrorBanner: controller.state.value.isAfterErrorBanner,
        start: AppButtonLayout(
          label: AppStrings.backToRoutes.tr,
          icon: LucideIcons.arrowUpRight,
          expanded: isMobile,
          onPressed: () => controller.on(event: RouteEditEvent.backPressed()),
        ),
        end: Text(
          AppStrings.editIndicator.tr,
          style: AppTextStyle.regular(isMobile ? AppDimensions.fontSize09 : AppDimensions.fontSize10)
              .copyWith(color: AppColors.editIndicator),
        ),
      ),
    );
  }
}
