import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/animations/app_animated_list_layout.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/app_button_variant_enum.dart';
import 'package:mekroo_admin/app/configs/layouts/app_button_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/configs/layouts/app_css_line_layout.dart';
import 'package:mekroo_admin/app/features/network/data/models/route_line_model.dart';
import 'package:mekroo_admin/app/features/routes/edit/design/controller/route_edit_controller.dart';
import 'package:mekroo_admin/app/features/routes/edit/design/controller/route_edit_event.dart';

import 'route_point_card_view.dart';

/// The points part of the editor: `.points-heading` with the count and the add toggle, the `.hint`,
/// the `.points.bottom-up` cards (the origin at the bottom, one column at every width) and the
/// `.estimate-note`.
class RoutePointsView extends GetView<RouteEditController> {
  final RouteLineModel route;
  final bool isAdding;

  const RoutePointsView({super.key, required this.route, required this.isAdding});

  @override
  Widget build(BuildContext context) {
    final nodes = route.nodes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(
          count: nodes.length,
          isAdding: isAdding,
          onToggle: () => controller.on(event: RouteEditEvent.addModeToggled()),
        ),
        // `p.hint`
        Padding(
          padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin10, bottom: AppDimensions.paddingOrMargin15),
          child: AppCssLineLayout(
            style: AppTextStyle.paragraph(AppDimensions.fontSize08),
            child: Text(
              (isAdding ? AppStrings.addHint : AppStrings.reorderHint).tr,
              style: AppTextStyle.paragraph(AppDimensions.fontSize08),
            ),
          ),
        ),
        // `flex-direction:column-reverse`: the last point on top. A new route starts a new list. Tab still follows
        // the DOM order, from the origin (`nodes[0]`, at the bottom) upward
        FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: AppAnimatedListLayout(
            key: ValueKey(route.id),
            children: [
              for (var index = nodes.length - 1; index >= 0; index--)
                Padding(
                  key: ValueKey(nodes[index].id),
                  // `.point {margin:8px 0}`: flex items, so the margins never collapse
                  padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingOrMargin8),
                  child: FocusTraversalOrder(
                    order: NumericFocusOrder(index.toDouble()),
                    child: RoutePointCardView(route: route, index: index),
                  ),
                ),
            ],
          ),
        ),
        const _EstimateNote(),
      ],
    );
  }
}

/// `.points-heading`: "نقاط المسار" with its count, and the `.button.small` toggle.
class _Heading extends StatelessWidget {
  final int count;
  final bool isAdding;
  final VoidCallback onToggle;

  const _Heading({required this.count, required this.isAdding, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final title = AppTextStyle.bold(AppDimensions.fontSize11);

    return Container(
      margin: const EdgeInsets.only(top: AppDimensions.paddingOrMargin19),
      padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin19),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.pointsHeadingBorder, width: AppDimensions.border1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // `<b>نقاط المسار <span>{n}</span></b>`: the span is 5px after the space
          Text.rich(
            TextSpan(
              text: AppStrings.routePoints.tr + AppConstants.space,
              style: title,
              children: [
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: AppDimensions.paddingOrMargin5),
                    child: Text(
                      '$count',
                      style: AppTextStyle.bold(AppDimensions.fontSize09).copyWith(color: AppColors.pointsCount),
                    ),
                  ),
                ),
              ],
            ),
          ),
          AppButtonLayout(
            label: (isAdding ? AppStrings.finishAdding : AppStrings.addPoint).tr,
            icon: isAdding ? LucideIcons.check : LucideIcons.plus,
            iconSize: AppDimensions.iconSize15,
            isSmall: true,
            variant: isAdding ? AppButtonVariantEnum.primary : AppButtonVariantEnum.normal,
            onPressed: onToggle,
          ),
        ],
      ),
    );
  }
}

/// `.estimate-note`: the clock and the 8px note.
class _EstimateNote extends StatelessWidget {
  const _EstimateNote();

  static final TextStyle _style = AppTextStyle.regular(AppDimensions.fontSize08)
      .copyWith(color: AppColors.estimateNote, height: AppDimensions.lineHeight1_9);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingOrMargin17),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimensions.gap8,
        children: [
          const Icon(LucideIcons.clock, size: AppDimensions.iconSize15, color: AppColors.estimateNote),
          Expanded(
            // The `<p>` keeps the browser's 1em bottom margin
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppDimensions.paddingOrMargin8),
              child: AppCssLineLayout(
                style: _EstimateNote._style,
                child: Text(AppStrings.estimateNote.tr, style: _EstimateNote._style),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
