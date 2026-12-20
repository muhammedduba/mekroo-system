import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/constant/app_urls.dart';
import 'package:mekroo_admin/app/core/api/api_provider.dart';
import 'package:mekroo_admin/app/core/error/app_failures.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_snapshot_model.dart';

import 'network_repository.dart';

/// `GET` / `PUT /api/network` over [ApiProvider] (same contract as the original server).
///
/// Failures keep the server's Arabic `{error}`; a success body that is not the expected JSON gives
/// "تعذر تحميل البيانات".
class NetworkApiRepository implements NetworkRepository {
  @override
  Future<Either<Failure, NetworkSnapshotModel>> getNetwork() {
    final completer = Completer<Either<Failure, NetworkSnapshotModel>>();

    ApiProvider.get(
      url: AppUrls.network,
      onSuccess: (data) =>
          completer.complete(_parse(() => NetworkSnapshotModel.fromJson(data as Map<String, dynamic>))),
      onError: (failure) => completer.complete(Left(failure)),
    );

    return completer.future;
  }

  @override
  Future<Either<Failure, int>> saveNetwork(NetworkModel data, int revision) {
    final completer = Completer<Either<Failure, int>>();

    ApiProvider.put(
      url: AppUrls.network,
      data: {'data': data.toJson(), 'revision': revision},
      onSuccess: (body) => completer.complete(_parse(() => (body as Map<String, dynamic>)['revision'] as int)),
      onError: (failure) => completer.complete(Left(failure)),
    );

    return completer.future;
  }

  /// Reads a success body; a wrong shape is a failure, never an exception.
  Either<Failure, T> _parse<T>(T Function() read) {
    try {
      return Right(read());
    } catch (_) {
      return Left(UnknownFailure(message: AppStrings.loadFailed.tr));
    }
  }
}
