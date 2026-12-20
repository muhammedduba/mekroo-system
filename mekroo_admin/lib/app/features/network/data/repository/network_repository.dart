import 'package:dartz/dartz.dart';
import 'package:mekroo_admin/app/core/error/app_failures.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_snapshot_model.dart';

/// The network store: the whole network is loaded once and saved as one snapshot with a revision.
abstract class NetworkRepository {
  /// `GET /api/network` → `{data, revision}`; `data` is null and `revision` 0 before the first save.
  Future<Either<Failure, NetworkSnapshotModel>> getNetwork();

  /// `PUT /api/network {data, revision}` → the new revision (`revision + 1`), or a 409 when it is stale.
  Future<Either<Failure, int>> saveNetwork(NetworkModel data, int revision);
}
