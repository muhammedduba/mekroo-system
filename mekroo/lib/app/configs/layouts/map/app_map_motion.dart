import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/animation.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo/app/configs/enums/app_map_marker_style_enum.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';

import 'app_map_scene.dart';

/// Timings and sizes of the map motion (milliseconds, logical pixels).
abstract class AppMapMotionSpec {
  /// Old route rolling back into its start before the new one is drawn.
  static const double retractDuration = 320;

  /// Pause before drawing, so the camera has started to move.
  static const double drawDelay = 140;
  static const double drawMinDuration = 1000;
  static const double drawMaxDuration = 1700;
  static const double drawPerLine = 180;

  /// Markers popping (spring) and leaving.
  static const double popDuration = 560;
  static const double exitDuration = 220;
  static const double exploreStagger = 70;

  /// Pin falling on its place and bouncing.
  static const double dropDuration = 720;
  static const double dropHeight = 38;

  /// Rings spreading from a point (radius from, to).
  static const double rippleDuration = 900;
  static const double rippleFrom = 10;
  static const double rippleTo = 34;
  static const double userRippleDuration = 1400;
  static const double userRippleTo = 48;
  static const int userRipples = 3;
  static const double userRippleGap = 450;

  /// Glowing head that draws the route, and its tail.
  static const double cometGlow = 15;
  static const double cometCore = 4.5;
  static const int cometTail = 5;
  static const double cometTailStep = 0.022;

  /// "Microbus" light travelling the route once it is drawn.
  static const double travelDelay = 450;
  static const double travelDuration = 2400;
  static const double travelGap = 350;
  static const int travelPasses = 2;
}

/// A marker as drawn on one frame.
class AppMapMarkerFrame {
  final AppMapMarker marker;
  final double scale;
  final double opacity;

  /// Pixels above its point (a falling pin), negative is up.
  final double lift;

  const AppMapMarkerFrame(this.marker, {this.scale = 1, this.opacity = 1, this.lift = 0});
}

/// A circle drawn over the route: ring (ripple) or glowing dot (comet, traveller).
class AppMapEffect {
  final LatLng point;
  final Color color;
  final double radius;
  final double fillOpacity;
  final double strokeOpacity;
  final double strokeWidth;
  final Color strokeColor;
  final double blur;

  const AppMapEffect({
    required this.point,
    required this.color,
    required this.radius,
    this.fillOpacity = 0,
    this.strokeOpacity = 0,
    this.strokeWidth = 0,
    Color? strokeColor,
    this.blur = 0,
  }) : strokeColor = strokeColor ?? color;
}

/// What the map shows at one instant of a transition.
class AppMapFrame {
  final List<AppMapLine> lines;
  final List<AppMapMarkerFrame> markers;
  final List<AppMapEffect> effects;

  /// Lines or markers still moving (their sources need a new write).
  final bool linesMoving;
  final bool markersMoving;

  /// Last frame: everything rests on the target scene.
  final bool isDone;

  const AppMapFrame({
    required this.lines,
    required this.markers,
    required this.effects,
    required this.linesMoving,
    required this.markersMoving,
    required this.isDone,
  });
}

/// Choreography between two scenes of the map, free of any map SDK.
///
/// * The old route rolls back into its start while the new one is drawn from
///   the origin by a glowing comet, line after line, in each line's color.
/// * Each station pops (spring) the moment the comet reaches it, with a ring
///   spreading in the line color; the destination pin falls from above and
///   bounces when the drawing arrives.
/// * The user location grows in with three soft sonar rings.
/// * Once drawn, a small light rides the whole route twice, like the microbus
///   leaving the first station, then everything rests.
///
/// Times are milliseconds since [transition] was called.
class AppMapMotion {
  _Route? _outgoing;
  _Route? _incoming;
  double _drawStart = 0;
  double _drawDuration = 0;
  List<AppMapLine> _target = const [];

  final List<_MarkerMotion> _markers = [];
  final List<_Ripple> _ripples = [];
  double _end = 0;

