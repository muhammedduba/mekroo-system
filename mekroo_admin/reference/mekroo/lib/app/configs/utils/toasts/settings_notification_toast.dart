import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:mekroo/app/configs/constant/app_dimensions.dart';

enum SettingsToastType { success, error, warning, info }

class SettingsNotificationToast {
  static void show(
    String message, {
    SettingsToastType type = SettingsToastType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    Color accentColor;
    IconData iconData;

    switch (type) {
      case SettingsToastType.success:
        accentColor = const Color(0xFF10B981);
        iconData = Icons.check_rounded;
        break;
      case SettingsToastType.error:
        accentColor = const Color(0xFFEF4444);
        iconData = Icons.close_rounded;
        break;
      case SettingsToastType.warning:
        accentColor = const Color(0xFFF59E0B);
        iconData = Icons.warning_amber_rounded;
        break;
      case SettingsToastType.info:
        accentColor = const Color(0xFF6366F1);
        iconData = Icons.info_outline_rounded;
        break;
    }

    BotToast.showCustomNotification(
      duration: duration,
      align: const Alignment(0.9, 0.85),
      toastBuilder: (cancelFunc) {
        return Container(
          margin: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingOrMargin16,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingOrMargin16,
            vertical: AppDimensions.paddingOrMargin12,
          ),
          constraints: const BoxConstraints(maxWidth: 360),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppDimensions.radius12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: AppDimensions.paddingOrMargin12),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: accentColor,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      iconData,
                      color: Colors.white,
                      size: AppDimensions.iconSize14,
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.paddingOrMargin12),
                Flexible(
                  child: Text(
                    message,
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: AppDimensions.fontSize13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static void success(String message) => show(message, type: SettingsToastType.success);
  static void error(String message) => show(message, type: SettingsToastType.error);
  static void warning(String message) => show(message, type: SettingsToastType.warning);
  static void info(String message) => show(message, type: SettingsToastType.info);
}
