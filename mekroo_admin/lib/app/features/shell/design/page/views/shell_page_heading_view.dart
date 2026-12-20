import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/animations/app_fade_through.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/app_button_variant_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/configs/layouts/app_css_line_layout.dart';
import 'package:mekroo_admin/app/features/shell/design/controller/shell_controller.dart';
import 'package:mekroo_admin/app/features/shell/design/controller/shell_event.dart';

/// `.page-heading`: "MEKROO NETWORK", the screen title and subtitle, and the export and save actions.
///
/// A row; at ≤1000 aligned to the top with the actions stacked; at ≤650 a column with the actions in a row.
class ShellPageHeadingView extends GetView<ShellController> {
  const ShellPageHeadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;
    const texts = _HeadingTexts();
    const actions = _Actions();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.paddingOrMargin20),
      child: isMobile
          ? const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppDimensions.gap18,
              children: [texts, actions],
            )
          : Row(
              crossAxisAlignment: context.isTabletDown ? CrossAxisAlignment.start : CrossAxisAlignment.center,
              spacing: AppDimensions.gap18,
              children: const [
                Expanded(child: texts),
                actions,
              ],
            ),
    );
  }
}

/// The eyebrow, the `h1` and its `p`, fading through with the screen.
class _HeadingTexts extends GetView<ShellController> {
  const _HeadingTexts();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final tab = controller.workspace.value.tab;

      return AppFadeThrough(
        switchKey: tab,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.paddingOrMargin12),
              child: Text(AppStrings.eyebrow.tr, style: AppTextStyle.eyebrow10),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.paddingOrMargin10),
              child: Semantics(container: true, header: true, child: Text(tab.titleKey.tr, style: context.h1)),
            ),
            AppCssLineLayout(
              style: AppTextStyle.paragraph(AppDimensions.fontSize11),
              child: Text(tab.subtitleKey.tr, style: AppTextStyle.paragraph(AppDimensions.fontSize11)),
            ),
          ],
        ),
      );
    });
  }
}

/// `.actions`: "تصدير البيانات" and "حفظ التغييرات" (`disabled={!loaded || saving}`, "جارٍ الحفظ…" while saving).
class _Actions extends GetView<ShellController> {
  const _Actions();

  @override
  Widget build(BuildContext context) {
    final isStacked = context.isTabletDown && !context.isMobile;

    return Obx(() {
      final workspace = controller.workspace.value;

      return Flex(
        direction: isStacked ? Axis.vertical : Axis.horizontal,
        mainAxisSize: MainAxisSize.min,
        spacing: context.isLaptopDown ? AppDimensions.gap6 : AppDimensions.gap10,
        children: [
          AppButtonLayout(
            label: AppStrings.exportData.tr,
            icon: LucideIcons.download,
            onPressed: () => controller.on(event: ShellEvent.exportPressed()),
          ),
          AppButtonLayout(
            label: (workspace.saving ? AppStrings.saving : AppStrings.saveChanges).tr,
            icon: LucideIcons.save,
            variant: AppButtonVariantEnum.primary,
            onPressed: workspace.canSave ? () => controller.on(event: ShellEvent.savePressed()) : null,
          ),
        ],
      );
    });
  }
}
