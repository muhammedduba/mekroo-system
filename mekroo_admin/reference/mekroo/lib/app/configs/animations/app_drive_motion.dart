import 'dart:math';
import 'dart:ui';

/// Physically based motion of a vehicle that drives in along a straight axis and parks.
///
/// Timeline:
/// 1. Cruise at a constant speed.
/// 2. Brake with a constant deceleration until it stops (speed stays continuous).
/// 3. The body, which leaned forward while braking, rebounds on its suspension and settles.
///
/// The model is pure: [frameAt] only depends on the elapsed time, so any animation
/// controller can drive it and it is fully unit-testable.
/// Distances are in design units, scale them in the view.
class AppDriveMotion {
  /// Distance travelled before stopping.
  final double distance;
  final Duration driveDuration;
  final Duration settleDuration;

  /// Share of [driveDuration] spent cruising before braking, in [0, 1).
  final double cruiseRatio;

  /// Body pitch (vertical shear) reached under braking, positive dips the nose.
  final double brakePitch;

  /// Time (seconds) for the body to lean into the braking.
  final double pitchResponse;

  /// Suspension rebound after stopping: frequency (Hz) and decay (1/s).
  final double reboundFrequency;
  final double reboundDecay;

  /// Road vibration at cruise speed (design units) and its frequency (Hz).
  final double vibrationAmplitude;
  final double vibrationFrequency;

  const AppDriveMotion({
    required this.distance,
    required this.driveDuration,
    required this.settleDuration,
    this.cruiseRatio = 0.3,
    this.brakePitch = 0.005,
    this.pitchResponse = 0.15,
    this.reboundFrequency = 1.8,
    this.reboundDecay = 4.0,
    this.vibrationAmplitude = 0.35,
    this.vibrationFrequency = 12.0,
  }) : assert(cruiseRatio >= 0 && cruiseRatio < 1);

  Duration get totalDuration => driveDuration + settleDuration;

  AppDriveFrame frameAt(Duration elapsed) {
    final time = _seconds(elapsed);
    if (time <= 0) {
      return AppDriveFrame(remaining: distance, pitch: 0, vibration: 0);
    }

    final drive = _seconds(driveDuration);
    final cruise = drive * cruiseRatio;
    final brake = drive - cruise;
    final cruiseSpeed = distance / (cruise + brake / 2);

    if (time < drive) {
      final braking = max(0.0, time - cruise);
      final travelled = cruiseSpeed * min(time, cruise) + cruiseSpeed * braking - cruiseSpeed * braking * braking / (2 * brake);
      final speedRatio = 1 - braking / brake;

      return AppDriveFrame(
        remaining: max(0.0, distance - travelled),
        pitch: _brakingPitch(braking),
        vibration: vibrationAmplitude * speedRatio * _roadNoise(time),
      );
    }

    final settle = _seconds(settleDuration);
    final sinceStop = min(time - drive, settle);
    final envelope = settle == 0 ? 0.0 : exp(-reboundDecay * sinceStop) * (1 - sinceStop / settle);

    return AppDriveFrame(
      remaining: 0,
      pitch: _brakingPitch(brake) * envelope * cos(2 * pi * reboundFrequency * sinceStop),
      vibration: 0,
    );
  }

  double _brakingPitch(double braking) {
    return braking <= 0 ? 0 : brakePitch * (1 - exp(-braking / pitchResponse));
  }

  double _roadNoise(double time) {
    return 0.6 * sin(2 * pi * vibrationFrequency * time) + 0.4 * sin(2 * pi * vibrationFrequency * 1.73 * time + 1.3);
  }

  double _seconds(Duration duration) => duration.inMicroseconds / Duration.microsecondsPerSecond;
}

class AppDriveFrame {
  /// Distance still to travel before the parking position, along the drive axis.
  final double remaining;

  /// Vertical shear of the body (positive dips the nose).
  final double pitch;

  /// Vertical body offset caused by the road.
  final double vibration;

  const AppDriveFrame({
    required this.remaining,
    required this.pitch,
    required this.vibration,
  });

  static const AppDriveFrame parked = AppDriveFrame(remaining: 0, pitch: 0, vibration: 0);

  /// Offset from the parking position for a drive axis rising [angle] degrees to the right.
  Offset offsetAlong(double angle) {
    final radians = angle * pi / 180;
    return Offset(remaining * cos(radians), -remaining * sin(radians));
  }
}
