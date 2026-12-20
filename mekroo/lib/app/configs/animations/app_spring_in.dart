import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';

/// Pops a child in with a soft spring (grows past its size, settles back),
/// once, after [delay] and [index] staggers.
class AppSpringIn extends StatefulWidget {
  final Widget child;
  final int index;
  final Duration delay;
  final Alignment alignment;

  const AppSpringIn({
    super.key,
    required this.child,
    this.index = 0,
    this.delay = Duration.zero,
    this.alignment = Alignment.center,
  });

  @override
  State<AppSpringIn> createState() => _AppSpringInState();
}

class _AppSpringInState extends State<AppSpringIn> with SingleTickerProviderStateMixin {
  static const Duration _duration = Duration(milliseconds: AppConstants.duration800);
  late final Duration _wait = widget.delay + Duration(milliseconds: AppConstants.listStaggerDelay * 2 * widget.index);
  late final AnimationController _controller = AnimationController(vsync: this, duration: _wait + _duration);
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(_wait.inMicroseconds / (_wait + _duration).inMicroseconds, 1),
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

  /// Underdamped spring from 0 to 1.
  static double _spring(double t) {
    if (t >= 1) return 1;
    return 1 - math.exp(-6.5 * t) * math.cos(2 * math.pi * 1.2 * t);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      child: widget.child,
      builder: (context, child) {
        final value = _progress.value;
        return Opacity(
          opacity: (value * 4).clamp(0.0, 1.0),
          child: Transform.scale(scale: _spring(value), alignment: widget.alignment, child: child),
        );
      },
    );
  }
}
