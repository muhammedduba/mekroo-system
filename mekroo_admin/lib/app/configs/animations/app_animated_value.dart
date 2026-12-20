import 'package:flutter/widgets.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';

/// Animates a number to [value]: from 0 when it first appears, then from the current value to each new
/// one. Count-ups, growing bars and the donut sweep are built on it.
///
/// With reduced motion the final value shows on the first frame. The last frame is exactly [value].
class AppAnimatedValue extends StatelessWidget {
  final double value;
  final Widget Function(BuildContext context, double value) builder;

  const AppAnimatedValue({super.key, required this.value, required this.builder});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: AppConstants.opacity00, end: value),
      duration: context.motion(AppConstants.valueAnimationDuration),
      curve: Curves.easeOutCubic,
      builder: (context, current, _) => builder(context, current),
    );
  }
}
