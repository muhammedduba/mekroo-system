import 'package:flutter/widgets.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';

import 'app_size_fade.dart';

/// [AppSizeFade] driven by [visible]: the child grows in and fades in when shown, and shrinks
/// to nothing when hidden (`display:none` with motion). Instant with reduced motion.
class AppAnimatedSizeFade extends StatelessWidget {
  final bool visible;
  final int duration;
  final Axis axis;
  final AlignmentGeometry alignment;
  final Widget child;

  const AppAnimatedSizeFade({
    super.key,
    required this.visible,
    required this.duration,
    required this.child,
    this.axis = Axis.vertical,
    this.alignment = AlignmentDirectional.topStart,
  });

  @override
  Widget build(BuildContext context) {
    final target = visible ? 1.0 : 0.0;

    return TweenAnimationBuilder<double>(
      tween: Tween(end: target),
      duration: context.motion(duration),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, factor, child) {
        // Hidden content leaves the focus order and the accessibility tree, like `display:none`
        final isGone = factor == 0 && !visible;
        return ExcludeFocus(
          excluding: !visible,
          child: ExcludeSemantics(
            excluding: !visible,
            child: isGone
                ? const SizedBox.shrink()
                : AppSizeFade(factor: factor, axis: axis, alignment: alignment, child: child!),
          ),
        );
      },
    );
  }
}
