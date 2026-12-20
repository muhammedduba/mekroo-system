import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';

void showErrorSnackBar({required String message, int? statusCode}) {
  BotToast.showCustomText(
    duration: const Duration(seconds: 4),
    align: Alignment.topCenter,
    toastBuilder: (cancelFunc) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppColors.white, size: 24),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                statusCode != null ? '${AppStrings.errorTitle.tr} $statusCode: $message' : message,
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: cancelFunc,
              child: const Icon(Icons.close, color: AppColors.white, size: 20),
            ),
          ],
        ),
      );
    },
  );
}
