import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_dimensions.dart';
import 'package:mekroo_admin/app/configs/theme/app_colors.dart';
import 'package:mekroo_admin/app/configs/theme/app_shadows.dart';
import 'package:mekroo_admin/app/configs/theme/app_text_style.dart';

/// The original `.toast`: bottom center, dark green, check icon, gone after 4 s.
///
/// Only one toast at a time: a new one replaces the current one and restarts the 4 s, like setting the toast state.
void showToast(String text) {
  // With reduced motion the toast only fades, and only for the short fade
  final animation = Duration(
    milliseconds: _reduceMotion ? AppConstants.reducedFadeDuration : AppConstants.toastAnimationDuration,
  );

  BotToast.showCustomText(
    onlyOne: true,
    crossPage: true,
    duration: const Duration(milliseconds: AppConstants.toastDuration),
    animationDuration: animation,
    animationReverseDuration: animation,
    align: Alignment.bottomCenter,
    wrapToastAnimation: _toastAnimation,
    toastBuilder: (cancelFunc) => _AppToastView(text: text),
  );
}

/// The toast has no `BuildContext` of its own: it reads the platform setting.
bool get _reduceMotion => WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;

/// Kept for Mekroo parity: the original has a single toast style.
void showSuccessToast(String text) => showToast(text);

/// Fades in and springs up 12px, a little past its place (only fades with reduced motion).
Widget _toastAnimation(AnimationController controller, CancelFunc cancelFunc, Widget child) {
  final reduceMotion = _reduceMotion;
  final curved = CurvedAnimation(parent: controller, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
  final rise = CurvedAnimation(parent: controller, curve: Curves.easeOutBack, reverseCurve: Curves.easeInCubic);

  return AnimatedBuilder(
    animation: Listenable.merge([curved, rise]),
    child: child,
    builder: (context, child) => Opacity(
      opacity: curved.value,
      child: Transform.translate(
        offset: Offset(0, reduceMotion ? 0 : AppConstants.toastSlideOffset * (1 - rise.value)),
        child: child,
      ),
    ),
  );
}

class _AppToastView extends StatelessWidget {
  final String text;

  const _AppToastView({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.position30),
      child: Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.paddingOrMargin15,
            horizontal: AppDimensions.paddingOrMargin25,
          ),
          decoration: BoxDecoration(
            color: AppColors.toastBackground,
            borderRadius: BorderRadius.circular(AppDimensions.radius10),
            boxShadow: AppShadows.toast,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppDimensions.gap10,
            children: [
              const Icon(LucideIcons.check, size: AppDimensions.iconSize18, color: AppColors.white),
              Flexible(
                child: Text(text, style: AppTextStyle.body.copyWith(color: AppColors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
