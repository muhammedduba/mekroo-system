import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/extensions/app_color_extension.dart';

/// `.route-bus`: the route bus on its color tint (`r.color + '15'` on the cards, `+ '16'` under the map).
class RouteBusView extends StatelessWidget {
  final Color color;
  final double iconSize;

  /// The `+ '16'` tint of the map bottom bar instead of the cards' `+ '15'`.
  final bool isStrongTint;

  const RouteBusView({super.key, required this.color, required this.iconSize, this.isStrongTint = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimensions.width32,
      height: AppDimensions.height34,
      decoration: BoxDecoration(
        color: isStrongTint ? color.tint16 : color.tint15,
        borderRadius: BorderRadius.circular(AppDimensions.radius8),
      ),
      child: Icon(LucideIcons.busFront, size: iconSize, color: color),
    );
  }
}
