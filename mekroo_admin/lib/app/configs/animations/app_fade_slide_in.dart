import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';

/// Fades and slides a child up when it first appears.
///
/// [index] staggers list items: each one starts [AppConstants.listStaggerDelay]
/// after the previous, capped so long lists never wait.
/// [offset] is the start of the slide, as a fraction of the child height (smaller for tall panels).
/// With reduced motion it only fades, without delay or slide.
class AppFadeSlideIn extends StatelessWidget {
  final int index;
  final double offset;
  final Widget child;

  const AppFadeSlideIn({super.key, this.index = 0, this.offset = AppConstants.fadeSlideOffset, required this.child});

  @override
  Widget build(BuildContext context) {
    // Reduced motion: shown at once (the screen around it already fades in)
    if (context.reduceMotion) return child;

    final order = math.min(index, AppConstants.listStaggerMaxItems);

    return child
        .animate(delay: Duration(milliseconds: AppConstants.listStaggerDelay * order))
        .fadeIn(
          duration: const Duration(milliseconds: AppConstants.duration300),
          curve: Curves.easeOut,
        )
        .slideY(
          begin: offset,
          end: AppConstants.fadeSlideEnd,
          duration: const Duration(milliseconds: AppConstants.duration300),
          curve: Curves.easeOutCubic,
        );
  }
}
