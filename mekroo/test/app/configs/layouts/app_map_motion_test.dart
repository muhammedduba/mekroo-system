import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo/app/configs/enums/app_map_marker_style_enum.dart';
import 'package:mekroo/app/configs/layouts/map/app_map_motion.dart';
import 'package:mekroo/app/configs/layouts/map/app_map_scene.dart';

void main() {
  const origin = LatLng(36.20, 37.10);
  const transfer = LatLng(36.20, 37.12);
  const destination = LatLng(36.22, 37.12);
  const orange = Color(0xFFF7931E);
  const green = Color(0xFF27AE60);

  const station = AppMapMarker(point: transfer, style: AppMapMarkerStyleEnum.station, color: green);
  const pin = AppMapMarker(point: destination, style: AppMapMarkerStyleEnum.pin, color: Color(0xFFE5484D));
  const start = AppMapMarker(point: origin, style: AppMapMarkerStyleEnum.origin, color: orange);

  const route = AppMapScene(
    lines: [
      AppMapLine(points: [origin, transfer], color: orange),
      AppMapLine(points: [transfer, destination], color: green),
    ],
    markers: [station, start, pin],
  );

  AppMapMarkerFrame? frameOf(AppMapFrame frame, AppMapMarker marker) {
    for (final item in frame.markers) {
      if (item.marker == marker) return item;
    }
    return null;
  }

  test('a new route is drawn from its start by a comet, stations appear as it reaches them', () {
    final motion = AppMapMotion()..transition(AppMapScene.empty, route);

    final before = motion.frameAt(0);
    expect(before.lines, isEmpty, reason: 'Waits for the camera first');
    expect(frameOf(before, pin), isNull);

    // Middle of the drawing: the first line only, the comet at its head.
    final middle = motion.frameAt(AppMapMotionSpec.drawDelay + 600);
    expect(middle.linesMoving, isTrue);
    expect(middle.lines.first.points.first, origin);
    expect(middle.effects, isNotEmpty, reason: 'The comet');
    expect(frameOf(middle, start), isNotNull, reason: 'The start pops as the drawing leaves it');
    expect(frameOf(middle, pin), isNull, reason: 'The destination waits for the comet');

    final done = motion.frameAt(20000);
    expect(done.isDone, isTrue);
    expect(done.lines, route.lines);
    expect(done.effects, isEmpty);
    expect(done.markers.map((frame) => frame.marker), unorderedEquals(route.markers));
    expect(done.markers.every((frame) => frame.scale == 1 && frame.opacity == 1 && frame.lift == 0), isTrue);
  });

  test('the destination pin falls from above, then a light rides the drawn route', () {
    final motion = AppMapMotion()..transition(AppMapScene.empty, route);

    // Just after the comet reached the end.
    final end = AppMapMotionSpec.drawDelay + AppMapMotionSpec.drawMaxDuration;
    final falling = frameOf(motion.frameAt(end + 60), pin)!;
    expect(falling.lift, lessThan(0), reason: 'Above its point, falling');

    final riding = motion.frameAt(end + AppMapMotionSpec.travelDelay + AppMapMotionSpec.travelDuration / 2);
    expect(riding.lines, route.lines, reason: 'Fully drawn');
    expect(riding.effects, isNotEmpty, reason: 'The travelling light');
    expect(riding.isDone, isFalse);
  });

  test('closing the route rolls it back and the markers leave', () {
    final motion = AppMapMotion()..transition(route, AppMapScene.empty);

    final rolling = motion.frameAt(AppMapMotionSpec.retractDuration / 2);
    expect(rolling.lines, isNotEmpty);
    expect(frameOf(rolling, pin)?.opacity, lessThan(1));

    final done = motion.frameAt(AppMapMotionSpec.retractDuration + 1);
    expect(done.isDone, isTrue);
    expect(done.lines, isEmpty);
    expect(done.markers, isEmpty);
  });

  test('kept markers do not move, new ones pop with a spring', () {
    const user = AppMapMarker(point: origin, style: AppMapMarkerStyleEnum.userLocation, color: Color(0xFF2F80ED));
    const explore = AppMapScene(markers: [user]);
    final motion = AppMapMotion()..transition(explore, const AppMapScene(markers: [user, pin]));

    final frame = motion.frameAt(AppMapMotionSpec.exploreStagger);
    expect(frameOf(frame, user)!.scale, 1);
    expect(frameOf(frame, pin), isNotNull);

    // The user location arriving spreads sonar rings.
    final arriving = AppMapMotion()..transition(AppMapScene.empty, explore);
    expect(arriving.frameAt(300).effects, isNotEmpty);
    final scales = [
      for (var time = 0.0; time < AppMapMotionSpec.popDuration; time += 20)
        frameOf(arriving.frameAt(time), user)!.scale,
    ];
    expect(scales.reduce((a, b) => a > b ? a : b), greaterThan(1), reason: 'Overshoots like a spring');
  });
}
