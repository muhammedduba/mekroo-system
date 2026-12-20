import 'package:flutter/widgets.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';

/// The shell screens: a fade-through to the child at [index], keeping every screen already shown alive.
///
/// The outgoing screen fades out first, then the incoming one fades in while growing from a slightly smaller
/// scale (no scale with reduced motion), like [AppFadeThrough]. A screen shown before is not built again:
/// it waits offstage with its animations paused, out of the focus order and the accessibility tree, so going
/// back to it costs no build or layout of the whole screen (009: no frame over 34ms on a screen change).
class AppFadeThroughStack extends StatefulWidget {
  final int index;

  /// One child per screen, by index; only the screens shown so far are built.
  final List<Widget> children;
  final AlignmentGeometry alignment;

  const AppFadeThroughStack({
    super.key,
    required this.index,
    required this.children,
    this.alignment = AlignmentDirectional.topStart,
  });

  @override
  State<AppFadeThroughStack> createState() => _AppFadeThroughStackState();
}

class _AppFadeThroughStackState extends State<AppFadeThroughStack> with SingleTickerProviderStateMixin {
  late final AnimationController _transition = AnimationController(vsync: this, value: 1);

  /// The screens shown so far, in the order they were first shown.
  final List<int> _shown = [];

  /// The screen fading out, while the transition runs.
  int? _leaving;

  @override
  void initState() {
    super.initState();
    _shown.add(widget.index);
  }

  @override
  void didUpdateWidget(covariant AppFadeThroughStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;

    if (!_shown.contains(widget.index)) _shown.add(widget.index);
    _leaving = oldWidget.index;
    _transition
      ..duration = context.fade(AppConstants.screenTransitionDuration)
      ..forward(from: 0).whenCompleteOrCancel(() {
        if (mounted) setState(() => _leaving = null);
      });
  }

  @override
  void dispose() {
    _transition.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = context.reduceMotion;
    const split = AppConstants.fadeThroughSplit;
    // In: after the split. Out: before it, as the outgoing child of [AppFadeThrough] fades
    final incoming = CurvedAnimation(
      parent: _transition,
      curve: const Interval(split, 1, curve: Curves.easeOut),
    );
    final outgoing = ReverseAnimation(CurvedAnimation(parent: _transition, curve: const _FadeOutBeforeSplit()));

    // The current screen on top of the leaving one; the others below, hidden
    final order = [
      for (final index in _shown)
        if (index != widget.index && index != _leaving) index,
      ?_leaving,
      widget.index,
    ];

    return Stack(
      alignment: widget.alignment,
      fit: StackFit.passthrough,
      children: [
        for (final index in order)
          KeyedSubtree(
            key: ValueKey(index),
            child: _layer(
              child: widget.children[index],
              isCurrent: index == widget.index,
              isLeaving: index == _leaving,
              incoming: incoming,
              outgoing: outgoing,
              reduceMotion: reduceMotion,
            ),
          ),
      ],
    );
  }

  /// The same widget structure in every state, so a screen keeps its state when it hides and shows again.
  Widget _layer({
    required Widget child,
    required bool isCurrent,
    required bool isLeaving,
    required Animation<double> incoming,
    required Animation<double> outgoing,
    required bool reduceMotion,
  }) {
    final isHidden = !isCurrent && !isLeaving;
    final opacity = isCurrent ? incoming : (isLeaving ? outgoing : kAlwaysCompleteAnimation);
    final scale = isCurrent && !reduceMotion
        ? Tween(begin: AppConstants.fadeThroughStartScale, end: AppConstants.scaleFull).animate(incoming)
        : kAlwaysCompleteAnimation;

    return Offstage(
      offstage: isHidden,
      child: TickerMode(
        enabled: !isHidden,
        child: ExcludeFocus(
          excluding: !isCurrent,
          child: IgnorePointer(
            ignoring: !isCurrent,
            child: ScaleTransition(
              scale: scale,
              alignment: Alignment.topCenter,
              child: FadeTransition(opacity: opacity, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// The share of the outgoing screen already gone: 0 → 1 over the first [AppConstants.fadeThroughSplit] of the
/// transition, so that its reverse is the outgoing opacity of [AppFadeThrough] (easing in on the reversed time).
class _FadeOutBeforeSplit extends Curve {
  const _FadeOutBeforeSplit();

  @override
  double transform(double t) {
    const split = AppConstants.fadeThroughSplit;
    return 1 - Curves.easeIn.transform(((split - t) / split).clamp(0.0, 1.0));
  }
}