  /// Starts moving from [from] (what is on the map now) to [to].
  void transition(AppMapScene from, AppMapScene to) {
    _markers.clear();
    _ripples.clear();
    _target = to.lines;
    _outgoing = null;
    _incoming = null;
    _end = 0;

    final linesChanged = !_sameLines(from.lines, to.lines);
    if (linesChanged && from.lines.isNotEmpty) _outgoing = _Route(from.lines);

    if (linesChanged && to.lines.isNotEmpty) {
      _incoming = _Route(to.lines);
      _drawStart = (_outgoing == null ? 0 : AppMapMotionSpec.retractDuration * 0.55) + AppMapMotionSpec.drawDelay;
      _drawDuration = (AppMapMotionSpec.drawMinDuration + AppMapMotionSpec.drawPerLine * to.lines.length).clamp(
        AppMapMotionSpec.drawMinDuration,
        AppMapMotionSpec.drawMaxDuration,
      );
      _end = math.max(_end, _travelEnd);
    }
    if (_outgoing != null) _end = math.max(_end, AppMapMotionSpec.retractDuration);

    // Markers: kept ones rest, new ones arrive, old ones leave.
    var exploreOrder = 0;
    for (final marker in to.markers) {
      if (from.markers.contains(marker)) {
        _markers.add(_MarkerMotion(marker, _MarkerMove.rest, 0));
        continue;
      }

      final start = _incoming == null
          ? AppMapMotionSpec.exploreStagger * exploreOrder++
          : _drawStart + _drawDuration * _timeOfFraction(_incoming!.fractionOf(marker.point));
      _markers.add(_MarkerMotion(marker, _MarkerMove.enter, start));
      _addRipples(marker, start);
      _end = math.max(_end, start + _enterDuration(marker));
    }
    for (final marker in from.markers) {
      if (to.markers.contains(marker)) continue;
      _markers.add(_MarkerMotion(marker, _MarkerMove.exit, 0));
      _end = math.max(_end, AppMapMotionSpec.exitDuration);
    }
    for (final ripple in _ripples) {
      _end = math.max(_end, ripple.start + ripple.duration);
    }
  }

  AppMapFrame frameAt(double time) {
    final isDone = time >= _end;
    if (isDone) {
      return AppMapFrame(
        lines: _target,
        markers: [
          for (final motion in _markers)
            if (motion.move != _MarkerMove.exit) AppMapMarkerFrame(motion.marker),
        ],
        effects: const [],
        linesMoving: false,
        markersMoving: false,
        isDone: true,
      );
    }

    final effects = <AppMapEffect>[];
    final lines = <AppMapLine>[];

    // Old route rolls back.
    final outgoing = _outgoing;
    final retract = (time / AppMapMotionSpec.retractDuration).clamp(0.0, 1.0);
    if (outgoing != null && retract < 1) {
      lines.addAll(outgoing.drawnUpTo(outgoing.length * (1 - Curves.easeInCubic.transform(retract))));
    }

    // New route is drawn by the comet, then a light rides it.
    final incoming = _incoming;
    var linesMoving = outgoing != null && retract < 1;
    if (incoming != null) {
      final draw = ((time - _drawStart) / _drawDuration).clamp(0.0, 1.0);
      final drawn = incoming.length * _drawCurve.transform(draw);
      lines.addAll(draw >= 1 ? _target : incoming.drawnUpTo(drawn));
      linesMoving = linesMoving || draw < 1;

      if (draw > 0 && draw < 1) _addComet(effects, incoming, drawn);
      _addTraveller(effects, incoming, time);
    } else if (_outgoing == null) {
      lines.addAll(_target);
    }

    // Rings under the markers.
    for (final ripple in _ripples) {
      final effect = ripple.at(time);
      if (effect != null) effects.add(effect);
    }

    var markersMoving = false;
    final markers = <AppMapMarkerFrame>[];
    for (final motion in _markers) {
      final frame = motion.at(time);
      if (frame != null) markers.add(frame);
      markersMoving = markersMoving || motion.isMoving(time);
    }

    return AppMapFrame(
      lines: lines,
      markers: markers,
      effects: effects,
      linesMoving: linesMoving,
      markersMoving: markersMoving,
      isDone: false,
    );
  }

