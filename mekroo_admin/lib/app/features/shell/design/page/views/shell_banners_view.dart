import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/constant/app_urls.dart';
import 'package:mekroo_admin/app/configs/extensions/app_motion_extension.dart';
import 'package:mekroo_admin/app/configs/layouts/app_link_layout.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';
import 'package:mekroo_admin/app/features/shell/design/controller/shell_controller.dart';
import 'package:mekroo_admin/app/features/shell/design/controller/shell_event.dart';

/// `.error` (with the sign-in link while not loaded) and `.sample` (while nothing is saved yet).
class ShellBannersView extends GetView<ShellController> {
  const ShellBannersView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final workspace = controller.workspace.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _BannerSwitcher(
            child: workspace.hasError ? _ErrorBanner(message: workspace.error, showSignIn: !workspace.loaded) : null,
          ),
          _BannerSwitcher(child: workspace.isSample ? const _SampleBanner() : null),
        ],
      );
    });
  }
}

/// Grows and fades a banner in and out; the leaving banner keeps its last content while it collapses.
class _BannerSwitcher extends StatelessWidget {
  final Widget? child;

  const _BannerSwitcher({required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: context.fade(AppConstants.bannerDuration),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      // Banners are blocks: they keep the full width
      layoutBuilder: (current, previous) =>
          Stack(alignment: AlignmentDirectional.topStart, fit: StackFit.passthrough, children: [...previous, ?current]),
      transitionBuilder: (child, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: AlignmentDirectional.topStart,
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: child == null
          ? const SizedBox(key: ValueKey(false), width: double.infinity)
          : KeyedSubtree(key: const ValueKey(true), child: child!),
    );
  }
}

/// `.error`: the message, then "تسجيل الدخول" (`target="_top"`) while the network is not loaded.
class _ErrorBanner extends GetView<ShellController> {
  final String message;
  final bool showSignIn;

  const _ErrorBanner({required this.message, required this.showSignIn});

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyle.regular(AppDimensions.fontSize11).copyWith(color: AppColors.errorText);
    final signIn = AppStrings.signIn.tr;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.paddingOrMargin15),
      // `role="alert"` (the alert role is announced on its own; it can not also be a live region)
      child: Semantics(
        role: SemanticsRole.alert,
        child: Container(
          // `div`: a block, as wide as the content
          width: double.infinity,
          padding: const EdgeInsets.all(AppDimensions.paddingOrMargin14),
          decoration: BoxDecoration(
            color: AppColors.errorBackground,
            border: Border.all(color: AppColors.errorBorder, width: AppDimensions.border1),
            borderRadius: BorderRadius.circular(AppDimensions.radius7),
          ),
          child: Text.rich(
            TextSpan(
              style: style,
              children: [
                TextSpan(text: message),
                if (showSignIn) ...[
                  const TextSpan(text: AppConstants.space),

                  // `.error a { text-decoration:underline; margin-right:20px }`
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: AppDimensions.paddingOrMargin20),
                      // Already underlined: hover fades it to 85% (deviation D1 of 009)
                      child: AppLinkLayout(
                        onPressed: () => controller.on(event: ShellEvent.signInPressed()),
                        semanticsLabel: signIn,
                        url: Uri.parse(AppUrls.signIn),
                        builder: (context, isHovered) => AnimatedOpacity(
                          opacity: isHovered ? AppConstants.opacityLinkHover : AppConstants.opacity01,
                          duration: context.fade(AppConstants.hoverDuration),
                          child: ExcludeSemantics(
                            child: Text(
                              signIn,
                              style: style.copyWith(
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.errorText,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// `.sample`: the "نسخة توضيحية" badge followed by the demo-data note.
class _SampleBanner extends StatelessWidget {
  const _SampleBanner();

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyle.regular(AppDimensions.fontSize10)
        .copyWith(color: AppColors.sampleText, height: AppDimensions.lineHeight1_7);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.paddingOrMargin20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.paddingOrMargin10,
          horizontal: AppDimensions.paddingOrMargin12,
        ),
        decoration: BoxDecoration(
          color: AppColors.sampleBackground,
          border: Border.all(color: AppColors.sampleBorder, width: AppDimensions.border1),
          borderRadius: BorderRadius.circular(AppDimensions.radius7),
        ),
        child: Text.rich(
          TextSpan(
            style: style,
            children: [
              // `.sample span`: an inline box on the text baseline, with its margin-left (after it in RTL). Its
              // vertical padding paints the background but, being inline, does not grow the 17px line
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppDimensions.paddingOrMargin9),
                  child: CustomPaint(
                    painter: const _InlineBackgroundPainter(
                      color: AppColors.sampleBadgeBackground,
                      radius: AppDimensions.radius4,
                      verticalPadding: AppDimensions.paddingOrMargin4,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingOrMargin7),
                      child: Text(
                        AppStrings.sampleBadge.tr,
                        style: AppTextStyle.regular(AppDimensions.fontSize10).copyWith(color: AppColors.sampleBadge),
                      ),
                    ),
                  ),
                ),
              ),
              TextSpan(text: '${AppConstants.space}${AppStrings.sampleText.tr}'),
            ],
          ),
        ),
      ),
    );
  }
}

/// The background of an inline element (`display:inline`) with vertical padding: it reaches
/// [verticalPadding] above and below the text without taking room in the line.
class _InlineBackgroundPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double verticalPadding;

  const _InlineBackgroundPainter({required this.color, required this.radius, required this.verticalPadding});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTRB(0, -verticalPadding, size.width, size.height + verticalPadding);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_InlineBackgroundPainter oldDelegate) =>
      color != oldDelegate.color || radius != oldDelegate.radius || verticalPadding != oldDelegate.verticalPadding;
}
