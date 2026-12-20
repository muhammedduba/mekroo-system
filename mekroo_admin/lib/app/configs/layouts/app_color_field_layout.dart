import 'package:flutter/material.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';

import 'app_pressable_layout.dart';

/// `label` + `<input type="color">` as Chrome draws it (`.details input[type=color]`): the field box
/// (35px tall, 4px padding), the swatch wrapper (4px 2px) and the swatch with its 1px #777 border.
///
/// Pressing it (pointer, Enter or Space) gives [onPick] the box rectangle in page coordinates, where
/// the browser opens its own colour picker (deviation D2 of 007).
class AppColorFieldLayout extends StatelessWidget {
  final String label;
  final Color color;
  final ValueChanged<Rect> onPick;

  const AppColorFieldLayout({super.key, required this.label, required this.color, required this.onPick});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppDimensions.paddingOrMargin7,
      children: [
        // The label names the field button
        ExcludeSemantics(child: Text(label, style: AppTextStyle.label)),
        Builder(
          builder: (context) => AppPressableLayout(
            onTap: () => onPick(_rectOf(context)),
            effect: AppPressEffect.none,
            semanticsLabel: label,
            child: Container(
              height: AppDimensions.height35,
              padding: const EdgeInsets.all(AppDimensions.paddingOrMargin4),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppDimensions.radius8),
                border: Border.all(color: AppColors.fieldBorder, width: AppDimensions.border1),
              ),
              child: Padding(
                // `::-webkit-color-swatch-wrapper {padding:4px 2px}`
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.paddingOrMargin4,
                  horizontal: AppDimensions.paddingOrMargin2,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    border: Border.all(color: AppColors.colorSwatchBorder, width: AppDimensions.border1),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The field box in page coordinates.
  static Rect _rectOf(BuildContext context) {
    final box = context.findRenderObject()! as RenderBox;
    return box.localToGlobal(Offset.zero) & box.size;
  }
}
