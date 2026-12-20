import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/layouts/app_circle_button_layout.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';

/// Origin and destination fields, as in the design:
///
/// ```
///  (o)  [ origin field      ]  [back]
///   :
///  (v)  [ destination field ]  [swap]
/// ```
/// The fields are passed in, so the same layout serves the editable search
/// screen and the read-only header above the route. Without [onBack] its place
/// stays empty.
class AppDirectionFieldsLayout extends StatelessWidget {
  final Widget originField;
  final Widget destinationField;
  final VoidCallback onSwap;
  final VoidCallback? onBack;

  const AppDirectionFieldsLayout({
    super.key,
    required this.originField,
    required this.destinationField,
    required this.onSwap,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final fieldHeight = AppDimensions.mapFieldHeight.h;
    final gap = AppDimensions.paddingOrMargin10.h;
    final sideSize = AppDimensions.mapSideActionSize.w;

    return SizedBox(
      height: fieldHeight * 2 + gap,
      child: Row(
        children: [
          /// Origin ring, dotted path, destination pin
          SizedBox(
            width: AppDimensions.mapRouteGlyphWidth.w,
            child: _RouteGlyph(fieldHeight: fieldHeight),
          ),
          SizedBox(width: AppDimensions.paddingOrMargin12.w),

          /// Fields
          Expanded(
            child: Column(
              children: [
                SizedBox(height: fieldHeight, child: originField),
                SizedBox(height: gap),
                SizedBox(height: fieldHeight, child: destinationField),
              ],
            ),
          ),
          SizedBox(width: AppDimensions.paddingOrMargin12.w),

          /// Back beside the origin, swap beside the destination
          SizedBox(
            width: sideSize,
            child: Column(
              children: [
                SizedBox(
                  height: fieldHeight,
                  child: onBack == null
                      ? null
                      : Center(
                          child: _SideAction(
                            icon: Icons.arrow_back_rounded,
                            semanticLabel: AppStrings.back.tr,
                            onTap: onBack!,
                          ),
                        ),
                ),
                const Spacer(),
                SizedBox(
                  height: fieldHeight,
                  child: Center(
                    // Half a turn on every swap, with a little overshoot
                    child: _SpinOnTap(
                      onTap: onSwap,
                      builder: (onTap) => _SideAction(
                        icon: Icons.swap_vert_rounded,
                        semanticLabel: AppStrings.swap.tr,
                        onTap: onTap,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SideAction extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;

  const _SideAction({required this.icon, required this.semanticLabel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCircleButtonLayout(
      icon: icon,
      onTap: onTap,
      semanticLabel: semanticLabel,
      size: AppDimensions.mapSideActionSize.w,
      iconSize: AppDimensions.iconSize20.w,
      backgroundColor: AppColors.fieldFill,
      iconColor: AppColors.textPrimaryLight,
      elevated: false,
    );
  }
}

class _RouteGlyph extends StatelessWidget {
  final double fieldHeight;

  const _RouteGlyph({required this.fieldHeight});

  @override
  Widget build(BuildContext context) {
    final ring = AppDimensions.mapRouteGlyphRing.w;
    final pin = AppDimensions.iconSize20.w;
    final dot = AppDimensions.mapRouteGlyphDot.w;

    return Column(
      children: [
        SizedBox(height: (fieldHeight - ring) / 2),

        /// Origin: ring with a center dot
        Container(
          width: ring,
          height: ring,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.fieldFocus, width: AppDimensions.mapRouteGlyphRingBorder.w),
          ),
          child: Container(
            width: AppDimensions.mapRouteGlyphCenter.w,
            height: AppDimensions.mapRouteGlyphCenter.w,
            decoration: const BoxDecoration(color: AppColors.fieldFocus, shape: BoxShape.circle),
          ),
        ),

        /// Path
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(
              3,
              (_) => Container(
                width: dot,
                height: dot,
                decoration: const BoxDecoration(color: AppColors.hint, shape: BoxShape.circle),
              ),
            ),
          ),
        ),

        /// Destination
        Icon(Icons.pin_drop_outlined, size: pin, color: AppColors.textSecondaryLight),
        SizedBox(height: (fieldHeight - pin) / 2),
      ],
    );
  }
}

/// Turns its child half a turn each time it is tapped.
class _SpinOnTap extends StatefulWidget {
  final VoidCallback onTap;
  final Widget Function(VoidCallback onTap) builder;

  const _SpinOnTap({required this.onTap, required this.builder});

  @override
  State<_SpinOnTap> createState() => _SpinOnTapState();
}

class _SpinOnTapState extends State<_SpinOnTap> {
  double _turns = 0;

  void _onTap() {
    setState(() => _turns += 0.5);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedRotation(
      turns: _turns,
      duration: const Duration(milliseconds: AppConstants.duration500),
      curve: Curves.easeOutBack,
      child: widget.builder(_onTap),
    );
  }
}
