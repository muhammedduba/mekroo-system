import 'package:equatable/equatable.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';

abstract class Failure extends Equatable {
  final String message;
  final int? statusCode;
  final List<Object?> properties;

  const Failure({String? message, this.statusCode, this.properties = const []})
      : message = message ?? '';

  @override
  List<Object?> get props => [message, statusCode, ...properties];
}

class ServerFailure extends Failure {
  ServerFailure({String? message, super.statusCode})
      : super(message: message ?? AppStrings.internalServerError.tr);
}

class LocalFailure extends Failure {
  LocalFailure({String? message})
      : super(message: message ?? AppStrings.somethingWentWrong.tr);
}

class NoInternetConnectionFailure extends Failure {
  NoInternetConnectionFailure({String? message})
      : super(message: message ?? AppStrings.noInternetConnection.tr);
}
