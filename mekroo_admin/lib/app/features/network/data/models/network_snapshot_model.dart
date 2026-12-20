import 'package:equatable/equatable.dart';

import 'network_model.dart';

/// `GET /api/network`: the saved network (null before the first save) and its revision.
class NetworkSnapshotModel extends Equatable {
  final NetworkModel? data;
  final int revision;

  const NetworkSnapshotModel({required this.data, required this.revision});

  factory NetworkSnapshotModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return NetworkSnapshotModel(
      data: data == null ? null : NetworkModel.fromJson(data as Map<String, dynamic>),
      revision: json['revision'] as int,
    );
  }

  @override
  List<Object?> get props => [data, revision];
}
