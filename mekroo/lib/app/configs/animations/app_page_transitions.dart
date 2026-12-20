import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';

/// iOS-like page motion for the whole app, set in the theme.
///
/// * The new page glides in from the reading side with a long, soft
///   deceleration (no hard stop), fading in.
/// * The page under it slides a little the other way, shrinks and dims, so the
///   new one feels laid on top of it (depth, like iOS sheets and pushes).
/// * Back runs the same motion in reverse, faster.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  /// Smooth deceleration close to the iOS spring.
  static const Curve curve = Cubic(0.2, 0.9, 0.1, 1.0);
  static const Curve reverseCurve = Cubic(0.4, 0.0, 0.8, 0.2);

  @override
  Duration get transitionDuration => const Duration(milliseconds: AppConstants.duration500);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: AppConstants.duration350);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final direction = isRtl ? -1.0 : 1.0;
    final enter = CurvedAnimation(parent: animation, curve: curve, reverseCurve: reverseCurve);
    final behind = CurvedAnimation(parent: secondaryAnimation, curve: curve, reverseCurve: reverseCurve);

    return AnimatedBuilder(
      animation: Listenable.merge([enter, behind]),
      child: child,
      builder: (context, child) {
        final inValue = enter.value;
        final behindValue = behind.value;
        final width = MediaQuery.sizeOf(context).width;

        // Same widgets on every frame (only values change), so the page is never rebuilt from scratch.
        return Stack(
          fit: StackFit.passthrough,
          children: [
            Transform.translate(
              offset: Offset(direction * ((1 - inValue) * 0.35 - behindValue * 0.12) * width, 0),
              child: Transform.scale(
                scale: 1 - 0.06 * behindValue,
                // No blur here: pages can hold the native map view, which filters do not reach.
                child: Opacity(opacity: Curves.easeOut.transform(inValue.clamp(0.0, 1.0)), child: child),
              ),
            ),
            // Under the new page: dimmed.
            IgnorePointer(
              child: ColoredBox(color: AppColors.black.withValues(alpha: AppConstants.opacity0_15 * behindValue)),
            ),
          ],
        );
      },
    );
  }
}

/// Screens opening over the map (search): rise and sharpen in place, as if
/// the search bar grew into the page.
abstract class AppRevealTransitions {
  static Widget rise(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final value = CurvedAnimation(
      parent: animation,
      curve: AppPageTransitionsBuilder.curve,
      reverseCurve: Curves.easeInCubic,
    );

    return AnimatedBuilder(
      animation: value,
      child: child,
      builder: (context, child) {
        final progress = value.value;
        final blur = (1 - progress) * 8;
        return ImageFiltered(
          enabled: blur > 0.2,
          imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Opacity(
            opacity: progress.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, -(1 - progress) * 18),
              child: Transform.scale(scale: 0.97 + 0.03 * progress, alignment: Alignment.topCenter, child: child),
            ),
          ),
        );
      },
    );
  }
}