  //region Choreography
  static const Curve _drawCurve = Curves.easeInOutCubic;

  double get _travelEnd {
    final passes = AppMapMotionSpec.travelPasses;
    return _drawStart +
        _drawDuration +
        AppMapMotionSpec.travelDelay +
        passes * AppMapMotionSpec.travelDuration +
        (passes - 1) * AppMapMotionSpec.travelGap;
  }

  /// Share of the draw time at which the comet reaches [fraction] of the route.
  static double _timeOfFraction(double fraction) {
    var low = 0.0;
    var high = 1.0;
    for (var step = 0; step < 24; step++) {
      final middle = (low + high) / 2;
      if (_drawCurve.transform(middle) < fraction) {
        low = middle;
      } else {
        high = middle;
      }
    }
    return high;
  }

  double _enterDuration(AppMapMarker marker) {
    return marker.style == AppMapMarkerStyleEnum.pin ? AppMapMotionSpec.dropDuration : AppMapMotionSpec.popDuration;
  }

  void _addRipples(AppMapMarker marker, double start) {
    switch (marker.style) {
      case AppMapMarkerStyleEnum.userLocation:
        for (var ring = 0; ring < AppMapMotionSpec.userRipples; ring++) {
          _ripples.add(
            _Ripple(
              point: marker.point,
              color: marker.color,
              start: start + ring * AppMapMotionSpec.userRippleGap,
              duration: AppMapMotionSpec.userRippleDuration,
              to: AppMapMotionSpec.userRippleTo,
            ),
          );
        }
      case AppMapMarkerStyleEnum.pin:
        // When the pin first touches the ground.
        _ripples.add(
          _Ripple(
            point: marker.point,
            color: marker.color,
            start: start + AppMapMotionSpec.dropDuration * _pinImpact,
            duration: AppMapMotionSpec.rippleDuration,
            to: AppMapMotionSpec.rippleTo,
          ),
        );
      case AppMapMarkerStyleEnum.station || AppMapMarkerStyleEnum.origin:
        _ripples.add(
          _Ripple(
            point: marker.point,
            color: marker.color,
            start: start,
            duration: AppMapMotionSpec.rippleDuration,
            to: AppMapMotionSpec.rippleTo,
          ),
        );
    }
  }

  void _addComet(List<AppMapEffect> effects, _Route route, double drawn) {
    final color = route.colorAt(drawn);

    // Tail first: fading dots behind the head.
    for (var dot = AppMapMotionSpec.cometTail; dot >= 1; dot--) {
      final behind = drawn - route.length * AppMapMotionSpec.cometTailStep * dot;
      if (behind <= 0) continue;
      final fade = 1 - dot / (AppMapMotionSpec.cometTail + 1);
      effects.add(
        AppMapEffect(
          point: route.pointAt(behind),
          color: color,
          radius: AppMapMotionSpec.cometCore * (0.5 + fade * 0.6),
          fillOpacity: 0.55 * fade,
          blur: 0.4,
        ),
      );
    }
    effects
      ..add(
        AppMapEffect(
          point: route.pointAt(drawn),
          color: color,
          radius: AppMapMotionSpec.cometGlow,
          fillOpacity: 0.32,
          blur: 0.9,
        ),
      )
      ..add(
        AppMapEffect(
          point: route.pointAt(drawn),
          color: AppColors.white,
          radius: AppMapMotionSpec.cometCore,
          fillOpacity: 1,
          strokeWidth: 2.5,
          strokeOpacity: 1,
          strokeColor: color,
        ),
      );
  }

