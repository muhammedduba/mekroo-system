import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';

/// Fade-through between two contents of the same place (the shell screens).
///
/// The outgoing child fades out first, then the incoming one fades in while growing from a
/// slightly smaller scale, rising a few pixels and sharpening from a light blur (no scale, rise or
/// blur with reduced motion). Changing [switchKey] starts it.
class AppFadeThrough extends StatelessWidget {
  final Object switchKey;
  final Widget child;
  final AlignmentGeometry alignment;

  const AppFadeThrough({
    super.key,
    required this.switchKey,
    required this.child,
    this.alignment = AlignmentDirectional.topStart,
  });

  @override
  Widget build(BuildContext context) {
    final reduceMotion = context.reduceMotion;
    final current = ValueKey(switchKey);

    return AnimatedSwitcher(
      duration: context.fade(AppConstants.screenTransitionDuration),
      // The children keep the width given to the switcher (a screen is a block)
      layoutBuilder: (currentChild, previousChildren) =>
          Stack(alignment: alignment, fit: StackFit.passthrough, children: [...previousChildren, ?currentChild]),
      transitionBuilder: (child, animation) {
        // The outgoing child runs the animation in reverse: it is gone in the first part of the duration.
        final isIncoming = child.key == current;
        final opacity = CurvedAnimation(
          parent: animation,
          curve: isIncoming
              ? const Interval(AppConstants.fadeThroughSplit, 1, curve: Curves.easeOut)
              : const Interval(1 - AppConstants.fadeThroughSplit, 1, curve: Curves.easeIn),
        );

        Widget result = FadeTransition(opacity: opacity, child: child);
        if (isIncoming && !reduceMotion) {
          result = ScaleTransition(
            scale: Tween(begin: AppConstants.fadeThroughStartScale, end: AppConstants.scaleFull).animate(opacity),
            alignment: Alignment.topCenter,
            child: _Sharpen(progress: opacity, child: result),
          );
        }
        return result;
      },
      child: KeyedSubtree(key: current, child: child),
    );
  }
}

/// Rises into place and loses its blur as [progress] reaches 1 (same widgets on every frame).
class _Sharpen extends AnimatedWidget {
  final Widget child;

  const _Sharpen({required Animation<double> progress, required this.child}) : super(listenable: progress);

  @override
  Widget build(BuildContext context) {
    final rest = 1 - (listenable as Animation<double>).value;
    final blur = AppConstants.fadeThroughBlur * rest;

    return ImageFiltered(
      enabled: blur > AppConstants.blurVisible,
      imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      child: Transform.translate(offset: Offset(0, AppConstants.fadeThroughRise * rest), child: child),
    );
  }
}
