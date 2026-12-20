import 'package:flutter/material.dart';
import 'package:mekroo_admin/app/configs/constant/app_breakpoints.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

/// `.editor` of both route screens: white, bordered, rounded, clipped, at least 670px tall (720px at
/// ≥1550). The screens give the panes.
class RouteEditorFrameView extends StatelessWidget {
  final Widget child;

  const RouteEditorFrameView({super.key, required this.child});

  /// The frame minimum height at this width.
  static double minHeightOf(BuildContext context) => context.isWide ? AppDimensions.height720 : AppDimensions.height670;

  /// The minimum height of a pane row: the frame minimum inside its border (CSS grid stretch).
  static double rowMinHeightOf(BuildContext context) => minHeightOf(context) - 2 * AppDimensions.border1;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: minHeightOf(context)),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radius12),
        border: Border.all(color: AppColors.editorBorder, width: AppDimensions.border1),
      ),
      child: child,
    );
  }
}
