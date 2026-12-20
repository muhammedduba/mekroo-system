import 'package:flutter/material.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';

/// The nav items with a "liquid" highlight (deviation D3 of the motion work): when the active item
/// changes, a pill of the active background flows from the old item to the new one, its leading edge
/// first, stretching on the way and catching up at the end, then melts into the new item's own
/// background. At rest nothing is drawn: the items look exactly the same.
class ShellNavGliderView extends StatefulWidget {
  /// The item that has the active background (-1 for none).
  final int activeIndex;
  final List<Widget> items;

  const ShellNavGliderView({super.key, required this.activeIndex, required this.items});

  @override
  State<ShellNavGliderView> createState() => _ShellNavGliderViewState();
}

class _ShellNavGliderViewState extends State<ShellNavGliderView> with SingleTickerProviderStateMixin {
  late final AnimationController _flow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: AppConstants.navGlideDuration),
  );
  final List<GlobalKey> _keys = [];
  Rect? _from;
  Rect? _to;

  @override
  void didUpdateWidget(ShellNavGliderView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.activeIndex;
    final after = widget.activeIndex;
    if (before == after || before < 0 || after < 0 || context.reduceMotion) return;

    final from = _rectOf(before);
    final to = _rectOf(after);
    if (from == null || to == null) return;
    _from = from;
    _to = to;
    _flow.forward(from: 0);
  }

  @override
  void dispose() {
    _flow.dispose();
    super.dispose();
  }

  /// The item's background box in this widget (its 4px bottom margin left out).
  Rect? _rectOf(int index) {
    if (index >= _keys.length) return null;
    final item = _keys[index].currentContext?.findRenderObject();
    final self = context.findRenderObject();
    if (item is! RenderBox || self is! RenderBox || !item.hasSize) return null;

    final topLeft = item.localToGlobal(Offset.zero, ancestor: self);
    final size = item.size;
    return Rect.fromLTWH(topLeft.dx, topLeft.dy, size.width, size.height - AppDimensions.paddingOrMargin4);
  }

  @override
  Widget build(BuildContext context) {
    while (_keys.length < widget.items.length) {
      _keys.add(GlobalKey());
    }

    return Stack(
      children: [
        // The flowing pill, under the items
        AnimatedBuilder(animation: _flow, builder: (context, _) => _pill()),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var index = 0; index < widget.items.length; index++)
              KeyedSubtree(key: _keys[index], child: widget.items[index]),
          ],
        ),
      ],
    );
  }

  Widget _pill() {
    final from = _from;
    final to = _to;
    final value = _flow.value;
    if (from == null || to == null || !_flow.isAnimating) return const SizedBox.shrink();

    final goesDown = to.top > from.top;
    // The edge in front moves first, the one behind follows: the pill stretches, then gathers.
    final lead = Curves.easeOutCubic.transform((value / AppConstants.navGlideLead).clamp(0.0, 1.0));
    final trail = Curves.easeInOutCubic.transform(value);
    final top = goesDown ? _lerp(from.top, to.top, trail) : _lerp(from.top, to.top, lead);
    final bottom = goesDown ? _lerp(from.bottom, to.bottom, lead) : _lerp(from.bottom, to.bottom, trail);
    // Melts into the item's own background at the end
    final opacity =
        1 -
        Curves.easeIn.transform(
          ((value - AppConstants.navGlideFade) / (1 - AppConstants.navGlideFade)).clamp(0.0, 1.0),
        );

    return Positioned(
      left: from.left,
      width: from.width,
      top: top,
      height: bottom - top,
      child: IgnorePointer(
        child: Opacity(
          opacity: opacity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.navItemActiveBackground,
              borderRadius: BorderRadius.circular(AppDimensions.radius9),
            ),
          ),
        ),
      ),
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}
