import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';

enum AppLoadingType {
  /// Blocking loaders (overlays, full screen states).
  fadingCircle,

  /// Inline, lightweight loaders placed next to content (e.g. splash).
  threeBounce,
}

class AppLoadingLayout extends StatelessWidget {
  final AppLoadingType type;
  final double? size;
  final Color? color;

  const AppLoadingLayout({
    super.key,
    this.type = AppLoadingType.fadingCircle,
    this.size,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final loadingColor = color ?? AppColors.primaryLight;

    return Center(
      child: switch (type) {
        AppLoadingType.fadingCircle => SpinKitFadingCircle(
            color: loadingColor,
            size: size ?? AppDimensions.iconSize60,
          ),
        AppLoadingType.threeBounce => SpinKitThreeBounce(
            color: loadingColor,
            size: size ?? AppDimensions.iconSize20,
          ),
      },
    );
  }
}
