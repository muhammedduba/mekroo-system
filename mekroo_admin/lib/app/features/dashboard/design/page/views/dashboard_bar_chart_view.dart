import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:mekroo_admin/app/configs/animations/app_animated_value.dart';
import 'package:mekroo_admin/app/configs/animations/app_count_up_text.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';

/// One `.bar-row`: a name (with the route code under it for durations), a bar and its value.
class DashboardBarRow {
  final String id;
  final String name;

  /// The route code under the name (`<small>`), durations only.
  final String? code;
  final int value;

  /// Bar length, 0…1 of the track.
  final double fraction;

  /// The route color, or null for the green gradient of the city bars.
  final Color? color;

  const DashboardBarRow({
    required this.id,
    required this.name,
    this.code,
    required this.value,
    required this.fraction,
    this.color,
  });
}

/// `.bar-chart`: rows of horizontal bars that grow from the right, scrolling inside the panel when they
/// are too many. Announced as one image ([semanticsLabel], the original `aria-label`).
class DashboardBarChartView extends StatelessWidget {
  final List<DashboardBarRow> rows;
  final String semanticsLabel;

  /// Name and value columns: `80px 1fr 28px`, or `100px 1fr 30px` for `.duration-chart`.
  final double nameWidth;
  final double valueWidth;

  const DashboardBarChartView({
    super.key,
    required this.rows,
    required this.semanticsLabel,
    this.nameWidth = AppDimensions.width80,
    this.valueWidth = AppDimensions.width28,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      image: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: ConstrainedBox(
        // `min-height:160px` (130px at ≤1000), `max-height:400px; overflow:auto`
        constraints: BoxConstraints(
          minHeight: context.isTabletDown ? AppDimensions.height130 : AppDimensions.height160,
          maxHeight: AppDimensions.height400,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingOrMargin10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppDimensions.gap25,
            children: [
              for (final row in rows)
                _BarRow(key: ValueKey(row.id), row: row, nameWidth: nameWidth, valueWidth: valueWidth),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  final DashboardBarRow row;
  final double nameWidth;
  final double valueWidth;

  const _BarRow({super.key, required this.row, required this.nameWidth, required this.valueWidth});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppDimensions.gap15,
      children: [
        SizedBox(
          width: nameWidth,
          child: _Name(row: row),
        ),
        Expanded(child: _Track(row: row)),
        SizedBox(
          width: valueWidth,
          // `text-align:left`; a wider number starts at the right of its column and overflows to the left
          child: OverflowBox(
            fit: OverflowBoxFit.deferToChild,
            minWidth: valueWidth,
            maxWidth: double.infinity,
            alignment: AlignmentDirectional.centerStart,
            child: AppCountUpText(
              value: row.value,
              textAlign: TextAlign.left,
              style: AppTextStyle.semiBold(AppDimensions.fontSize13),
            ),
          ),
        ),
      ],
    );
  }
}

/// The name wraps inside its column (`overflow:hidden`); a word longer than the column breaks (deviation D2).
class _Name extends StatelessWidget {
  final DashboardBarRow row;

  const _Name({required this.row});

  @override
  Widget build(BuildContext context) {
    final name = Text(row.name, style: AppTextStyle.regular(AppDimensions.fontSize11));
    final code = row.code;
    if (code == null) return name;

    // `.duration-chart`: the `title` tooltip, and the code on its own line
    return Tooltip(
      message: row.name,
      waitDuration: const Duration(milliseconds: AppConstants.tooltipWaitDuration),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          name,
          Padding(
            padding: const EdgeInsets.only(top: AppDimensions.paddingOrMargin6),
            child: Text(
              code,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.code10.copyWith(color: AppColors.durationCode),
            ),
          ),
        ],
      ),
    );
  }
}

/// `.bar-track` and its `.bar-fill`, anchored at the right and growing to its length.
class _Track extends StatelessWidget {
  final DashboardBarRow row;

  const _Track({required this.row});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimensions.radius4);
    final color = row.color;

    return Container(
      height: AppDimensions.height17,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: AppColors.barTrack, borderRadius: radius),
      child: AppAnimatedValue(
        value: row.fraction,
        builder: (context, fraction) => FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: fraction,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: radius,
              // `linear-gradient(90deg, …)` runs left to right whatever the text direction
              gradient: color == null
                  ? const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [AppColors.barGradientStart, AppColors.barGradientEnd],
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
