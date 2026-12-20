import 'package:bot_toast/bot_toast.dart';
import 'package:mekroo/app/configs/layouts/app_status/app_loading_layout.dart';

void showLoading() => BotToast.showCustomLoading(
      toastBuilder: (cancelFunc) {
        return const AppLoadingLayout();
      },
    );

void closeLoading() => BotToast.closeAllLoading();
