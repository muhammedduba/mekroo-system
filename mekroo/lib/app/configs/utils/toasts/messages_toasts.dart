import 'package:bot_toast/bot_toast.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';

void showToast(String text) => BotToast.showText(text: text);

void showSuccessToast(String text) => BotToast.showText(
      text: text,
      contentColor: AppColors.success.withValues(alpha: 0.7),
    );

void showErrorToast(String text) => BotToast.showText(
      text: text,
      contentColor: AppColors.error.withValues(alpha: 0.7),
    );
