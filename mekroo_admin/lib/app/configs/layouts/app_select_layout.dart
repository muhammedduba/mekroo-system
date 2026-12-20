import 'package:flutter/material.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/enums/app_field_style_enum.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';

import 'app_focus_ring_layout.dart';

/// One `<option>` of [AppSelectLayout].
class AppSelectItem<T> {
  final T value;
  final String label;

  const AppSelectItem({required this.value, required this.label});
}

/// `select` (bordered like `input`) and `.city-select select` (transparent, 600 weight, 90px wide).
///
/// Keyboard operable: Tab focuses it (focus ring), Enter / Space opens the options.
class AppSelectLayout<T> extends StatefulWidget {
  final String? label;
  final T value;
  final List<AppSelectItem<T>> items;
  final ValueChanged<T> onChanged;
  final bool dense;
  final AppSelectStyleEnum style;
  final String? semanticsLabel;

  const AppSelectLayout({
    super.key,
    this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.dense = false,
    this.style = AppSelectStyleEnum.bordered,
    this.semanticsLabel,
  });

  @override
  State<AppSelectLayout<T>> createState() => _AppSelectLayoutState<T>();
}

class _AppSelectLayoutState<T> extends State<AppSelectLayout<T>> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  bool get _isBare => widget.style == AppSelectStyleEnum.bare;

  @override
  Widget build(BuildContext context) {
    final fontSize = widget.dense ? AppDimensions.fontSize10 : AppDimensions.fontSize13;
    final textStyle = (_isBare ? AppTextStyle.semiBold(fontSize) : AppTextStyle.regular(fontSize)).copyWith(
      color: AppColors.fieldText,
    );

    // Chrome's select line is 15px at 10px and 18px at 13px; a dense DropdownButton keeps 24px otherwise
    Widget select = SizedBox(
      height: widget.dense ? AppDimensions.height15 : AppDimensions.height18,
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: widget.value,
          focusNode: _focusNode,
          isExpanded: true,
          isDense: true,
          style: textStyle,
          dropdownColor: AppColors.white,
          borderRadius: BorderRadius.circular(AppDimensions.radius8),
          focusColor: AppColors.transparent,
          mouseCursor: SystemMouseCursors.basic,
          dropdownMenuItemMouseCursor: SystemMouseCursors.basic,
          // Chrome's own arrow is drawn over the select below
          iconSize: AppDimensions.iconSize0,
          icon: const SizedBox.shrink(),
          items: [
            for (final item in widget.items)
              DropdownMenuItem<T>(
                value: item.value,
                child: Text(item.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: textStyle),
              ),
          ],
          onChanged: (value) {
            if (value != null) widget.onChanged(value);
          },
        ),
      ),
    );
    // Chrome's menulist keeps 4px before the text
    select = Padding(
      padding: const EdgeInsetsDirectional.only(start: AppDimensions.paddingOrMargin4),
      child: select,
    );

    // Chrome's `<select>` keeps the default arrow (the CSS sets `cursor:pointer` on buttons only)
    select = MouseRegion(
      cursor: SystemMouseCursors.basic,
      // Chrome shows a select's ring on any focus, a click too (`:focus-visible`)
      child: AppFocusRingLayout.forNode(
        focusNode: _focusNode,
        keyboardOnly: false,
        child: Container(
          width: _isBare ? AppDimensions.width90 : null,
          padding: EdgeInsets.all(widget.dense ? AppDimensions.paddingOrMargin9 : AppDimensions.paddingOrMargin11),
          decoration: BoxDecoration(
            color: _isBare ? AppColors.transparent : AppColors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radius8),
            border: _isBare ? null : Border.all(color: AppColors.fieldBorder, width: AppDimensions.border1),
          ),
          child: select,
        ),
      ),
    );

    // Chrome's menulist arrow: a bold chevron 3px inside the border at the end, over the padding
    select = Stack(
      alignment: AlignmentDirectional.centerEnd,
      children: [
        select,
        PositionedDirectional(
          end: (_isBare ? AppDimensions.border0 : AppDimensions.border1) + AppDimensions.paddingOrMargin3,
          child: const IgnorePointer(
            child: CustomPaint(size: Size(AppDimensions.width9, AppDimensions.height6), painter: _ChromeSelectArrow()),
          ),
        ),
      ],
    );

    // `<label>text<select/></label>`: the label names the select, so it is read once, with the select
    final semanticsLabel = widget.semanticsLabel ?? widget.label;
    if (semanticsLabel != null) {
      select = Semantics(label: semanticsLabel, child: select);
    }

    if (widget.label == null) return select;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppDimensions.paddingOrMargin7,
      children: [
        ExcludeSemantics(child: Text(widget.label!, style: AppTextStyle.label)),
        select,
      ],
    );
  }
}

/// Chrome's `<select>` arrow: a bold V in the text color.
class _ChromeSelectArrow extends CustomPainter {
  const _ChromeSelectArrow();

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = AppDimensions.selectArrowStroke;
    final path = Path()
      ..moveTo(stroke / 2, stroke / 2)
      ..lineTo(size.width / 2, size.height - stroke / 2)
      ..lineTo(size.width - stroke / 2, stroke / 2);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.fieldText
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeJoin = StrokeJoin.miter,
    );
  }

  @override
  bool shouldRepaint(_ChromeSelectArrow oldDelegate) => false;
}