  void _addTraveller(List<AppMapEffect> effects, _Route route, double time) {
    var start = _drawStart + _drawDuration + AppMapMotionSpec.travelDelay;
    for (var pass = 0; pass < AppMapMotionSpec.travelPasses; pass++) {
      final progress = (time - start) / AppMapMotionSpec.travelDuration;
      if (progress > 0 && progress < 1) {
        final distance = route.length * Curves.easeInOutSine.transform(progress);
        final color = route.colorAt(distance);
        // Fades in at the start, out at the end.
        final light = math.sin(math.pi * progress).clamp(0.0, 1.0);
        effects
          ..add(
            AppMapEffect(
              point: route.pointAt(distance),
              color: color,
              radius: AppMapMotionSpec.cometGlow * 0.8,
              fillOpacity: 0.3 * light,
              blur: 0.8,
            ),
          )
          ..add(
            AppMapEffect(
              point: route.pointAt(distance),
              color: AppColors.white,
              radius: AppMapMotionSpec.cometCore * 0.9,
              fillOpacity: light,
              strokeWidth: 2.5,
              strokeOpacity: light,
              strokeColor: color,
            ),
          );
        return;
      }
      start += AppMapMotionSpec.travelDuration + AppMapMotionSpec.travelGap;
    }
  }

  //endregion Choreography

  static bool _sameLines(List<AppMapLine> a, List<AppMapLine> b) {
    if (a.length != b.length) return false;
    for (var index = 0; index < a.length; index++) {
      if (a[index] != b[index]) return false;
    }
    return true;
  }
}

/// Share of the drop at which the pin first touches its point (bounceOut).
const double _pinImpact = 1 / 2.75;

enum _MarkerMove { rest, enter, exit }

class _MarkerMotion {
  final AppMapMarker marker;
  final _MarkerMove move;
  final double start;

  _MarkerMotion(this.marker, this.move, this.start);

  bool get _isPin => marker.style == AppMapMarkerStyleEnum.pin;

  double get _duration => switch (move) {
    _MarkerMove.rest => 0,
    _MarkerMove.exit => AppMapMotionSpec.exitDuration,
    _MarkerMove.enter => _isPin ? AppMapMotionSpec.dropDuration : AppMapMotionSpec.popDuration,
  };

  bool isMoving(double time) => move != _MarkerMove.rest && time < start + _duration;

  /// Null while it is not on the map (waiting for the comet, or gone).
  AppMapMarkerFrame? at(double time) {
    if (move == _MarkerMove.rest) return AppMapMarkerFrame(marker);

    final progress = ((time - start) / _duration).clamp(0.0, 1.0);
    if (move == _MarkerMove.exit) {
      if (progress >= 1) return null;
      final out = Curves.easeInCubic.transform(progress);
      return AppMapMarkerFrame(marker, scale: 1 - 0.6 * out, opacity: 1 - out);
    }

    if (time < start) return null;
    if (_isPin) {
      // Falls from above, bounces on its point, grows from a seed while falling.
      final fall = Curves.bounceOut.transform(progress);
      final grow = Curves.easeOutBack.transform((progress / _pinImpact).clamp(0.0, 1.0));
      return AppMapMarkerFrame(
        marker,
        scale: 0.55 + 0.45 * grow,
        opacity: (progress * 5).clamp(0.0, 1.0),
        lift: -AppMapMotionSpec.dropHeight * (1 - fall),
      );
    }
    return AppMapMarkerFrame(marker, scale: _spring(progress), opacity: (progress * 4).clamp(0.0, 1.0));
  }

  /// Underdamped spring from 0 to 1: overshoots a little, settles softly.
  static double _spring(double t) {
    if (t >= 1) return 1;
    return 1 - math.exp(-6 * t) * math.cos(2 * math.pi * 1.15 * t);
  }
}

class _Ripple {
  final LatLng point;
  final Color color;
  final double start;
  final double duration;
  final double to;

  _Ripple({required this.point, required this.color, required this.start, required this.duration, required this.to});

  AppMapEffect? at(double time) {
    final progress = (time - start) / duration;
    if (progress <= 0 || progress >= 1) return null;

    final spread = Curves.easeOutCubic.transform(progress);
    final fade = 1 - Curves.easeIn.transform(progress);
    return AppMapEffect(
      point: point,
      color: color,
      radius: lerpDouble(AppMapMotionSpec.rippleFrom, to, spread)!,
      fillOpacity: 0.12 * fade,
      strokeWidth: 2,
      strokeOpacity: 0.7 * fade,
    );
  }
}

