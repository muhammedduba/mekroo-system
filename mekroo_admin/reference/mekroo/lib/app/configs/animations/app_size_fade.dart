import 'package:flutter/widgets.dart';

/// Grows a child in and out along one [axis] while fading it.
///
/// [factor] 0 hides the child and takes no space, 1 shows it at full size.
/// Unlike [SizeTransition] it takes a plain value, so one parent progress
/// (for example a sheet drag) can drive many children at once.
class AppSizeFade extends StatelessWidget {
  final double factor;
  final Axis axis;
  final AlignmentGeometry alignment;
  final Widget child;

  const AppSizeFade({
    super.key,
    required this.factor,
    required this.child,
    this.axis = Axis.vertical,
    this.alignment = AlignmentDirectional.topStart,
  });

  @override
  Widget build(BuildContext context) {
    final value = factor.clamp(0.0, 1.0);

    // The other axis keeps the child size (a null factor would stretch to the parent).
    return ClipRect(
      child: Align(
        alignment: alignment,
        heightFactor: axis == Axis.vertical ? value : 1,
        widthFactor: axis == Axis.horizontal ? value : 1,
        child: Opacity(opacity: value, child: child),
      ),
    );
  }
}
