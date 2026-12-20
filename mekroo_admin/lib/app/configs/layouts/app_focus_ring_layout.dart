import 'package:flutter/widgets.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

/// The browser focus outline (`outline-color:#34a853`): a 2px ring drawn around the child without changing its size.
///
/// [AppFocusRingLayout] shows it when [visible] is true.
/// [AppFocusRingLayout.forNode] follows a [FocusNode]: text inputs and selects show it on any focus, as Chrome
/// does (`:focus-visible`), or only for keyboard focus with [keyboardOnly].
class AppFocusRingLayout extends StatefulWidget {
  final Widget child;
  final double radius;
  final bool? visible;
  final FocusNode? focusNode;
  final bool keyboardOnly;

  const AppFocusRingLayout({
    super.key,
    required this.child,
    required bool this.visible,
    this.radius = AppDimensions.radius8,
  }) : focusNode = null,
       keyboardOnly = false;

  const AppFocusRingLayout.forNode({
    super.key,
    required this.child,
    required FocusNode this.focusNode,
    this.keyboardOnly = true,
    this.radius = AppDimensions.radius8,
  }) : visible = null;

  @override
  State<AppFocusRingLayout> createState() => _AppFocusRingLayoutState();
}

class _AppFocusRingLayoutState extends State<AppFocusRingLayout> {
  @override
  void initState() {
    super.initState();
    widget.focusNode?.addListener(_refresh);
    FocusManager.instance.addHighlightModeListener(_highlightModeChanged);
  }

  @override
  void didUpdateWidget(covariant AppFocusRingLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode?.removeListener(_refresh);
      widget.focusNode?.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    widget.focusNode?.removeListener(_refresh);
    FocusManager.instance.removeHighlightModeListener(_highlightModeChanged);
    super.dispose();
  }

  void _highlightModeChanged(FocusHighlightMode mode) => _refresh();

  void _refresh() {
    if (mounted) setState(() {});
  }

  bool get _isVisible {
    final node = widget.focusNode;
    if (node == null) return widget.visible ?? false;
    if (!node.hasFocus) return false;
    return !widget.keyboardOnly || FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _FocusRingPainter(visible: _isVisible, radius: widget.radius),
      child: widget.child,
    );
  }
}

class _FocusRingPainter extends CustomPainter {
  final bool visible;
  final double radius;

  const _FocusRingPainter({required this.visible, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    if (!visible) return;

    // The stroke is centered on a rect grown by half its width, so the ring sits fully outside the child.
    const half = AppDimensions.focusRing / 2;
    final ring = RRect.fromRectAndRadius((Offset.zero & size).inflate(half), Radius.circular(radius + half));
    final paint = Paint()
      ..color = AppColors.focus
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppDimensions.focusRing;
    canvas.drawRRect(ring, paint);
  }

  @override
  bool shouldRepaint(_FocusRingPainter oldDelegate) => oldDelegate.visible != visible || oldDelegate.radius != radius;
}
