import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/layouts/app_measure_size_layout.dart';
import 'package:mekroo/app/configs/layouts/app_sheet_handle_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_shadows.dart';

/// Lays the sheet content out for a [progress]: 0 = collapsed, 1 = expanded.
typedef AppMorphSheetBuilder = Widget Function(BuildContext context, double progress);

/// Bottom sheet whose content morphs between a collapsed and an expanded
/// layout, like a Figma "smart animate" driven by the finger.
///
/// * The height is never fixed: the sheet is as tall as what [builder] lays out.
/// * Dragging scrubs [controller] 1:1 with the finger. Both resting heights are
///   measured off-screen, so moving the finger N pixels moves the edge N pixels.
/// * On release it settles on the nearest state (or the fling direction) with
///   a spring, and [builder] plays the rest of the morph on its own.
///
/// Keep the content layout linear in `progress` (lerp sizes and positions) and
/// use curves or intervals only for opacity and small offsets.
class AppMorphSheet extends StatefulWidget {
  final AnimationController controller;
  final AppMorphSheetBuilder builder;

  /// Tallest the sheet may get, longer content scrolls once expanded.
  final double maxHeight;
  final EdgeInsetsGeometry padding;

  const AppMorphSheet({
    super.key,
    required this.controller,
    required this.builder,
    required this.maxHeight,
    this.padding = EdgeInsets.zero,
  });

  @override
  State<AppMorphSheet> createState() => _AppMorphSheetState();
}

class _AppMorphSheetState extends State<AppMorphSheet> {
  static final SpringDescription _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: AppConstants.routeSheetSpringStiffness,
    ratio: AppConstants.routeSheetSpringDampingRatio,
  );

  /// Content heights at progress 0 and 1, reported by the hidden probes.
  double _collapsedHeight = 0;
  double _expandedHeight = 0;

  /// A drag that started in the scrolled content is currently moving the sheet.
  bool _isScrollDriving = false;

  AnimationController get _progress => widget.controller;

  double get _handleArea => AppDimensions.routeSheetHandleArea.h;

  double get _maxContentHeight => math.max(widget.maxHeight - _handleArea, 0);

  /// Pixels the sheet edge travels between collapsed and expanded.
  double get _travel {
    double visible(double content) => math.min(content + widget.padding.vertical, _maxContentHeight);
    return math.max(visible(_expandedHeight) - visible(_collapsedHeight), 1);
  }

  //region Gestures
  void _dragBy(double pixels) => _progress.value -= pixels / _travel;

  /// Springs to 0 or 1, [velocity] is in progress per second (positive expands).
  void _settle({double velocity = 0}) {
    final from = _progress.value;
    final isFling = velocity.abs() >= AppConstants.routeSheetFlingVelocity;
    _springTo(isFling ? (velocity > 0 ? 1.0 : 0.0) : from.roundToDouble(), velocity);
  }

  void _toggle() => _springTo(_progress.value < 0.5 ? 1 : 0, 0);

  void _springTo(double target, double velocity) {
    _progress
        .animateWith(SpringSimulation(_spring, _progress.value, target, velocity))
        // A spring stops within a tolerance of its target: land exactly on it
        // (not called when a new drag interrupts the spring).
        .whenComplete(() => _progress.value = target);
  }

  void _onDragStart(DragStartDetails details) => _progress.stop();

  void _onDragUpdate(DragUpdateDetails details) => _dragBy(details.primaryDelta ?? 0);

  void _onDragEnd(DragEndDetails details) {
    _settle(velocity: -(details.primaryVelocity ?? 0) / _travel);
  }

  /// Pulling down content that is already at its top moves the sheet instead.
  bool _onScrollNotification(ScrollNotification notification) {
    if (notification is OverscrollNotification && notification.dragDetails != null) {
      _isScrollDriving = true;
      _dragBy(-notification.overscroll);
    } else if (notification is ScrollEndNotification && _isScrollDriving) {
      _isScrollDriving = false;
      _settle(velocity: -(notification.dragDetails?.primaryVelocity ?? 0) / _travel);
    }
    return false;
  }

  //endregion Gestures

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: _onDragStart,
      onVerticalDragUpdate: _onDragUpdate,
      onVerticalDragEnd: _onDragEnd,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.routeSheetRadius.r),
          ),
          boxShadow: AppShadows.sheet,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSheetHandleLayout(height: _handleArea, onTap: _toggle),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: _maxContentHeight),
              child: NotificationListener<ScrollNotification>(
                onNotification: _onScrollNotification,
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: widget.padding,
                  child: Stack(
                    children: [
                      _probe(context, 0, (height) => _collapsedHeight = height),
                      _probe(context, 1, (height) => _expandedHeight = height),
                      AnimatedBuilder(
                        animation: _progress,
                        builder: (context, _) => widget.builder(context, _progress.value),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Lays the content out off-screen at a resting [progress] to learn its height.
  Widget _probe(BuildContext context, double progress, ValueSetter<double> onHeight) {
    return Offstage(
      child: AppMeasureSizeLayout(
        onChange: (size) => onHeight(size.height),
        child: widget.builder(context, progress),
      ),
    );
  }
}
