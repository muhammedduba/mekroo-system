import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';

/// Fades and slides a child up when it first appears.
///
/// [index] staggers list items: each one starts [AppConstants.listStaggerDelay]
/// after the previous, capped so long lists never wait.
class AppFadeSlideIn extends StatelessWidget {
  final int index;
  final Widget child;

  const AppFadeSlideIn({super.key, this.index = 0, required this.child});

  @override
  Widget build(BuildContext context) {
    final order = math.min(index, AppConstants.listStaggerMaxItems);

    return child
        .animate(delay: Duration(milliseconds: AppConstants.listStaggerDelay * order))
        .fadeIn(duration: const Duration(milliseconds: AppConstants.duration300), curve: Curves.easeOut)
        .slideY(begin: 0.2, end: 0, duration: const Duration(milliseconds: AppConstants.duration300), curve: Curves.easeOutCubic);
  }
}
