import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';

/// Brings a child in the way text appears in the Claude app: it fades in,
/// sharpens from a soft blur and settles from a small offset.
///
/// [index] staggers siblings ([AppConstants.listStaggerDelay] apart), [delay]
/// adds a fixed wait. Runs once, when first built; with reduced motion the
/// child is simply shown.
class AppBlurReveal extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration delay;
  final Duration duration;

  /// Where it comes from, in logical pixels (default: a little below).
  final Offset from;
  final double fromScale;
  final double blur;

  const AppBlurReveal({
    super.key,
    required this.child,
    this.index = 0,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: AppConstants.duration600),
    this.from = const Offset(0, 14),
    this.fromScale = 0.98,
    this.blur = 8,
  });

  @override
  State<AppBlurReveal> createState() => _AppBlurRevealState();
}

class _AppBlurRevealState extends State<AppBlurReveal> with SingleTickerProviderStateMixin {
  /// The wait is part of the timeline (no timer): it ends with the frames.
  late final Duration _wait =
      widget.delay +
      Duration(milliseconds: AppConstants.listStaggerDelay * math.min(widget.index, AppConstants.listStaggerMaxItems));
  late final AnimationController _controller = AnimationController(vsync: this, duration: _wait + widget.duration);
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      _wait.inMicroseconds / (_wait + widget.duration).inMicroseconds,
      1,
      curve: const Cubic(0.2, 0.9, 0.1, 1.0),
    ),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _controller.value = 1;
      return;
    }
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      child: widget.child,
      builder: (context, child) {
        final value = _progress.value;
        final rest = 1 - value;
        final blur = widget.blur * rest;

        // Same widgets on every frame, so the child keeps its state when the reveal ends.
        return ImageFiltered(
          enabled: blur > 0.2,
          imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Opacity(
            opacity: Curves.easeOut.transform(value.clamp(0.0, 1.0)),
            child: Transform.translate(
              offset: widget.from * rest,
              child: Transform.scale(scale: widget.fromScale + (1 - widget.fromScale) * value, child: child),
            ),
          ),
        );
      },
    );
  }
}
