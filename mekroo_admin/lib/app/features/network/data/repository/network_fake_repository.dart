import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:get/get.dart';
import 'package:mekroo_admin/app/configs/constant/app_constants.dart';
import 'package:mekroo_admin/app/configs/constant/app_strings.dart';
import 'package:mekroo_admin/app/configs/enums/network_validation_enum.dart';
import 'package:mekroo_admin/app/core/error/app_failures.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_snapshot_model.dart';

import 'network_repository.dart';
import 'network_validator.dart';

// TODO(backend): replace with [NetworkApiRepository] once /api/network is deployed
//  and swap the registration in AppBindingsServices. Everything below lives in memory for the session.
/// In-browser stand-in for the original server (`route.ts`).
///
/// Starts empty (no saved network, revision 0), validates saves with the server rules and keeps the
/// revision protocol: the first save inserts (revision 0), the next ones need the current revision,
/// anything else is a 409. A reload starts empty again.
class NetworkFakeRepository implements NetworkRepository {
  /// [latency] mimics a request so saving states are visible (zero in unit tests).
  NetworkFakeRepository({this.latency = const Duration(milliseconds: AppConstants.duration300)});

  final Duration latency;

  NetworkModel? _stored;
  int _revision = 0;

  /// Debug & tests: every save answers 409 while true.
  bool simulateConflict = false;

  /// Debug & tests: every call answers this failure while set (e.g. a 401).
  Failure? failure;

  /// Debug & tests: a network already saved on the "server".
  void seed(NetworkModel data, int revision) {
    _stored = data;
    _revision = revision;
  }

  @override
  Future<Either<Failure, NetworkSnapshotModel>> getNetwork() async {
    await Future.delayed(latency);
    if (failure != null) return Left(failure!);

    return Right(NetworkSnapshotModel(data: _stored, revision: _revision));
  }

  @override
  Future<Either<Failure, int>> saveNetwork(NetworkModel data, int revision) async {
    await Future.delayed(latency);
    if (failure != null) return Left(failure!);

    // The server validates the decoded request body, so validate what would be sent.
    final body = jsonDecode(jsonEncode({'revision': revision, 'data': data.toJson()})) as Map<String, dynamic>;
    switch (NetworkValidator.validate(body)) {
      case NetworkValidationEnum.invalidFields:
        return Left(BadRequestFailure(message: AppStrings.badRequest.tr));
      case NetworkValidationEnum.invalidIntegrity:
        return Left(BadRequestFailure(message: AppStrings.invalidNetwork.tr));
      case NetworkValidationEnum.valid:
        break;
    }

    final canInsert = revision == 0 && _stored == null;
    final canUpdate = revision != 0 && revision == _revision;
    if (simulateConflict || !(canInsert || canUpdate)) {
      return Left(ConflictFailure(message: AppStrings.conflict.tr));
    }

    _stored = data;
    _revision = revision + 1;
    return Right(_revision);
  }
}
