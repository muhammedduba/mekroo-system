import 'package:flutter/material.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';

/// `.toolbar` of both route screens: [start] on the right and [end] on the left, 15px apart; at ≤650
/// a stretched column.
class RouteToolbarFrameView extends StatelessWidget {
  /// The error banner is the last block above (no sample banner after it).
  final bool isAfterErrorBanner;
  final Widget start;
  final Widget end;

  const RouteToolbarFrameView({super.key, required this.isAfterErrorBanner, required this.start, required this.end});

  @override
  Widget build(BuildContext context) {
    // `margin:22px 0 16px`: the top margin collapses with the 20px under the heading or the sample banner
    // (15px under the error banner), which the frame already leaves
    final above = isAfterErrorBanner ? AppDimensions.paddingOrMargin15 : AppDimensions.paddingOrMargin20;

    return Padding(
      padding: EdgeInsets.only(top: AppDimensions.paddingOrMargin22 - above, bottom: AppDimensions.paddingOrMargin16),
      child: context.isMobile
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: AppDimensions.gap15, children: [start, end])
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: AppDimensions.gap15,
              children: [start, end],
            ),
    );
  }
}
