import 'package:flutter_test/flutter_test.dart';
import 'package:mekroo/app/configs/animations/app_drive_motion.dart';

void main() {
  const motion = AppDriveMotion(
    distance: 380,
    driveDuration: Duration(milliseconds: 2000),
    settleDuration: Duration(milliseconds: 700),
  );

  Duration ms(num value) => Duration(microseconds: (value * 1000).round());

  test('starts at the full distance and parks exactly at the end of the drive', () {
    expect(motion.frameAt(Duration.zero).remaining, 380);
    expect(motion.frameAt(ms(2000)).remaining, 0);
    expect(motion.frameAt(ms(2700)).remaining, 0);
  });

  test('never moves backwards and keeps a continuous speed (no jump when braking starts)', () {
    var previous = motion.frameAt(Duration.zero).remaining;
    var previousSpeed = double.nan;
    for (var t = 1.0; t <= 2000; t += 1) {
      final remaining = motion.frameAt(ms(t)).remaining;
      final speed = previous - remaining;
      expect(remaining, lessThanOrEqualTo(previous));
      if (!previousSpeed.isNaN) expect((speed - previousSpeed).abs(), lessThan(0.01));
      previous = remaining;
      previousSpeed = speed;
    }
  });

  test('the body only pitches under braking, then settles back to rest', () {
    expect(motion.frameAt(ms(300)).pitch, 0); // cruising
    expect(motion.frameAt(ms(1500)).pitch, greaterThan(0)); // braking: nose dips
    expect(motion.frameAt(ms(2000 + 700)).pitch.abs(), lessThan(1e-9));
  });

  test('road vibration exists only while moving', () {
    final moving = List.generate(40, (i) => motion.frameAt(ms(100 + i * 7)).vibration.abs()).reduce((a, b) => a > b ? a : b);
    expect(moving, greaterThan(0));
    expect(motion.frameAt(ms(2300)).vibration, 0);
  });

  test('offset follows the drive axis (up and to the right for 30 degrees)', () {
    final offset = motion.frameAt(Duration.zero).offsetAlong(30);
    expect(offset.dx, closeTo(329.09, 0.01));
    expect(offset.dy, closeTo(-190.0, 0.01));
    expect(AppDriveFrame.parked.offsetAlong(30).distance, 0);
  });
}
