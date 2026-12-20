import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';

/// Shows [child] and, when its [Key] changes, rolls the old one out and the
/// new one in: the old content lifts and blurs away while the new one rises
/// sharp from below (like a changing word on iOS).
///
/// Give the child a `ValueKey` of what it shows, e.g. the text.
class AppTextSwap extends StatelessWidget {
  final Widget child;
  final AlignmentGeometry alignment;
  final Duration duration;

  const AppTextSwap({
    super.key,
    required this.child,
    this.alignment = AlignmentDirectional.centerStart,
    this.duration = const Duration(milliseconds: AppConstants.duration400),
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      reverseDuration: Duration(milliseconds: duration.inMilliseconds * 2 ~/ 3),
      switchInCurve: const Cubic(0.2, 0.9, 0.1, 1.0),
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (current, previous) =>
          Stack(alignment: alignment, clipBehavior: Clip.none, children: [...previous, ?current]),
      transitionBuilder: (child, animation) {
        final isIncoming = child.key == this.child.key;
        return AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (context, child) {
            final value = animation.value;
            final rest = 1 - value;
            final blur = rest * 6;
            return ImageFiltered(
              enabled: blur > 0.2,
              imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
              child: Opacity(
                opacity: value.clamp(0.0, 1.0),
                child: Transform.translate(offset: Offset(0, (isIncoming ? 10 : -10) * rest), child: child),
              ),
            );
          },
        );
      },
      child: child,
    );
  }
}
