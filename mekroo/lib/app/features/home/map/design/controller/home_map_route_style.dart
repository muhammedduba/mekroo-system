import 'package:flutter/material.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/features/home/data/models/route_leg_model.dart';

/// Colors and icons shared by the route on the map and its timeline,
/// so a line always has the same color in both.
abstract class HomeMapRouteStyle {
  static Color legColor(RouteLegModel leg) {
    if (leg.isWalk) return AppColors.mapWalk;
    return AppColors.routeLines[leg.lineIndex.abs() % AppColors.routeLines.length];
  }

  static IconData legIcon(RouteLegModel leg) {
    return leg.isWalk ? Icons.directions_walk_rounded : Icons.directions_bus_rounded;
  }
}
