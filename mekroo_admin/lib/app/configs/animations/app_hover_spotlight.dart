import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

/// A card that answers the pointer (deviation D3 of the motion work): a soft light follows the cursor
/// over it and the card leans a little toward it, in 3D, then settles back when the pointer leaves.
///
/// Without the pointer it is exactly its [child] (no light, no tilt), so screens look the same at rest.
/// Reduced motion keeps the light and drops the tilt.
class AppHoverSpotlight extends StatefulWidget {
  final Widget child;

  /// The card's corner radius, so the light stays inside it.
  final BorderRadius borderRadius;
  final Color color;

  /// Whether the card leans toward the pointer (off for cards in a dense list).
  final bool tilts;

  const AppHoverSpotlight({
    super.key,
    required this.child,
    required this.borderRadius,
    this.color = AppColors.brand,
    this.tilts = true,
  });

  @override
  State<AppHoverSpotlight> createState() => _AppHoverSpotlightState();
}

class _AppHoverSpotlightState extends State<AppHoverSpotlight> with SingleTickerProviderStateMixin {
  late final AnimationController _presence = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: AppConstants.spotlightDuration),
  );

  /// The pointer in the card, from its top-left corner.
  Offset? _pointer;
  Size _size = Size.zero;

  @override
  void dispose() {
    _presence.dispose();
    super.dispose();
  }

  void _hover(PointerEvent event) {
    final box = context.findRenderObject();
    if (box is RenderBox && box.hasSize) _size = box.size;
    setState(() => _pointer = event.localPosition);
    _presence.forward();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = context.reduceMotion;

    return MouseRegion(
      onEnter: _hover,
      onHover: _hover,
      onExit: (_) => _presence.reverse(),
      // No LayoutBuilder: the card keeps its intrinsic sizes (cards in a strip or a table)
      child: AnimatedBuilder(
        animation: _presence,
        child: widget.child,
        builder: (context, child) {
          final presence = Curves.easeOutCubic.transform(_presence.value);
          final pointer = _pointer ?? _size.center(Offset.zero);
          final pull = _size.isEmpty || reduceMotion || !widget.tilts
              ? Offset.zero
              : Offset(
                  (pointer.dx / _size.width - 0.5).clamp(-0.5, 0.5),
                  (pointer.dy / _size.height - 0.5).clamp(-0.5, 0.5),
                );
          final tilt = AppConstants.spotlightTilt * presence;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, AppConstants.spotlightPerspective)
              ..rotateX(-pull.dy * tilt)
              ..rotateY(pull.dx * tilt),
            child: CustomPaint(
              foregroundPainter: _SpotlightPainter(
                center: pointer,
                strength: presence,
                color: widget.color,
                borderRadius: widget.borderRadius,
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  final Offset center;
  final double strength;
  final Color color;
  final BorderRadius borderRadius;

  const _SpotlightPainter({
    required this.center,
    required this.strength,
    required this.color,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (strength <= 0) return;

    final radius = math.max(size.width, size.height) * AppConstants.spotlightReach;
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: AppConstants.spotlightOpacity * strength),
          color.withValues(alpha: AppConstants.opacity00),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas
      ..save()
      ..clipRRect(borderRadius.toRRect(rect))
      ..drawRect(rect, paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_SpotlightPainter old) =>
      old.center != center || old.strength != strength || old.color != color || old.borderRadius != borderRadius;
}
