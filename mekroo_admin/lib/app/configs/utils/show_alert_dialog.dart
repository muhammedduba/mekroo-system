import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/app_button_variant_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/layouts/app_icon_button_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_shadows.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/configs/layouts/app_css_line_layout.dart';

import 'show_app_dialog.dart';

/// In-app replacement of the browser `confirm()` (recorded deviation): the `.overlay` + `.modal` look,
/// the original question as [title], and a yes / no answer.
///
/// Returns true only when the confirm button is pressed; Esc, the backdrop, the X and cancel return false.
/// Focus starts on cancel and Tab stays inside the dialog.
Future<bool> showAlertDialog({
  required BuildContext context,
  required String title,
  String? content,
  String? defaultActionText,
  String? cancelActionText,
}) async {
  final result = await showAppDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) => _AppAlertDialogView(
      title: title,
      content: content,
      confirmText: defaultActionText ?? AppStrings.confirmYes.tr,
      cancelText: cancelActionText ?? AppStrings.confirmCancel.tr,
    ),
  );

  return result ?? false;
}

class _AppAlertDialogView extends StatelessWidget {
  final String title;
  final String? content;
  final String confirmText;
  final String cancelText;

  const _AppAlertDialogView({
    required this.title,
    required this.content,
    required this.confirmText,
    required this.cancelText,
  });

  @override
  Widget build(BuildContext context) {
    void close(bool value) => Navigator.of(context).pop(value);

    return SafeArea(
      child: Center(
        child: Padding(
          // `.overlay` padding
          padding: const EdgeInsets.all(AppDimensions.paddingOrMargin20),
          child: Material(
            color: AppColors.transparent,
            child: Container(
              width: AppDimensions.width440,
              padding: const EdgeInsets.all(AppDimensions.paddingOrMargin30),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppDimensions.radius18),
                boxShadow: AppShadows.modal,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title and close (`.panel-heading`)
                  Row(
                    children: [
                      Expanded(child: Text(title, style: AppTextStyle.h2)),
                      AppIconButtonLayout(
                        icon: LucideIcons.x,
                        size: AppDimensions.iconSize24,
                        tooltip: cancelText,
                        onPressed: () => close(false),
                      ),
                    ],
                  ),

                  if (content != null) ...[
                    const SizedBox(height: AppDimensions.paddingOrMargin20),
                    AppCssLineLayout(
                      style: AppTextStyle.paragraph(AppDimensions.fontSize13),
                      child: Text(content!, style: AppTextStyle.paragraph(AppDimensions.fontSize13)),
                    ),
                  ],

                  // Actions
                  const SizedBox(height: AppDimensions.paddingOrMargin20),
                  Row(
                    spacing: AppDimensions.gap10,
                    children: [
                      Expanded(
                        child: AppButtonLayout(
                          label: confirmText,
                          variant: AppButtonVariantEnum.primary,
                          expanded: true,
                          onPressed: () => close(true),
                        ),
                      ),
                      Expanded(
                        child: AppButtonLayout(
                          label: cancelText,
                          expanded: true,
                          autofocus: true,
                          onPressed: () => close(false),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
