import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';
import 'package:mekroo_admin/app/configs/layouts/app_avatar_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_live_dot_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/features/shell/design/controller/shell_controller.dart';

/// `header`: breadcrumb with the current screen, the save-state pill and the avatar.
class ShellHeaderView extends GetView<ShellController> {
  const ShellHeaderView({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = context.isMobile;
    final breadcrumbStyle = AppTextStyle.regular(AppDimensions.fontSize11).copyWith(color: AppColors.breadcrumb);

    return Container(
      height: isMobile ? AppDimensions.height60 : AppDimensions.height76,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? AppDimensions.paddingOrMargin18 : AppDimensions.paddingOrMargin32,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
          bottom: BorderSide(color: AppColors.headerBorder, width: AppDimensions.border1),
        ),
      ),
      child: Row(
        children: [
          // `.breadcrumb`
          Flexible(
            child: Row(
              spacing: AppDimensions.gap12,
              children: [
                Text(AppStrings.breadcrumbRoot.tr, style: breadcrumbStyle),
                const Icon(LucideIcons.chevronLeft, size: AppDimensions.iconSize14, color: AppColors.breadcrumb),
                Flexible(
                  child: Obx(
                    () => Text(
                      controller.workspace.value.tab.breadcrumbKey.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: breadcrumbStyle.copyWith(color: AppColors.breadcrumbCurrent),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),

          // `.header-end`
          const Row(spacing: AppDimensions.gap20, children: [_SaveStatePill(), AppAvatarLayout()]),
        ],
      ),
    );
  }
}

/// `.save-state`: "تغييرات غير محفوظة" (amber dot), "كل التغييرات محفوظة" or "نسخة أولية" (green dot).
class _SaveStatePill extends GetView<ShellController> {
  const _SaveStatePill();

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyle.regular(context.isMobile ? AppDimensions.fontSize08 : AppDimensions.fontSize10)
        .copyWith(color: AppColors.saveState);

    return Obx(() {
      final saveState = controller.workspace.value.saveState;

      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppDimensions.gap7,
        children: [
          AppLiveDotLayout(color: saveState.dotColor),
          AnimatedSwitcher(
            duration: context.fade(AppConstants.saveStateDuration),
            child: Text(saveState.textKey.tr, key: ValueKey(saveState), style: style),
          ),
        ],
      );
    });
  }
}
