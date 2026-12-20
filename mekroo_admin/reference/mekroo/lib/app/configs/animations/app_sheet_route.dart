import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/layouts/app_sheet_handle_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';

/// A page presented as a bottom sheet over the current screen, stackable like iOS sheets.
///
/// * Slides up over a dimmed barrier; tapping the barrier or pulling the handle
///   down closes it.
/// * When another sheet opens above, this one shrinks a little and its top
///   edge stays visible behind the new one.
/// * [depth] (0 for the first sheet, 1 for the one above...) makes each sheet
///   start a little lower than the one under it.
///
/// With auto_route: `CustomRoute(page: ..., customRouteBuilder: AppSheetRoute.builder(depth: 1))`.
class AppSheetRoute<T> extends PageRoute<T> {
  AppSheetRoute({required super.settings, required this.child, this.depth = 0});

  final Widget child;
  final int depth;

  static CustomRouteBuilder builder({int depth = 0}) {
    return <R>(context, child, page) => AppSheetRoute<R>(settings: page, child: child, depth: depth);
  }

  @override
  bool get opaque => false;

  @override
  bool get barrierDismissible => true;

  @override
  Color get barrierColor => AppColors.black.withValues(alpha: AppConstants.opacity0_4);

  @override
  String get barrierLabel => AppStrings.close.tr;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: AppConstants.duration350);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: AppConstants.duration250);

  /// Only sheets react to each other: the screen under the first sheet stays still.
  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) => nextRoute is AppSheetRoute;

  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) => previousRoute is AppSheetRoute;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    return _SheetFrame(depth: depth, child: child);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final enter = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
    final behind = CurvedAnimation(parent: secondaryAnimation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);

    return SlideTransition(
      position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(enter),
      child: ScaleTransition(
        alignment: Alignment.topCenter,
        scale: Tween<double>(begin: 1, end: AppConstants.sheetBehindScale).animate(behind),
        child: child,
      ),
    );
  }
}

/// Rounded sheet with its handle; pulling the handle drags the sheet down.
class _SheetFrame extends StatefulWidget {
  final int depth;
  final Widget child;

  const _SheetFrame({required this.depth, required this.child});

  @override
  State<_SheetFrame> createState() => _SheetFrameState();
}

class _SheetFrameState extends State<_SheetFrame> with SingleTickerProviderStateMixin {
  /// How far the sheet is pulled down, in pixels.
  late final AnimationController _pull = AnimationController.unbounded(vsync: this);
  double _sheetHeight = 0;

  @override
  void dispose() {
    _pull.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _pull.value = math.max(0, _pull.value + (details.primaryDelta ?? 0));
  }

  void _onDragEnd(DragEndDetails details) {
    final isFling = (details.primaryVelocity ?? 0) > AppConstants.sheetDismissVelocity;
    final isFar = _pull.value > _sheetHeight * AppConstants.sheetDismissFraction;

    if (isFling || isFar) {
      Navigator.of(context).maybePop();
    } else {
      _pull.animateTo(
        0,
        duration: const Duration(milliseconds: AppConstants.duration250),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final gap = AppDimensions.sheetTopGap + widget.depth * AppDimensions.sheetStackGap;

    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + gap.h),
      child: LayoutBuilder(
        builder: (context, constraints) {
          _sheetHeight = constraints.maxHeight;

          return AnimatedBuilder(
            animation: _pull,
            builder: (context, child) => Transform.translate(offset: Offset(0, _pull.value), child: child),
            child: Material(
              color: AppColors.surfaceLight,
              clipBehavior: Clip.antiAlias,
              borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.sheetRadius.r)),
              child: Column(
                children: [
                  AppSheetHandleLayout(
                    height: AppDimensions.routeSheetHandleArea.h,
                    onVerticalDragUpdate: _onDragUpdate,
                    onVerticalDragEnd: _onDragEnd,
                  ),
                  Expanded(
                    child: MediaQuery.removePadding(context: context, removeTop: true, child: widget.child),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
