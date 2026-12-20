import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/enums/app_map_marker_style_enum.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';

import 'app_map_scene.dart';

/// Paints the marker icons drawn by the map (pin, station, origin).
///
/// The map engine draws images, not widgets: each look is painted once at the
/// screen density, registered under [nameOf], then reused by every marker.
/// The user location is not an image, the map draws it as circles.
abstract class AppMapMarkerImages {
  /// Share of the pin glyph box above its tip (Material "location_on" ends at 22 of 24).
  static const double _pinTip = 22 / 24;

  static String nameOf(AppMapMarker marker) {
    return 'app-${marker.style.name}-${marker.color.toARGB32().toRadixString(16)}';
  }

  /// Where the image sits on its point: a pin stands on it, the others are centered.
  static String anchorOf(AppMapMarker marker) {
    return marker.style == AppMapMarkerStyleEnum.pin ? 'bottom' : 'center';
  }

  static Future<Uint8List> paint(AppMapMarker marker, double pixelRatio) async {
    final size = _sizeOf(marker.style);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(pixelRatio);

    switch (marker.style) {
      case AppMapMarkerStyleEnum.pin:
        _paintPin(canvas, marker.color);
      case AppMapMarkerStyleEnum.station:
        _paintStation(canvas, size, marker.color);
      case AppMapMarkerStyleEnum.origin:
        _paintOrigin(canvas, size, marker.color);
      case AppMapMarkerStyleEnum.userLocation:
        throw ArgumentError('The user location is drawn by the map, not as an image');
    }

    final image = await recorder.endRecording().toImage(
          (size.width * pixelRatio).ceil(),
          (size.height * pixelRatio).ceil(),
        );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return bytes!.buffer.asUint8List();
  }

  static Size _sizeOf(AppMapMarkerStyleEnum style) => switch (style) {
        AppMapMarkerStyleEnum.pin => const Size(AppDimensions.mapPinSize, AppDimensions.mapPinSize * _pinTip),
        AppMapMarkerStyleEnum.station => const Size.square(AppDimensions.mapStationMarkerSize),
        AppMapMarkerStyleEnum.origin || AppMapMarkerStyleEnum.userLocation => const Size.square(AppDimensions.mapOriginMarkerSize),
      };

  /// Glyph box of [AppDimensions.mapPinSize], cut at the tip so the tip is the bottom edge.
  static void _paintPin(Canvas canvas, Color color) {
    const size = AppDimensions.mapPinSize;

    // Fill the hole of the glyph head (center 12,9 of 24) so it reads on any map.
    canvas.drawCircle(const Offset(size / 2, size * 9 / 24), size * 0.11, Paint()..color = AppColors.white);
    _paintIcon(
      canvas,
      Icons.location_on_rounded,
      color,
      size,
      const Offset(size / 2, size / 2),
      shadows: [
        Shadow(
          color: AppColors.black.withValues(alpha: AppConstants.opacity0_3),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ],
    );
  }

  static void _paintStation(Canvas canvas, Size size, Color color) {
    final center = size.center(Offset.zero);
    const border = AppDimensions.mapStationMarkerBorder;
    final radius = size.shortestSide / 2 - border / 2;

    _paintShadow(canvas, center, radius);
    canvas
      ..drawCircle(center, radius, Paint()..color = AppColors.white)
      ..drawCircle(
        center,
        radius,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = border,
      );
    _paintIcon(canvas, Icons.directions_bus_rounded, color, size.shortestSide * 0.5, center);
  }

  static void _paintOrigin(Canvas canvas, Size size, Color color) {
    final center = size.center(Offset.zero);
    const border = AppDimensions.mapUserDotBorder;
    final radius = size.shortestSide / 2 - border / 2;

    _paintShadow(canvas, center, radius);
    canvas
      ..drawCircle(center, radius, Paint()..color = AppColors.white)
      ..drawCircle(
        center,
        radius,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = border,
      );
  }

  static void _paintShadow(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(
      center.translate(0, 1),
      radius,
      Paint()
        ..color = AppColors.black.withValues(alpha: AppConstants.opacity0_2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
  }

  static void _paintIcon(
    Canvas canvas,
    IconData icon,
    Color color,
    double size,
    Offset center, {
    List<Shadow>? shadows,
  }) {
    final painter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: size,
          height: 1,
          color: color,
          shadows: shadows,
        ),
      ),
    )..layout();

    painter.paint(canvas, center - Offset(painter.width / 2, painter.height / 2));
    painter.dispose();
  }
}
