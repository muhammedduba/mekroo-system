import 'package:flutter/material.dart';
import 'package:mekroo_admin/app/configs/animations/app_animated_size_fade.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

import 'app_pressable_layout.dart';

/// `<details>` + `<summary>`: the summary line with its triangle marker, and the content shown
/// under it once opened. Closed by default; the open state belongs to this widget, like the DOM
/// element of the original.
///
/// The marker turns from the inline end (left in RTL) to down, and the content grows in
/// (deviation D1 of 007). Closed content is out of the focus order and the accessibility tree.
class AppDisclosureLayout extends StatefulWidget {
  final String summary;
  final TextStyle summaryStyle;
  final Widget child;

  const AppDisclosureLayout({super.key, required this.summary, required this.summaryStyle, required this.child});

  @override
  State<AppDisclosureLayout> createState() => _AppDisclosureLayoutState();
}

class _AppDisclosureLayoutState extends State<AppDisclosureLayout> {
  bool _isOpen = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final closedTurns = isRtl ? AppConstants.disclosureTurnsClosedRtl : AppConstants.disclosureTurnsClosedLtr;
    // Hover darkens the summary (deviation D3 of 007)
    final color = _isHovered ? AppColors.text : widget.summaryStyle.color ?? AppColors.text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppPressableLayout(
            onTap: () => setState(() => _isOpen = !_isOpen),
            effect: AppPressEffect.none,
            radius: AppDimensions.radius3,
            expanded: _isOpen,
            onHover: (value) => setState(() => _isHovered = value),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppDimensions.gap4,
              children: [
                AnimatedRotation(
                  turns: _isOpen ? AppConstants.disclosureTurnsOpen : closedTurns,
                  duration: context.motion(AppConstants.disclosureDuration),
                  curve: Curves.easeOutCubic,
                  child: CustomPaint(
                    size: const Size.square(AppDimensions.width5),
                    painter: AppDisclosureMarkerPainter(color: color),
                  ),
                ),
                AnimatedDefaultTextStyle(
                  style: widget.summaryStyle.copyWith(color: color),
                  duration: context.fade(AppConstants.hoverDuration),
                  child: Text(widget.summary),
                ),
              ],
            ),
          ),
        ),
        AppAnimatedSizeFade(visible: _isOpen, duration: AppConstants.disclosureDuration, child: widget.child),
      ],
    );
  }
}

/// The `disclosure-closed` list marker: a filled triangle pointing right (turned by the parent).
class AppDisclosureMarkerPainter extends CustomPainter {
  final Color color;

  const AppDisclosureMarkerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, size.height / 2)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(AppDisclosureMarkerPainter oldDelegate) => oldDelegate.color != color;
}
