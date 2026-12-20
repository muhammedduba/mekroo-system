import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

import 'app_map_scene.dart';

/// The route reveal of the map: when another route is shown, a comet draws its line from the origin,
/// each pin springs in the moment the comet reaches it, then a light rides the whole route once.
///
/// Pure timeline (milliseconds since the start), so the map only asks where things are at a time.
/// A route being edited (moved, added or removed points) is not revealed again.
class AppMapReveal {
  AppMapReveal(List<AppMapPoint> points) : _path = [for (final point in points) point.point] {
    for (var index = 1; index < _path.length; index++) {
      _cumulative.add(_cumulative.last + _distance(_path[index - 1], _path[index]));
    }
    drawDuration = (AppConstants.mapRevealDrawMin + AppConstants.mapRevealDrawPerPoint * _path.length)
        .clamp(AppConstants.mapRevealDrawMin, AppConstants.mapRevealDrawMax)
        .toDouble();
  }

  final List<LatLng> _path;
  final List<double> _cumulative = [0];
  late final double drawDuration;

  static const Curve _drawCurve = Curves.easeInOutCubic;

  double get _length => _cumulative.last;

  double get _drawEnd => AppConstants.mapRevealDelay + drawDuration;

  double get _travelStart => _drawEnd + AppConstants.mapRevealTravelDelay;

  /// Whole timeline, the last pin's spring included.
  Duration get duration {
    final end = math.max(
      _travelStart + (_path.length < 2 ? 0 : AppConstants.mapRevealTravelDuration),
      _drawEnd + AppConstants.mapRevealPinDuration,
    );
    return Duration(milliseconds: end.ceil());
  }

  /// Should the change from [before] to [after] be revealed: another route (no point in common), not an edit.
  static bool isNewRoute(AppMapScene before, AppMapScene after) {
    if (after.points.isEmpty) return false;
    final ids = {for (final point in before.points) point.id};
    return after.points.every((point) => !ids.contains(point.id));
  }

  /// When the pin [index] starts its spring (ms).
  double pinStart(int index) {
    final fraction = _length == 0 ? index / math.max(1, _path.length - 1) : _cumulative[index] / _length;
    return AppConstants.mapRevealDelay + drawDuration * _timeOf(fraction);
  }

  /// The pin size share at [time]: 0 before its start, a spring to 1 after.
  double pinScale(int index, double time) {
    final progress = (time - pinStart(index)) / AppConstants.mapRevealPinDuration;
    if (progress <= 0) return 0;
    if (progress >= 1) return 1;
    return 1 -
        math.exp(-AppConstants.springDamping * progress) *
            math.cos(2 * math.pi * AppConstants.springFrequency * progress);
  }

  /// The drawn part of the line at [time] (null once it is complete).
  List<LatLng>? drawnLine(double time) {
    final progress = (time - AppConstants.mapRevealDelay) / drawDuration;
    if (progress >= 1) return null;
    if (progress <= 0) return const [];
    return _upTo(_length * _drawCurve.transform(progress));
  }

  /// Glowing dots drawn over the line at [time]: the comet while drawing, then the travelling light.
  List<AppMapGlow> glows(double time) {
    if (_path.length < 2 || _length == 0) return const [];

    final draw = (time - AppConstants.mapRevealDelay) / drawDuration;
    if (draw > 0 && draw < 1) {
      final head = _length * _drawCurve.transform(draw);
      return [
        for (var dot = AppConstants.mapRevealCometTail; dot >= 1; dot--)
          if (head - _length * AppConstants.mapRevealCometTailStep * dot > 0)
            AppMapGlow(
              point: _at(head - _length * AppConstants.mapRevealCometTailStep * dot),
              opacity: AppConstants.opacity01 - dot / (AppConstants.mapRevealCometTail + 1),
              isTail: true,
            ),
        AppMapGlow(point: _at(head)),
      ];
    }

    final travel = (time - _travelStart) / AppConstants.mapRevealTravelDuration;
    if (travel > 0 && travel < 1) {
      return [
        AppMapGlow(point: _at(_length * Curves.easeInOutSine.transform(travel)), opacity: math.sin(math.pi * travel)),
      ];
    }
    return const [];
  }

  /// Share of the draw time when the comet reaches [fraction] of the line.
  static double _timeOf(double fraction) {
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

  List<LatLng> _upTo(double distance) {
    final result = [_path.first];
    for (var index = 1; index < _path.length; index++) {
      if (_cumulative[index] <= distance) {
        result.add(_path[index]);
      } else {
        result.add(_lerp(index, distance));
        break;
      }
    }
    return result;
  }

  LatLng _at(double distance) {
    for (var index = 1; index < _path.length; index++) {
      if (_cumulative[index] >= distance) return _lerp(index, distance);
    }
    return _path.last;
  }

  LatLng _lerp(int index, double distance) {
    final segment = _cumulative[index] - _cumulative[index - 1];
    final t = segment == 0 ? 1.0 : (distance - _cumulative[index - 1]) / segment;
    final a = _path[index - 1];
    final b = _path[index];
    return LatLng(lerpDouble(a.latitude, b.latitude, t)!, lerpDouble(a.longitude, b.longitude, t)!);
  }

  /// Flat-earth distance in degrees: enough inside a city.
  static double _distance(LatLng a, LatLng b) {
    final dx = (b.longitude - a.longitude) * math.cos(a.latitude * math.pi / 180);
    final dy = b.latitude - a.latitude;
    return math.sqrt(dx * dx + dy * dy);
  }
}

/// A glowing dot over the route line.
class AppMapGlow {
  final LatLng point;
  final double opacity;

  /// A fading dot of the comet tail (smaller, no white core).
  final bool isTail;

  const AppMapGlow({required this.point, this.opacity = 1, this.isTail = false});
}

/// The comet head or the travelling light: a soft halo in the route color around a white core.
class AppMapGlowLayout extends StatelessWidget {
  final Color color;
  final AppMapGlow glow;

  const AppMapGlowLayout({super.key, required this.color, required this.glow});

  static const double size = AppDimensions.mapCometGlow;

  @override
  Widget build(BuildContext context) {
    final core = glow.isTail ? AppDimensions.mapCometCore * 0.6 : AppDimensions.mapCometCore;

    return IgnorePointer(
      child: Opacity(
        opacity: glow.opacity.clamp(0.0, 1.0),
        child: Center(
          child: Container(
            width: core,
            height: core,
            decoration: BoxDecoration(
              color: glow.isTail ? color : AppColors.white,
              shape: BoxShape.circle,
              border: glow.isTail ? null : Border.all(color: color, width: AppDimensions.mapCometCoreBorder),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: AppConstants.opacityGlow),
                  blurRadius: AppDimensions.mapCometBlur,
                  spreadRadius: glow.isTail ? 0 : core / 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A pin at [scale] of its size (its spring in), around its center; at 1 it is the plain pin.
class AppMapPinEntranceLayout extends StatelessWidget {
  final double scale;
  final Widget child;

  const AppMapPinEntranceLayout({super.key, required this.scale, required this.child});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: (scale * 4).clamp(AppConstants.opacity00, AppConstants.opacity01),
      child: Transform.scale(scale: scale, child: child),
    );
  }
}
