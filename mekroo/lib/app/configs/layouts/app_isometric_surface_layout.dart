import 'dart:math';
import 'package:flutter/widgets.dart';

/// Clips to the top face of an isometric slab.
///
/// The face is the parallelogram starting at [corner], extending [depth] along
/// the axis rising to the right and [length] along the axis descending to the right.
/// Used to keep projected content (e.g. a moving shadow) on the surface only.
class AppIsometricSurfaceLayout extends CustomClipper<Path> {
  final Offset corner;
  final double length;
  final double depth;
  final double angle;

  const AppIsometricSurfaceLayout({
    required this.corner,
    required this.length,
    required this.depth,
    this.angle = 30,
  });

  @override
  Path getClip(Size size) {
    final radians = angle * pi / 180;
    final rising = Offset(cos(radians), -sin(radians));
    final descending = Offset(cos(radians), sin(radians));

    final back = corner + rising * depth;
    final backRight = back + descending * length;
    final frontRight = corner + descending * length;

    return Path()
      ..moveTo(corner.dx, corner.dy)
      ..lineTo(back.dx, back.dy)
      ..lineTo(backRight.dx, backRight.dy)
      ..lineTo(frontRight.dx, frontRight.dy)
      ..close();
  }

  @override
  bool shouldReclip(AppIsometricSurfaceLayout oldClipper) {
    return oldClipper.corner != corner ||
        oldClipper.length != length ||
        oldClipper.depth != depth ||
        oldClipper.angle != angle;
  }
}