/// Lines of a route as one continuous path, measured on the ground.
class _Route {
  final List<AppMapLine> lines;
  final List<List<LatLng>> _points = [];
  final List<List<double>> _cumulative = [];
  final List<double> _starts = [];
  double length = 0;

  _Route(this.lines) {
    for (final line in lines) {
      final cumulative = <double>[0];
      for (var index = 1; index < line.points.length; index++) {
        cumulative.add(cumulative.last + _distance(line.points[index - 1], line.points[index]));
      }
      _points.add(line.points);
      _cumulative.add(cumulative);
      _starts.add(length);
      length += cumulative.last;
    }
  }

  /// Lines cut where the comet is, [distance] from the route start.
  List<AppMapLine> drawnUpTo(double distance) {
    final result = <AppMapLine>[];
    for (var index = 0; index < lines.length; index++) {
      final local = distance - _starts[index];
      if (local <= 0) break;

      final points = _points[index];
      final cumulative = _cumulative[index];
      if (points.length < 2) continue;

      if (local >= cumulative.last) {
        result.add(lines[index]);
        continue;
      }
      final cut = <LatLng>[points.first];
      for (var vertex = 1; vertex < points.length; vertex++) {
        if (cumulative[vertex] < local) {
          cut.add(points[vertex]);
        } else {
          cut.add(_lerp(points[vertex - 1], points[vertex], _segmentShare(cumulative, vertex, local)));
          break;
        }
      }
      result.add(AppMapLine(points: cut, color: lines[index].color, isDotted: lines[index].isDotted));
    }
    return result;
  }

  LatLng pointAt(double distance) {
    final index = _lineAt(distance);
    final points = _points[index];
    final cumulative = _cumulative[index];
    final local = (distance - _starts[index]).clamp(0.0, cumulative.last);

    for (var vertex = 1; vertex < points.length; vertex++) {
      if (cumulative[vertex] >= local) {
        return _lerp(points[vertex - 1], points[vertex], _segmentShare(cumulative, vertex, local));
      }
    }
    return points.isEmpty ? const LatLng(0, 0) : points.last;
  }

  Color colorAt(double distance) => lines[_lineAt(distance)].color;

  /// Share of the route at the vertex closest to [point].
  double fractionOf(LatLng point) {
    if (length == 0) return 0;
    var best = double.infinity;
    var fraction = 0.0;
    for (var index = 0; index < lines.length; index++) {
      for (var vertex = 0; vertex < _points[index].length; vertex++) {
        final gap = _distance(_points[index][vertex], point);
        if (gap < best) {
          best = gap;
          fraction = (_starts[index] + _cumulative[index][vertex]) / length;
        }
      }
    }
    return fraction.clamp(0.0, 1.0);
  }

  int _lineAt(double distance) {
    for (var index = lines.length - 1; index > 0; index--) {
      if (distance >= _starts[index] && _cumulative[index].last > 0) return index;
    }
    return 0;
  }

  static double _segmentShare(List<double> cumulative, int vertex, double local) {
    final segment = cumulative[vertex] - cumulative[vertex - 1];
    return segment == 0 ? 1 : (local - cumulative[vertex - 1]) / segment;
  }

  static LatLng _lerp(LatLng a, LatLng b, double t) {
    return LatLng(lerpDouble(a.latitude, b.latitude, t)!, lerpDouble(a.longitude, b.longitude, t)!);
  }

  /// Flat-earth distance in degrees of latitude: enough inside a city.
  static double _distance(LatLng a, LatLng b) {
    final shrink = math.cos(a.latitude * math.pi / 180);
    final dx = (b.longitude - a.longitude) * shrink;
    final dy = b.latitude - a.latitude;
    return math.sqrt(dx * dx + dy * dy);
  }
}
