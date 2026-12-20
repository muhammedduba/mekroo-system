import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_controller_scope_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_number_field_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_panel_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/configs/layouts/app_css_line_layout.dart';
import 'package:mekroo_admin/app/features/settings/design/controller/settings_controller.dart';
import 'package:mekroo_admin/app/features/settings/design/controller/settings_event.dart';

import 'views/settings_info_box_view.dart';

/// "إعدادات الرحلات" screen body (`tab === 'settings'`): one `.panel.settings` (at most 800px, on the right) with
/// the transfer time, how the time is computed, and the export.
///
/// The gaps are the browser's margins as they resolve in the panel (`h2` 0.83em, `p` 1em, `.settings>label` 25px,
/// `.info-box` 28px, `h3` 1em; adjoining margins keep the larger one).
@RoutePage()
class SettingsPage extends GetView<SettingsController> implements AutoRouteWrapper {
  const SettingsPage({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return AppControllerScopeLayout<SettingsController>(child: this);
  }

  @override
  Widget build(BuildContext context) {
    final paragraph = AppTextStyle.paragraph(AppDimensions.fontSize12);

    return Align(
      alignment: AlignmentDirectional.topStart,
      child: AppPanelLayout(
        maxWidth: AppDimensions.width800,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(header: true, child: Text(AppStrings.transferTitle.tr, style: AppTextStyle.h2)),
            const SizedBox(height: AppDimensions.paddingOrMargin15_77),
            AppCssLineLayout(
              style: paragraph,
              child: Text(AppStrings.transferText.tr, style: paragraph),
            ),
            const SizedBox(height: AppDimensions.paddingOrMargin25),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppDimensions.width280),
                child: Obx(
                  () => AppNumberFieldLayout(
                    label: AppStrings.transferLabel.tr,
                    value: controller.state.value.transfer,
                    min: AppConstants.transferMin,
                    max: AppConstants.transferMax,
                    // `Number(e.target.value)`: only the arrows keep 0..60
                    clampsTyping: false,
                    onChanged: (minutes) => controller.on(event: SettingsEvent.transferChanged(minutes)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.paddingOrMargin28),
            const SettingsInfoBoxView(),
            const SizedBox(height: AppDimensions.paddingOrMargin28),
            Semantics(
              header: true,
              child: Text(AppStrings.mobileTitle.tr, style: AppTextStyle.bold(AppDimensions.fontSize15_21)),
            ),
            const SizedBox(height: AppDimensions.paddingOrMargin15_21),
            AppCssLineLayout(
              style: paragraph,
              child: Text(AppStrings.mobileText.tr, style: paragraph),
            ),
            const SizedBox(height: AppDimensions.paddingOrMargin12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButtonLayout(
                label: AppStrings.exportNetwork.tr,
                icon: LucideIcons.download,
                onPressed: () => controller.on(event: SettingsEvent.exportPressed()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
