import 'package:dartz/dartz.dart';
import 'package:mekroo/app/configs/constant/app_constants.dart';
import 'package:mekroo/app/core/error/app_failures.dart';
import 'package:mekroo/app/features/info/data/models/suggestion_model.dart';

import 'info_repository.dart';

// TODO(backend): replace with the API implementation of [InfoRepository] (POST the suggestion)
//  and swap the registration in AppBindingsServices.
/// Accepts every suggestion after a short delay, to build and review the design.
class InfoFakeRepository implements InfoRepository {
  static const Duration _latency = Duration(milliseconds: AppConstants.duration600);

  @override
  Future<Either<Failure, Unit>> sendSuggestion(SuggestionModel suggestion) async {
    await Future.delayed(_latency);
    return const Right(unit);
  }
}
