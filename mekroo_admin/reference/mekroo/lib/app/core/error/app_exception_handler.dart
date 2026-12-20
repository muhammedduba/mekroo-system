import 'dart:developer';
import 'dart:io';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/utils/toasts/messages_toasts.dart';
import 'package:mekroo/app/core/error/app_exceptions.dart';

class AppExceptionHandler {
  static String handleErrorAndShowToast(dynamic error) {
    String message = handleError(error, null).message;
    showErrorToast(message);
    return message;
  }

  static AppException handleError(dynamic error, StackTrace? stack) {
    log(error.toString());

    if (error is SocketException) {
      return _handleSocketException(error);
    }
    if (error is FormatException) {
      return _handleFormatException(error);
    } else {
      log("Unknown Error");
      return AppException(message: AppStrings.unknownError.tr, innerException: error);
    }
  }

  static AppException _handleSocketException(SocketException socketException) {
    return AppException(
      message: AppStrings.noInternetConnection.tr,
      innerException: socketException,
    );
  }

  static AppException _handleFormatException(FormatException formatException) {
    return AppException(
      message: AppStrings.badRequest.tr,
      innerException: formatException,
    );
  }
}
