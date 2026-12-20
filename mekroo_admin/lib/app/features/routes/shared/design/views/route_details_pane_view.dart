import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

/// `.details` of both route screens: white, 18px side padding, the line next to the map.
///
/// Above 1000 its height is the row height up to [maxHeight] and it scrolls inside
/// (`align-self:stretch; max-height; overflow-y:auto`); at ≤1000 it sits under the other panes, full
/// width, with a top line and no limit.
class RouteDetailsPaneView extends StatelessWidget {
  final double maxHeight;
  final Widget child;

  const RouteDetailsPaneView({super.key, required this.maxHeight, required this.child});

  @override
  Widget build(BuildContext context) {
    if (context.isTabletDown) return _frame(isTabletDown: true, child: child);

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.hasBoundedHeight ? math.min(constraints.maxHeight, maxHeight) : null;
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: height,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: _frame(isTabletDown: false, child: SingleChildScrollView(child: child)),
            ),
          ),
        );
      },
    );
  }

  /// The line next to the map (`border-right`), plus one above the pane once it moves under it (≤1000).
  Widget _frame({required bool isTabletDown, required Widget child}) {
    const line = BorderSide(color: AppColors.detailsBorder, width: AppDimensions.border1);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingOrMargin18),
      decoration: BoxDecoration(
        color: AppColors.white,
        // `border-right` always; `border-top` added at ≤1000
        border: isTabletDown ? const Border(top: line, right: line) : const Border(right: line),
      ),
      child: child,
    );
  }
}
