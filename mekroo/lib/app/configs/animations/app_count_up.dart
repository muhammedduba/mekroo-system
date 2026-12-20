import 'package:flutter/widgets.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';

/// A whole number that rolls to its [value], from 0 the first time and from
/// the previous value afterwards (the route time when a new route loads).
class AppCountUpText extends StatelessWidget {
  final int value;
  final TextStyle? style;
  final Duration duration;

  const AppCountUpText(
    this.value, {
    super.key,
    this.style,
    this.duration = const Duration(milliseconds: AppConstants.duration1000),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value.toDouble()),
      duration: (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ? Duration.zero : duration,
      curve: Curves.easeOutCubic,
      builder: (context, current, _) => Text('${current.round()}', style: style),
    );
  }
}
