import 'package:dartz/dartz.dart';
import 'package:mekroo/app/core/error/app_failures.dart';
import 'package:mekroo/app/features/info/data/models/suggestion_model.dart';

abstract class InfoRepository {
  Future<Either<Failure, Unit>> sendSuggestion(SuggestionModel suggestion);
}
