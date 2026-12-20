import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/layouts/app_status/app_loading_layout.dart';
import 'package:mekroo/app/features/splash/design/controller/splash_controller.dart';

/// Shows the loading once the van has stopped.
/// Its space is always reserved so the brand text never jumps.
class SplashLoadingView extends GetView<SplashController> {
  const SplashLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final size = AppDimensions.iconSize20.w;

    return SizedBox(
      width: size * 2,
      height: size,
      child: Obx(
        () => AnimatedSwitcher(
          duration: const Duration(milliseconds: AppConstants.duration300),
          child: controller.state.value.hasVanArrived
              ? AppLoadingLayout(
                  type: AppLoadingType.threeBounce,
                  size: size,
                  color: Theme.of(context).colorScheme.primary,
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}
