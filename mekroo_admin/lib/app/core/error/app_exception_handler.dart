import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/utils/toasts/messages_toasts.dart';
import 'package:mekroo_admin/app/core/error/app_exceptions.dart';
import 'package:mekroo_admin/app/core/error/app_failures.dart';

/// Turns thrown errors into an [AppException] (message) or a typed [Failure] (repositories).
///
/// Web-only: network errors arrive as [DioException] (there is no `SocketException` in the browser).
class AppExceptionHandler {
  static String handleErrorAndShowToast(dynamic error) {
    String message = handleError(error, null).message;
    showToast(message);
    return message;
  }

  static AppException handleError(dynamic error, StackTrace? stack) {
    log(error.toString());

    if (error is DioException || error is FormatException) {
      return AppException(message: toFailure(error).message, innerException: error is Exception ? error : null);
    } else {
      log("Unknown Error");
      return AppException(message: AppStrings.unknownError.tr, innerException: error is Exception ? error : null);
    }
  }

  /// Failure of an error thrown before a response was read (no connection, timeout, bad JSON…).
  static Failure toFailure(Object error) {
    if (error is DioException) return _handleDioException(error);
    return UnknownFailure();
  }

  static Failure _handleDioException(DioException exception) {
    return switch (exception.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => TimeoutFailure(),
      DioExceptionType.connectionError => NoInternetConnectionFailure(),
      _ => UnknownFailure(statusCode: exception.response?.statusCode),
    };
  }
}
