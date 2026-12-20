import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';

import 'app_drive_motion.dart';

/// Drives a vehicle picture in from the side and parks it, with the same
/// physics as the splash van: cruise, brake, the body dips its nose and
/// rocks back on its suspension.
///
/// The vans of the app face left, so they arrive from the right.
class AppDriveIn extends StatefulWidget {
  final Widget child;

  /// Design units travelled before parking.
  final double distance;
  final Duration delay;
  final Duration driveDuration;
  final Duration settleDuration;

  const AppDriveIn({
    super.key,
    required this.child,
    this.distance = 320,
    this.delay = Duration.zero,
    this.driveDuration = const Duration(milliseconds: AppConstants.duration1000),
    this.settleDuration = const Duration(milliseconds: AppConstants.duration800),
  });

  @override
  State<AppDriveIn> createState() => _AppDriveInState();
}

class _AppDriveInState extends State<AppDriveIn> with SingleTickerProviderStateMixin {
  late final AppDriveMotion _motion = AppDriveMotion(
    distance: widget.distance,
    driveDuration: widget.driveDuration,
    settleDuration: widget.settleDuration,
    vibrationAmplitude: 0.5,
    brakePitch: 0.012,
  );
  late final Duration _total = widget.delay + _motion.totalDuration;
  late final AnimationController _controller = AnimationController(vsync: this, duration: _total);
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
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        // Waits off screen during the delay (frameAt of a negative time).
        final frame = _controller.value >= 1
            ? AppDriveFrame.parked
            : _motion.frameAt(_total * _controller.value - widget.delay);

        return Transform.translate(
          offset: Offset(frame.remaining.w, frame.vibration.w),
          child: Transform(
            // The rear (right side) stays down while the nose dips.
            alignment: Alignment.centerRight,
            transform: Matrix4.identity()..setEntry(1, 0, -frame.pitch),
            child: child,
          ),
        );
      },
    );
  }
}
