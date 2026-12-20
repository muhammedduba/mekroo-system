import 'package:equatable/equatable.dart';
import 'package:mekroo_admin/app/features/dashboard/data/models/network_stats_model.dart';
import 'package:mekroo_admin/app/features/network/data/models/network_demo_data.dart';

class DashboardState extends Equatable {
  /// The numbers of the cards and charts, unsaved edits included.
  final NetworkStatsModel stats;

  const DashboardState({required this.stats});

  factory DashboardState.defaultObj() {
    return DashboardState(stats: NetworkStatsModel.fromNetwork(NetworkDemoData.network));
  }

  DashboardState copyWith({NetworkStatsModel? stats}) {
    return DashboardState(stats: stats ?? this.stats);
  }

  @override
  List<Object?> get props => [stats];
}
