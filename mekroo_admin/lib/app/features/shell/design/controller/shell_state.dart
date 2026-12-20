import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:mekroo_admin/app/configs/enums/workspace_tab_enum.dart';

class ShellState extends Equatable {
  /// Screen the router last reported (address / browser history), null until the tabs start.
  final WorkspaceTabEnum? routedTab;

  const ShellState({required this.routedTab});

  factory ShellState.defaultObj() {
    return const ShellState(routedTab: null);
  }

  ShellState copyWith({ValueGetter<WorkspaceTabEnum?>? routedTab}) {
    return ShellState(routedTab: routedTab != null ? routedTab() : this.routedTab);
  }

  @override
  List<Object?> get props => [routedTab];
}
