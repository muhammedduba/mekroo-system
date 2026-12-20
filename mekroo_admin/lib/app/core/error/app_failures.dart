import 'package:equatable/equatable.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';

abstract class Failure extends Equatable {
  final String message;
  final int? statusCode;
  final List<Object?> properties;

  const Failure({String? message, this.statusCode, this.properties = const []}) : message = message ?? '';

  @override
  List<Object?> get props => [runtimeType, message, statusCode, ...properties];
}

/// 400 / 422: the server rejected the data (Zod validation).
class BadRequestFailure extends Failure {
  BadRequestFailure({String? message, super.statusCode}) : super(message: message ?? AppStrings.badRequest.tr);
}

/// 401: the session is missing or expired.
class UnauthorizedFailure extends Failure {
  UnauthorizedFailure({String? message, super.statusCode}) : super(message: message ?? AppStrings.unauthorized.tr);
}

/// 403: the user may not change the network.
class ForbiddenFailure extends Failure {
  ForbiddenFailure({String? message, super.statusCode}) : super(message: message ?? AppStrings.forbidden.tr);
}

/// 404
class NotFoundFailure extends Failure {
  NotFoundFailure({String? message, super.statusCode}) : super(message: message ?? AppStrings.notFound.tr);
}

/// 409: the revision changed since the data was loaded (saved from another window).
class ConflictFailure extends Failure {
  ConflictFailure({String? message, super.statusCode}) : super(message: message ?? AppStrings.conflict.tr);
}

/// 5xx
class ServerFailure extends Failure {
  ServerFailure({String? message, super.statusCode}) : super(message: message ?? AppStrings.internalServerError.tr);
}

/// Connect / send / receive timeout.
class TimeoutFailure extends Failure {
  TimeoutFailure({String? message}) : super(message: message ?? AppStrings.timeout.tr);
}

class LocalFailure extends Failure {
  LocalFailure({String? message}) : super(message: message ?? AppStrings.unknownError.tr);
}

class NoInternetConnectionFailure extends Failure {
  NoInternetConnectionFailure({String? message}) : super(message: message ?? AppStrings.noInternetConnection.tr);
}

class UnknownFailure extends Failure {
  UnknownFailure({String? message, super.statusCode}) : super(message: message ?? AppStrings.unknownError.tr);
}
