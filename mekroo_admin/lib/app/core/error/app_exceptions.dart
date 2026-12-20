import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';

class AppException implements Exception {
  final String message;
  final Exception? innerException;

  AppException({required this.message, this.innerException});

  factory AppException.unknown() => AppException(message: AppStrings.unknownError.tr);

  @override
  String toString() {
    return 'AppException{message: $message, innerException: $innerException}';
  }
}

class ServerException implements Exception {
  final String message;
  final int? statusCode;

  ServerException({required this.message, this.statusCode});

  @override
  String toString() => message;
}

class LocalException implements Exception {
  final String message;

  LocalException({required this.message});

  @override
  String toString() => message;
}
